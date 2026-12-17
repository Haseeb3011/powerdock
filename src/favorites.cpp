// SPDX-License-Identifier: GPL-2.0-or-later

#include "favorites.h"

#include <QCollator>
#include <QFileInfo>
#include <QMimeDatabase>
#include <QSet>
#include <QUrl>

#include <KApplicationTrader>
#include <KConfig>
#include <KConfigGroup>
#include <KIO/ApplicationLauncherJob>
#include <KIO/JobUiDelegateFactory>
#include <KIO/OpenUrlJob>
#include <KService>
#include <KSycoca>

#include <PlasmaActivities/Consumer>
#include <PlasmaActivities/Stats/Query>
#include <PlasmaActivities/Stats/ResultSet>
#include <PlasmaActivities/Stats/ResultWatcher>
#include <PlasmaActivities/Stats/Terms>

using namespace Qt::StringLiterals;
namespace KAStats = KActivities::Stats;
using namespace KAStats; // for the query operators
using namespace KAStats::Terms;

// The names Plasma's launchers file their favorites under.
static const QString applicationsAgent = u"org.kde.plasma.favorites.applications"_s;
static const QString documentsAgent = u"org.kde.plasma.favorites.documents"_s;

static KAStats::Query favoritesQuery()
{
    return LinkedResources | Agent{applicationsAgent, documentsAgent} | Type::any() | Activity::current() | Activity::global() | Limit(100);
}

static bool isDocument(const QString &resource)
{
    if (resource.startsWith("preferred:"_L1) || resource.startsWith("applications:"_L1) || resource.endsWith(".desktop"_L1)) {
        return false;
    }
    return resource.startsWith(u'/') || resource.contains(":/"_L1);
}

static KService::Ptr serviceFor(const QString &resource)
{
    if (resource.startsWith("preferred:"_L1)) {
        const QString what = QUrl(resource).host();
        const QString mimeType = what == "browser"_L1 ? u"x-scheme-handler/https"_s
            : what == "mailer"_L1                     ? u"x-scheme-handler/mailto"_s
            : what == "filemanager"_L1                ? u"inode/directory"_s
                                                      : QString();
        return mimeType.isEmpty() ? KService::Ptr() : KApplicationTrader::preferredService(mimeType);
    }
    if (resource.startsWith("applications:"_L1)) {
        return KService::serviceByStorageId(resource.mid(13));
    }
    if (resource.startsWith("file:"_L1)) {
        return KService::serviceByStorageId(QUrl(resource).toLocalFile());
    }
    return KService::serviceByStorageId(resource);
}

// What a stored name stands for. The key is the same however the app was
// stored; empty if the app or file is gone.
static QString keyFor(const QString &resource, QVariantMap *item = nullptr)
{
    if (isDocument(resource)) {
        const QUrl url = resource.startsWith(u'/') ? QUrl::fromLocalFile(resource) : QUrl(resource);
        if (url.isLocalFile() && !QFileInfo::exists(url.toLocalFile())) {
            return {};
        }
        if (item) {
            const QString name = url.fileName().isEmpty() ? url.toDisplayString() : url.fileName();
            *item = {{u"key"_s, url.toString()}, {u"appId"_s, QString()}, {u"name"_s, name}, {u"icon"_s, QMimeDatabase().mimeTypeForUrl(url).iconName()}};
        }
        return url.toString();
    }

    const KService::Ptr service = serviceFor(resource);
    if (!service) {
        return {};
    }
    // "The default browser" stays a choice of its own, whichever browser that is.
    const QString key = resource.startsWith("preferred:"_L1) ? resource : service->storageId();
    if (item) {
        *item = {{u"key"_s, key}, {u"appId"_s, service->storageId()}, {u"name"_s, service->name()}, {u"icon"_s, service->icon()}};
    }
    return key;
}

// The order the favorites have in Plasma's launcher. It is stored per launcher
// widget, including widgets long removed: take the list that knows the most of
// today's favorites, and of those the newest widget's.
static QStringList plasmaOrdering(const QSet<QString> &keys)
{
    const KConfig config(u"kactivitymanagerd-statsrc"_s, KConfig::SimpleConfig);
    QStringList best;
    qsizetype bestKnown = 0;
    int bestInstance = -1;
    const QStringList groups = config.groupList();
    for (const QString &group : groups) {
        const qsizetype marker = group.indexOf(".favorites.instance-"_L1);
        if (!group.startsWith("Favorites-"_L1) || marker < 0) {
            continue;
        }
        const int instance = group.mid(marker + 20).section(u'-', 0, 0).toInt();
        QStringList ordering;
        const QStringList stored = config.group(group).readEntry("ordering", QStringList());
        qsizetype known = 0;
        for (const QString &resource : stored) {
            const QString key = keyFor(resource);
            if (!key.isEmpty()) {
                ordering << key;
                known += keys.contains(key);
            }
        }
        if (known > bestKnown || (known == bestKnown && instance > bestInstance)) {
            best = ordering;
            bestKnown = known;
            bestInstance = instance;
        }
    }
    return best;
}

Favorites::Favorites(QObject *parent)
    : QObject(parent)
    , m_activities(std::make_unique<KActivities::Consumer>())
    , m_watcher(std::make_unique<KAStats::ResultWatcher>(favoritesQuery()))
{
    // Several changes arrive together: read once.
    m_reloadSoon.setSingleShot(true);
    m_reloadSoon.setInterval(50);
    connect(&m_reloadSoon, &QTimer::timeout, this, &Favorites::reload);
    const auto later = [this] {
        m_reloadSoon.start();
    };
    connect(m_watcher.get(), &KAStats::ResultWatcher::resultLinked, this, later);
    connect(m_watcher.get(), &KAStats::ResultWatcher::resultUnlinked, this, later);
    connect(m_watcher.get(), &KAStats::ResultWatcher::resultsInvalidated, this, later);
    connect(m_activities.get(), &KActivities::Consumer::serviceStatusChanged, this, later);
    connect(m_activities.get(), &KActivities::Consumer::currentActivityChanged, this, later);
    connect(KSycoca::self(), &KSycoca::databaseChanged, this, later);
    reload();
}

Favorites::~Favorites() = default;

QVariantList Favorites::items() const
{
    return m_items;
}

void Favorites::reload()
{
    QHash<QString, QVariantMap> found;
    m_resources.clear();
    const KAStats::ResultSet results(favoritesQuery());
    for (const auto &result : results) {
        QVariantMap item;
        const QString key = keyFor(result.resource(), &item);
        if (key.isEmpty()) {
            continue;
        }
        found.insert(key, item);
        m_resources[key] << result.resource();
    }

    const QStringList ordering = plasmaOrdering(QSet<QString>(found.keyBegin(), found.keyEnd()));
    QStringList keys = found.keys();
    QCollator collator;
    collator.setCaseSensitivity(Qt::CaseInsensitive);
    std::sort(keys.begin(), keys.end(), [&](const QString &a, const QString &b) {
        const qsizetype left = ordering.indexOf(a);
        const qsizetype right = ordering.indexOf(b);
        if (left < 0 && right < 0) {
            return collator.compare(found[a].value(u"name"_s).toString(), found[b].value(u"name"_s).toString()) < 0;
        }
        return right < 0 || (left >= 0 && left < right);
    });

    QVariantList items;
    for (const QString &key : std::as_const(keys)) {
        items.append(found.value(key));
    }
    if (items != m_items) {
        m_items = items;
        Q_EMIT itemsChanged();
    }
}

void Favorites::add(const QString &appId)
{
    if (appId.isEmpty()) {
        return;
    }
    m_watcher->linkToActivity(QUrl(u"applications:"_s + appId), Activity::global(), Agent(applicationsAgent));
}

void Favorites::remove(const QString &key)
{
    const QStringList resources = m_resources.value(key);
    for (const QString &resource : resources) {
        m_watcher->unlinkFromActivity(QUrl(resource), Activity::any(), Agent(isDocument(resource) ? documentsAgent : applicationsAgent));
    }
}

void Favorites::open(const QString &key)
{
    if (isDocument(key)) {
        auto *job = new KIO::OpenUrlJob(QUrl(key));
        job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
        job->start();
        return;
    }
    const KService::Ptr service = serviceFor(key);
    if (!service) {
        return;
    }
    auto *job = new KIO::ApplicationLauncherJob(service);
    job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
    job->start();
}
