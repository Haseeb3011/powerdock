// SPDX-License-Identifier: GPL-2.0-or-later

#include "recentfiles.h"

#include <QDateTime>
#include <QFileInfo>
#include <QMimeDatabase>
#include <QUrl>

#include <KFormat>
#include <KIO/JobUiDelegateFactory>
#include <KIO/OpenUrlJob>

#include <PlasmaActivities/Stats/Query>
#include <PlasmaActivities/Stats/ResultSet>
#include <PlasmaActivities/Stats/Terms>

using namespace Qt::StringLiterals;
namespace KAStats = KActivities::Stats;
using namespace KAStats; // for the query operators
using namespace KAStats::Terms;

RecentFiles::RecentFiles(QObject *parent)
    : QObject(parent)
{
}

QVariantList RecentFiles::items() const
{
    return m_items;
}

void RecentFiles::refresh()
{
    // More than are shown: some are folders or have been deleted since.
    const auto query = UsedResources | RecentlyUsedFirst | Agent::any() | Type::files() | Activity::any() | Url::file() | Limit(40);
    const KAStats::ResultSet results(query);

    QVariantList items;
    const KFormat format;
    for (const auto &result : results) {
        const QString path = result.resource();
        const QFileInfo file(path);
        if (!path.startsWith(u'/') || path.contains("/."_L1) || !file.isFile()) {
            continue;
        }
        const QUrl url = QUrl::fromLocalFile(path);
        items.append(QVariantMap{
            {u"url"_s, url},
            {u"name"_s, file.fileName()},
            {u"icon"_s, QMimeDatabase().mimeTypeForFile(file).iconName()},
            {u"when"_s, format.formatRelativeDateTime(QDateTime::fromSecsSinceEpoch(result.lastUpdate()), QLocale::ShortFormat)},
        });
        if (items.size() == 4) {
            break;
        }
    }
    if (items != m_items) {
        m_items = items;
        Q_EMIT itemsChanged();
    }
}

void RecentFiles::open(const QUrl &url)
{
    auto *job = new KIO::OpenUrlJob(url);
    job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
    job->start();
}
