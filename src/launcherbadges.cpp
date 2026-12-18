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
    auto it = m_entries.constEnd();
    if (!launcherUrl.isEmpty()) {
        it = m_entries.constFind(normalize(launcherUrl.toString()));
    }
    if (it == m_entries.constEnd() && !appId.isEmpty()) {
        it = m_entries.constFind(normalize(appId));
    }
    if (it == m_entries.constEnd()) {
        return {};
    }
    return {
        {u"count"_s, it->count},
        {u"countVisible"_s, it->countVisible},
        {u"progress"_s, it->progress},
        {u"progressVisible"_s, it->progressVisible},
        {u"urgent"_s, it->urgent},
    };
}

void LauncherBadges::onUpdate(const QString &appUri, const QVariantMap &properties, const QDBusMessage &message)
{
    const QString key = normalize(appUri);
    if (key.isEmpty()) {
        return;
    }

    Entry &e = m_entries[key];
    const Entry before = e;
    e.sender = message.service();
    if (!e.sender.isEmpty() && e.sender != before.sender) {
        m_watcher->addWatchedService(e.sender);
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
    m_watcher->removeWatchedService(service);
    if (removed) {
        changedSoon();
    }
}
