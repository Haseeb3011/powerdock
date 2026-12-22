// SPDX-License-Identifier: GPL-2.0-or-later

#include "launcherbadges.h"

#include <QDBusConnection>
#include <QDBusServiceWatcher>

using namespace Qt::StringLiterals;

LauncherBadges::LauncherBadges(QObject *parent)
    : QObject(parent)
    , m_watcher(new QDBusServiceWatcher(this))
{
    m_watcher->setConnection(QDBusConnection::sessionBus());
    m_watcher->setWatchMode(QDBusServiceWatcher::WatchForUnregistration);
    connect(m_watcher, &QDBusServiceWatcher::serviceUnregistered, this, &LauncherBadges::onServiceUnregistered);

    // A download can report its progress dozens of times a second, and every icon
    // reads the entries again when told. A tenth of a second is as fine as anyone sees.
    m_notify = new QTimer(this);
    m_notify->setSingleShot(true);
    m_notify->setInterval(80);
    connect(m_notify, &QTimer::timeout, this, [this] {
        ++m_revision;
        Q_EMIT changed();
    });

    QDBusConnection::sessionBus().connect(QString(),
                                          QString(),
                                          u"com.canonical.Unity.LauncherEntry"_s,
                                          u"Update"_s,
                                          this,
                                          SLOT(onUpdate(QString, QVariantMap, QDBusMessage)));
}

int LauncherBadges::revision() const
{
    return m_revision;
}

// "application://org.foo.Bar.desktop", "applications:org.foo.Bar.desktop",
// "file:///usr/share/applications/org.foo.Bar.desktop" and "org.foo.Bar" all become "org.foo.bar".
QString LauncherBadges::normalize(const QString &id)
{
    QString s = id;
    if (s.startsWith("application://"_L1)) {
        s.remove(0, 14);
    } else if (s.startsWith("applications:"_L1)) {
        s.remove(0, 13);
    }
    const int slash = s.lastIndexOf(u'/');
    if (slash >= 0) {
        s = s.mid(slash + 1);
    }
    if (s.endsWith(".desktop"_L1)) {
        s.chop(8);
    }
    return s.toLower();
}

QVariantMap LauncherBadges::entry(const QUrl &launcherUrl, const QString &appId) const
{
    // By the launcher's name first, then by the window's.
    auto find = [&](const auto &entries) {
        auto it = entries.constEnd();
        if (!launcherUrl.isEmpty()) {
            it = entries.constFind(normalize(launcherUrl.toString()));
        }
        if (it == entries.constEnd() && !appId.isEmpty()) {
            it = entries.constFind(normalize(appId));
        }
        return it;
    };
    const auto it = find(m_entries);
    const auto jobs = find(m_jobs);
    const bool said = it != m_entries.constEnd();
    const bool working = jobs != m_jobs.constEnd();
    if (!said && !working) {
        return {};
    }
    const Entry own = said ? *it : Entry{};
    // While jobs run, their number and progress, as on Plasma's task bar.
    return {
        {u"count"_s, working ? jobs->count : own.count},
        {u"countVisible"_s, working || own.countVisible},
        {u"progress"_s, working ? jobs->progress : own.progress},
        {u"progressVisible"_s, working || own.progressVisible},
        {u"urgent"_s, own.urgent},
    };
}

void LauncherBadges::onUpdate(const QString &appUri, const QVariantMap &properties, const QDBusMessage &message)
{
    const QString key = normalize(appUri);
    if (key.isEmpty()) {
        return;
    }
    if (properties.value(u"proxied-for"_s).toString() == u"kuiserver"_s) {
        updateJobs(key, properties, message.service());
        return;
    }

    Entry &e = m_entries[key];
    const Entry before = e;
    e.sender = message.service();
    if (e.sender != before.sender) {
        watch(e.sender);
    }

    for (auto it = properties.constBegin(); it != properties.constEnd(); ++it) {
        const QString &name = it.key();
        if (name == "count"_L1) {
            e.count = it.value().toLongLong();
        } else if (name == "count-visible"_L1) {
            e.countVisible = it.value().toBool();
        } else if (name == "progress"_L1) {
            e.progress = qBound(0.0, it.value().toDouble(), 1.0);
        } else if (name == "progress-visible"_L1) {
            e.progressVisible = it.value().toBool();
        } else if (name == "urgent"_L1) {
            e.urgent = it.value().toBool();
        }
    }

    // Apps repeat what they said before; nothing to redraw then.
    if (!e.sameAs(before)) {
        changedSoon();
    }
}

void LauncherBadges::updateJobs(const QString &key, const QVariantMap &properties, const QString &sender)
{
    if (!properties.value(u"progress-visible"_s).toBool()) {
        if (m_jobs.remove(key)) {
            changedSoon();
        }
        return;
    }
    const qint64 count = properties.value(u"count"_s).toLongLong();
    const double progress = qBound(0.0, properties.value(u"progress"_s).toDouble(), 1.0);
    const auto it = m_jobs.constFind(key);
    if (it != m_jobs.constEnd() && it->count == count && it->progress == progress && it->sender == sender) {
        return;
    }
    watch(sender);
    m_jobs.insert(key, {count, progress, sender});
    changedSoon();
}

void LauncherBadges::watch(const QString &sender)
{
    if (!sender.isEmpty()) {
        m_watcher->addWatchedService(sender);
    }
}

void LauncherBadges::changedSoon()
{
    if (!m_notify->isActive()) {
        m_notify->start();
    }
}

void LauncherBadges::onServiceUnregistered(const QString &service)
{
    // The app quit: drop whatever it published.
    bool removed = false;
    for (auto it = m_entries.begin(); it != m_entries.end();) {
        if (it->sender == service) {
            it = m_entries.erase(it);
            removed = true;
        } else {
            ++it;
        }
    }
    removed = m_jobs.removeIf([&service](const auto &jobs) {
        return jobs.value().sender == service;
    }) > 0 || removed;
    m_watcher->removeWatchedService(service);
    if (removed) {
        changedSoon();
    }
}
