// SPDX-License-Identifier: GPL-2.0-or-later

#include "mediaplayer.h"

#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDBusServiceWatcher>
#include <memory>

using namespace Qt::StringLiterals;

namespace
{
const QString mprisPrefix = u"org.mpris.MediaPlayer2."_s;
const QString rootInterface = u"org.mpris.MediaPlayer2"_s;
const QString playerInterface = u"org.mpris.MediaPlayer2.Player"_s;
const QString objectPath = u"/org/mpris/MediaPlayer2"_s;

QString normalised(QString id)
{
    id = id.toLower();
    if (id.endsWith(u".desktop"_s)) {
        id.chop(8);
    }
    if (id.startsWith(u"application://"_s)) {
        id.remove(0, 14);
    }
    return id;
}

QString lastPart(const QString &id)
{
    return id.mid(id.lastIndexOf(u'.') + 1);
}

QDBusMessage getAll(const QString &service, const QString &interface)
{
    auto message = QDBusMessage::createMethodCall(service, objectPath, u"org.freedesktop.DBus.Properties"_s, u"GetAll"_s);
    message << interface;
    return message;
}
}

MediaPlayer::MediaPlayer(QObject *parent)
    : QObject(parent)
{
}

bool MediaPlayer::matches(const QString &appId, const QString &desktopEntry, const QString &busName)
{
    const QString app = normalised(appId);
    if (app.isEmpty()) {
        return false;
    }
    const QString entry = normalised(desktopEntry);
    // The bus name is "org.mpris.MediaPlayer2.NAME" or "….NAME.instance1234".
    QString name = busName;
    name.remove(mprisPrefix);
    const int instance = name.indexOf(u".instance"_s);
    if (instance > 0) {
        name.truncate(instance);
    }
    name = name.toLower();

    if (!entry.isEmpty()) {
        return entry == app || lastPart(entry) == lastPart(app);
    }
    return !name.isEmpty() && (name == app || name == lastPart(app));
}

void MediaPlayer::setDesktopId(const QString &id)
{
    if (id == m_desktopId) {
        return;
    }
    m_desktopId = id;
    letGo();
    if (!id.isEmpty()) {
        search();
    }
    Q_EMIT desktopIdChanged();
}

void MediaPlayer::letGo()
{
    ++m_generation;
    if (!m_service.isEmpty()) {
        QDBusConnection::sessionBus().disconnect(m_service, objectPath, u"org.freedesktop.DBus.Properties"_s, u"PropertiesChanged"_s,
                                                 this, SLOT(propertiesChanged(QString, QVariantMap, QStringList)));
        QDBusConnection::sessionBus().disconnect(u"org.freedesktop.DBus"_s, u"/org/freedesktop/DBus"_s, u"org.freedesktop.DBus"_s, u"NameOwnerChanged"_s,
                                                 this, SLOT(ownerChanged(QString, QString, QString)));
    }
    const bool had = available();
    m_service.clear();
    m_playing = m_canPrevious = m_canNext = m_canPlayPause = false;
    m_title.clear();
    m_artist.clear();
    if (had) {
        Q_EMIT stateChanged();
    }
}

// Ask the bus for the players, then each player whose name could be the app's for
// its desktop entry and state: three short round trips, made once per app hovered.
void MediaPlayer::search()
{
    const int generation = m_generation;
    auto listNames = QDBusMessage::createMethodCall(u"org.freedesktop.DBus"_s, u"/org/freedesktop/DBus"_s, u"org.freedesktop.DBus"_s, u"ListNames"_s);
    auto *names = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(listNames), this);
    connect(names, &QDBusPendingCallWatcher::finished, this, [this, generation](QDBusPendingCallWatcher *watcher) {
        watcher->deleteLater();
        QDBusPendingReply<QStringList> reply = *watcher;
        if (generation != m_generation || reply.isError()) {
            return;
        }
        QStringList players;
        for (const QString &name : reply.value()) {
            if (name.startsWith(mprisPrefix)) {
                players << name;
            }
        }
        if (players.isEmpty()) {
            return;
        }
        // Ask each player for its desktop entry and its state, then pick one.
        struct Pending {
            QStringList entries;
            QStringList statuses;
            int left;
        };
        auto pending = std::make_shared<Pending>();
        pending->entries = QStringList(players.size());
        pending->statuses = QStringList(players.size());
        pending->left = players.size() * 2;
        for (int i = 0; i < players.size(); ++i) {
            const QString service = players.at(i);
            auto done = [this, generation, players, pending]() {
                if (--pending->left == 0 && generation == m_generation) {
                    choose(players, pending->entries, pending->statuses);
                }
            };
            auto *root = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(getAll(service, rootInterface)), this);
            connect(root, &QDBusPendingCallWatcher::finished, this, [i, pending, done](QDBusPendingCallWatcher *w) {
                w->deleteLater();
                QDBusPendingReply<QVariantMap> r = *w;
                if (!r.isError()) {
                    pending->entries[i] = r.value().value(u"DesktopEntry"_s).toString();
                }
                done();
            });
            auto *player = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(getAll(service, playerInterface)), this);
            connect(player, &QDBusPendingCallWatcher::finished, this, [i, pending, done](QDBusPendingCallWatcher *w) {
                w->deleteLater();
                QDBusPendingReply<QVariantMap> r = *w;
                if (!r.isError()) {
                    pending->statuses[i] = r.value().value(u"PlaybackStatus"_s).toString();
                }
                done();
            });
        }
    });
}

void MediaPlayer::choose(const QStringList &services, const QStringList &entries, const QStringList &statuses)
{
    QString chosen;
    for (int i = 0; i < services.size(); ++i) {
        if (!matches(m_desktopId, entries.at(i), services.at(i))) {
            continue;
        }
        if (statuses.at(i) == u"Playing"_s) {
            chosen = services.at(i);
            break;
        }
        if (chosen.isEmpty()) {
            chosen = services.at(i);
        }
    }
    if (!chosen.isEmpty()) {
        use(chosen);
    }
}

void MediaPlayer::use(const QString &service)
{
    m_service = service;
    auto bus = QDBusConnection::sessionBus();
    bus.connect(service, objectPath, u"org.freedesktop.DBus.Properties"_s, u"PropertiesChanged"_s, this,
                SLOT(propertiesChanged(QString, QVariantMap, QStringList)));
    bus.connect(u"org.freedesktop.DBus"_s, u"/org/freedesktop/DBus"_s, u"org.freedesktop.DBus"_s, u"NameOwnerChanged"_s, this,
                SLOT(ownerChanged(QString, QString, QString)));
    const int generation = m_generation;
    auto *all = new QDBusPendingCallWatcher(bus.asyncCall(getAll(service, playerInterface)), this);
    connect(all, &QDBusPendingCallWatcher::finished, this, [this, generation](QDBusPendingCallWatcher *w) {
        w->deleteLater();
        QDBusPendingReply<QVariantMap> r = *w;
        if (generation == m_generation && !r.isError()) {
            read(r.value());
        }
    });
    Q_EMIT stateChanged();
}

void MediaPlayer::read(const QVariantMap &properties)
{
    if (properties.contains(u"PlaybackStatus"_s)) {
        m_playing = properties.value(u"PlaybackStatus"_s).toString() == u"Playing"_s;
    }
    if (properties.contains(u"Metadata"_s)) {
        const QVariant raw = properties.value(u"Metadata"_s);
        const QVariantMap metadata = raw.canConvert<QDBusArgument>() ? qdbus_cast<QVariantMap>(raw.value<QDBusArgument>()) : raw.toMap();
        m_title = metadata.value(u"xesam:title"_s).toString();
        const QVariant artist = metadata.value(u"xesam:artist"_s);
        m_artist = artist.typeId() == QMetaType::QStringList ? artist.toStringList().join(u", "_s) : artist.toString();
    }
    if (properties.contains(u"CanGoPrevious"_s)) {
        m_canPrevious = properties.value(u"CanGoPrevious"_s).toBool();
    }
    if (properties.contains(u"CanGoNext"_s)) {
        m_canNext = properties.value(u"CanGoNext"_s).toBool();
    }
    if (properties.contains(u"CanPause"_s) || properties.contains(u"CanPlay"_s)) {
        m_canPlayPause = properties.value(u"CanPause"_s, m_canPlayPause).toBool() || properties.value(u"CanPlay"_s, m_canPlayPause).toBool();
    }
    Q_EMIT stateChanged();
}

void MediaPlayer::propertiesChanged(const QString &interface, const QVariantMap &changed, const QStringList &)
{
    if (interface != playerInterface) {
        return;
    }
    // The player's own name sent it; a metadata map arrives as a D-Bus argument.
    read(changed);
}

void MediaPlayer::ownerChanged(const QString &name, const QString &, const QString &newOwner)
{
    if (name == m_service && newOwner.isEmpty()) {
        const QString id = m_desktopId;
        letGo();
        // The player quit: look again, there may be another one.
        if (!id.isEmpty()) {
            search();
        }
        Q_EMIT stateChanged();
    }
}

void MediaPlayer::call(const QString &method)
{
    if (m_service.isEmpty()) {
        return;
    }
    QDBusConnection::sessionBus().asyncCall(QDBusMessage::createMethodCall(m_service, objectPath, playerInterface, method));
}

void MediaPlayer::playPause()
{
    call(u"PlayPause"_s);
}

void MediaPlayer::previous()
{
    call(u"Previous"_s);
}

void MediaPlayer::next()
{
    call(u"Next"_s);
}
