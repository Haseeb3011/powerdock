// SPDX-License-Identifier: GPL-2.0-or-later

#include "applauncher.h"
#include "savenow.h"

#include <QAction>
#include <QCollator>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QDebug>
#include <QDBusReply>
#include <QFileInfo>
#include <QDesktopServices>
#include <QProcess>
#include <QStandardPaths>
#include <QSet>
#include <QUrl>

#include <KApplicationTrader>
#include <KConfigGroup>
#include <KGlobalAccel>
#include <KGlobalShortcutInfo>
#include <KIO/ApplicationLauncherJob>
#include <KIO/JobUiDelegateFactory>
#include <KLocalizedString>
#include <KService>
#include <KServiceGroup>
#include <KUser>
#include <KSharedConfig>
#include <KSycoca>
#include <PlasmaActivities/ResourceInstance>
#include <PlasmaActivities/Stats/Query>
#include <PlasmaActivities/Stats/ResultSet>
#include <PlasmaActivities/Stats/Terms>

using namespace Qt::StringLiterals;
namespace KAStats = KActivities::Stats;

namespace
{
// Each app's top-level category in the start menu (KDE's, with the user's own changes to it).
void readCategories(const KServiceGroup::Ptr &group, const QString &category, QHash<QString, QString> &categories)
{
    if (!group || !group->isValid()) {
        return;
    }
    const auto entries = group->entries(true, true);
    for (const KSycocaEntry::Ptr &entry : entries) {
        if (entry->isType(KST_KServiceGroup)) {
            const KServiceGroup::Ptr child(static_cast<KServiceGroup *>(entry.data()));
            if (!child->noDisplay() && child->childCount() > 0) {
                readCategories(child, category.isEmpty() ? child->caption() : category, categories);
            }
        } else if (entry->isType(KST_KService) && !category.isEmpty()) {
            const QString id = static_cast<KService *>(entry.data())->storageId();
            if (!categories.contains(id)) {
                categories.insert(id, category);
            }
        }
    }
}
}

AppLauncher::AppLauncher(QObject *parent)
    : QObject(parent)
    , m_toggle(new QAction(this))
{
    m_toggle->setObjectName(u"toggle-launcher"_s);
    m_toggle->setText(i18nc("@action global shortcut", "Toggle App Launcher"));
    connect(m_toggle, &QAction::triggered, this, &AppLauncher::toggleRequested);

    connect(KSycoca::self(), &KSycoca::databaseChanged, this, &AppLauncher::reload);
}

// Built when the launcher first asks, not at start-up: most sessions open it
// rarely, and it is let go of when the launcher is taken down.
QVariantList AppLauncher::apps() const
{
    if (!m_loaded) {
        load();
    }
    return m_apps;
}

void AppLauncher::releaseApps()
{
    m_apps.clear();
    m_apps.squeeze();
    m_loaded = false;
}

QString AppLauncher::userName() const
{
    const KUser user;
    const QString fullName = user.property(KUser::FullName).toString();
    return fullName.isEmpty() ? user.loginName() : fullName;
}

QString AppLauncher::userPicture() const
{
    const QString path = KUser().faceIconPath();
    return !path.isEmpty() && QFileInfo::exists(path) ? QUrl::fromLocalFile(path).toString() : QString();
}

void AppLauncher::reload()
{
    // Nobody has the list: it is read afresh when somebody asks.
    if (m_loaded) {
        load();
        Q_EMIT appsChanged();
    }
}

void AppLauncher::load() const
{
    KService::List services = KApplicationTrader::query([](const KService::Ptr &service) {
        return !service->noDisplay() && service->showInCurrentDesktop() && service->showOnCurrentPlatform();
    });

    QCollator collator;
    collator.setCaseSensitivity(Qt::CaseInsensitive);
    std::sort(services.begin(), services.end(), [&collator](const KService::Ptr &a, const KService::Ptr &b) {
        return collator.compare(a->name(), b->name()) < 0;
    });

    QHash<QString, QString> categories;
    readCategories(KServiceGroup::root(), QString(), categories);

    QVariantList apps;
    QSet<QString> seen;
    for (const KService::Ptr &service : std::as_const(services)) {
        const QString id = service->storageId();
        if (seen.contains(id)) {
            continue;
        }
        seen.insert(id);
        apps.append(QVariantMap{
            {u"id"_s, id},
            {u"name"_s, service->name()},
            {u"icon"_s, service->icon()},
            {u"category"_s, categories.value(id)},
        });
    }

    m_apps = apps;
    // Last, not first: the first query can rebuild the service cache and
    // announce it, and that must not look like a change to the list being read.
    m_loaded = true;
}

void AppLauncher::launch(const QString &storageId)
{
    const KService::Ptr service = KService::serviceByStorageId(storageId);
    if (!service) {
        return;
    }
    auto *job = new KIO::ApplicationLauncherJob(service);
    job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
    job->start();
    // Counted for "most used", as Plasma's own launchers do (the dock's icons are counted by
    // the task library). KDE's history settings decide what is kept.
    KActivities::ResourceInstance::notifyAccessed(QUrl(u"applications:"_s + service->storageId()), u"io.github.haseeb3011.powerdock"_s);
}

QStringList AppLauncher::usedApps() const
{
    using namespace KAStats; // for the query operators
    using namespace KAStats::Terms;
    const auto query = UsedResources | HighScoredFirst | Agent::any() | Type::any() | Activity::any() | Url(u"applications:*"_s) | Limit(100);
    const KAStats::ResultSet results(query);
    QStringList ids;
    for (const auto &result : results) {
        const QString id = result.resource().section(u':', 1);
        if (!ids.contains(id)) {
            ids.append(id);
        }
    }
    return ids;
}

static QDBusMessage globalAccelCall(const QString &method)
{
    return QDBusMessage::createMethodCall(u"org.kde.kglobalaccel"_s, u"/kglobalaccel"_s, u"org.kde.KGlobalAccel"_s, method);
}

// Gives Meta back to whoever had it before PowerDock took it, if that was recorded.
static void restorePreviousOwner()
{
    KConfigGroup state = KSharedConfig::openConfig(u"powerdockrc"_s)->group(u"SuperKey"_s);
    const QStringList previous = state.readEntry("PreviousAction", QStringList());
    if (previous.size() != 4) {
        return;
    }
    QList<QKeySequence> keys;
    const QStringList stored = state.readEntry("PreviousKeys", QStringList());
    for (const QString &key : stored) {
        keys << QKeySequence(key, QKeySequence::PortableText);
    }
    // KGlobalAccel registers the D-Bus types for key lists when first used.
    KGlobalAccel::self();
    QDBusMessage restore = globalAccelCall(u"setForeignShortcutKeys"_s);
    restore << previous << QVariant::fromValue(keys);
    // Blocking: `--cleanup` exits straight afterwards.
    const QDBusMessage reply = QDBusConnection::sessionBus().call(restore);
    if (reply.type() == QDBusMessage::ErrorMessage) {
        qWarning() << "Could not give the Super key back:" << reply.errorMessage();
        return;
    }
    state.deleteGroup();
    saveNow(*state.config());
}

void AppLauncher::releaseSuperKey()
{
    // Forget our shortcut first, so that the key is free for its previous owner.
    QDBusMessage forget = globalAccelCall(u"unregister"_s);
    forget << u"powerdock"_s << u"toggle-launcher"_s;
    QDBusConnection::sessionBus().call(forget);
    restorePreviousOwner();
}

static void callSessionBus(const QString &service, const QString &path, const QString &interface, const QString &method)
{
    QDBusConnection::sessionBus().asyncCall(QDBusMessage::createMethodCall(service, path, interface, method));
}

void AppLauncher::lockScreen()
{
    callSessionBus(u"org.freedesktop.ScreenSaver"_s, u"/ScreenSaver"_s, u"org.freedesktop.ScreenSaver"_s, u"Lock"_s);
}

static void promptLogout(const QString &method)
{
    callSessionBus(u"org.kde.LogoutPrompt"_s, u"/LogoutPrompt"_s, u"org.kde.LogoutPrompt"_s, method);
}

void AppLauncher::logOut()
{
    promptLogout(u"promptLogout"_s);
}

void AppLauncher::restart()
{
    promptLogout(u"promptReboot"_s);
}

void AppLauncher::shutDown()
{
    promptLogout(u"promptShutDown"_s);
}

bool AppLauncher::canSleep() const
{
    QDBusMessage call = QDBusMessage::createMethodCall(u"org.kde.Solid.PowerManagement"_s,
                                                       u"/org/kde/Solid/PowerManagement"_s,
                                                       u"org.kde.Solid.PowerManagement"_s,
                                                       u"isActionSupported"_s);
    call << u"SuspendSession"_s;
    const QDBusReply<bool> reply = QDBusConnection::sessionBus().call(call, QDBus::Block, 300);
    return reply.isValid() && reply.value();
}

void AppLauncher::sleep()
{
    callSessionBus(u"org.kde.Solid.PowerManagement"_s,
                   u"/org/kde/Solid/PowerManagement/Actions/SuspendSession"_s,
                   u"org.kde.Solid.PowerManagement.Actions.SuspendSession"_s,
                   u"suspendToRam"_s);
}

void AppLauncher::accountSettings()
{
    QProcess::startDetached(u"kcmshell6"_s, {u"kcm_users"_s});
}

void AppLauncher::openFolder(const QString &name)
{
    static const QHash<QString, QStandardPaths::StandardLocation> places{
        {u"documents"_s, QStandardPaths::DocumentsLocation},
        {u"downloads"_s, QStandardPaths::DownloadLocation},
        {u"pictures"_s, QStandardPaths::PicturesLocation},
        {u"music"_s, QStandardPaths::MusicLocation},
        {u"videos"_s, QStandardPaths::MoviesLocation},
        {u"home"_s, QStandardPaths::HomeLocation},
    };
    if (places.contains(name)) {
        QDesktopServices::openUrl(QUrl::fromLocalFile(QStandardPaths::writableLocation(places.value(name))));
    }
}

void AppLauncher::setSuperKeyEnabled(bool enabled)
{
    const QKeySequence meta(Qt::Key_Meta);
    KGlobalAccel *accel = KGlobalAccel::self();
    KConfigGroup state = KSharedConfig::openConfig(u"powerdockrc"_s)->group(u"SuperKey"_s);

    if (enabled) {
        if (accel->setShortcut(m_toggle, {}, KGlobalAccel::Autoloading) && accel->shortcut(m_toggle).contains(meta)) {
            return; // already ours
        }
        // Remember who has the key, so turning the option off can give it back.
        const auto owners = KGlobalAccel::globalShortcutsByKey(meta);
        for (const KGlobalShortcutInfo &owner : owners) {
            if (owner.componentUniqueName() == u"powerdock"_s) {
                continue;
            }
            QStringList keys;
            const auto ownerKeys = owner.keys();
            for (const QKeySequence &key : ownerKeys) {
                keys << key.toString(QKeySequence::PortableText);
            }
            state.writeEntry("PreviousAction",
                             QStringList{owner.componentUniqueName(), owner.uniqueName(), owner.componentFriendlyName(), owner.friendlyName()});
            state.writeEntry("PreviousKeys", keys);
            saveNow(*state.config());
        }
        KGlobalAccel::stealShortcutSystemwide(meta);
        accel->setShortcut(m_toggle, {meta}, KGlobalAccel::NoAutoloading);
        return;
    }

    if (!accel->shortcut(m_toggle).contains(meta) && !state.hasKey("PreviousAction")) {
        return;
    }
    accel->setShortcut(m_toggle, {}, KGlobalAccel::NoAutoloading);

    restorePreviousOwner();
}
