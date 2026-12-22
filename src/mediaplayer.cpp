// SPDX-License-Identifier: GPL-2.0-or-later

#include "mediaplayer.h"

#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusMessage>
#include <QDBusObjectPath>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDBusServiceWatcher>
#include <QDBusVariant>
#include <QFile>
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

// The process behind a bus connection, or 0 when it says nothing about the app: a sandboxed
// app's calls come through a proxy, whose process is not the app's.
int playerProcess(int pid)
{
    QFile comm(u"/proc/%1/comm"_s.arg(pid));
    if (comm.open(QIODevice::ReadOnly) && QString::fromUtf8(comm.readAll()).trimmed() == u"xdg-dbus-proxy"_s) {
        return 0;
    }
    return pid;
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
    , m_searchTimer(new QTimer(this))
{
    m_searchTimer->setSingleShot(true);
    m_searchTimer->setInterval(0);
    connect(m_searchTimer, &QTimer::timeout, this, &MediaPlayer::search);
}

void MediaPlayer::setPid(int pid)
{
    if (pid == m_pid) {
        return;
    }
    m_pid = pid;
    if (!m_desktopId.isEmpty()) {
        letGo();
        m_searchTimer->start();
    }
    Q_EMIT pidChanged();
}

bool MediaPlayer::matches(const QString &appId, const QString &desktopEntry, const QString &busName, int appPid, int playerPid)
{
    const QString app = normalised(appId);
    if (app.isEmpty()) {
        return false;
    }
    // A browser started from another program can carry that program's desktop entry
    // (Brave reporting "code-oss"), so when both processes are known they decide.
    if (appPid > 0 && playerPid > 0) {
        return appPid == playerPid;
    }
    // The bus name is "org.mpris.MediaPlayer2.NAME" or "….NAME.instance1234".
    QString name = busName;
    name.remove(mprisPrefix);
    const int instance = name.indexOf(u".instance"_s);
    if (instance > 0) {
        name.truncate(instance);
    }

    // Players are not careful with either name: Spotify's launcher is "spotify-launcher"
    // while its player says "spotify", and a browser may report a desktop entry that is
    // not its own. So either name may match, and "spotify" matches "spotify-launcher".
    for (const QString &candidate : {normalised(desktopEntry), name.toLower()}) {
        if (candidate.isEmpty()) {
            continue;
        }
        if (candidate == app || lastPart(candidate) == lastPart(app) || app.startsWith(candidate + u'-') || app.startsWith(candidate + u'.')
            || candidate.startsWith(app + u'-')) {
            return true;
        }
    }
    return false;
}

void MediaPlayer::setDesktopId(const QString &id)
{
    if (id == m_desktopId) {
        return;
    }
    m_desktopId = id;
    letGo();
    if (!id.isEmpty()) {
        m_searchTimer->start();
    }
    Q_EMIT desktopIdChanged();
}

void MediaPlayer::letGo()
{
    ++m_generation;
    if (!m_service.isEmpty()) {
        QDBusConnection::sessionBus().disconnect(m_service, objectPath, u"org.freedesktop.DBus.Properties"_s, u"PropertiesChanged"_s,
                                                 this, SLOT(propertiesChanged(QString, QVariantMap, QStringList)));
        QDBusConnection::sessionBus().disconnect(m_service, objectPath, playerInterface, u"Seeked"_s, this, SLOT(seeked(qlonglong)));
        QDBusConnection::sessionBus().disconnect(u"org.freedesktop.DBus"_s, u"/org/freedesktop/DBus"_s, u"org.freedesktop.DBus"_s, u"NameOwnerChanged"_s,
                                                 this, SLOT(ownerChanged(QString, QString, QString)));
    }
    const bool had = available();
    m_service.clear();
    m_playing = m_canPrevious = m_canNext = m_canPlayPause = m_canSeek = false;
    m_title.clear();
    m_artist.clear();
    m_trackId.clear();
    m_length = 0;
    ++m_positionGeneration;
    setPosition(0);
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
            QList<int> pids;
            int left;
        };
        auto pending = std::make_shared<Pending>();
        pending->entries = QStringList(players.size());
        pending->statuses = QStringList(players.size());
        pending->pids = QList<int>(players.size(), 0);
        pending->left = players.size() * 3;
        for (int i = 0; i < players.size(); ++i) {
            const QString service = players.at(i);
            auto done = [this, generation, players, pending]() {
                if (--pending->left == 0 && generation == m_generation) {
                    choose(players, pending->entries, pending->statuses, pending->pids);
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
            auto processMessage = QDBusMessage::createMethodCall(u"org.freedesktop.DBus"_s, u"/org/freedesktop/DBus"_s, u"org.freedesktop.DBus"_s,
                                                                 u"GetConnectionUnixProcessID"_s);
            processMessage << service;
            auto *process = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(processMessage), this);
            connect(process, &QDBusPendingCallWatcher::finished, this, [i, pending, done](QDBusPendingCallWatcher *w) {
                w->deleteLater();
                QDBusPendingReply<uint> r = *w;
                if (!r.isError()) {
                    pending->pids[i] = playerProcess(static_cast<int>(r.value()));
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

void MediaPlayer::choose(const QStringList &services, const QStringList &entries, const QStringList &statuses, const QList<int> &pids)
{
    QString chosen;
    for (int i = 0; i < services.size(); ++i) {
        if (!matches(m_desktopId, entries.at(i), services.at(i), m_pid, pids.at(i))) {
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
    bus.connect(service, objectPath, playerInterface, u"Seeked"_s, this, SLOT(seeked(qlonglong)));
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
    // Where the track is goes stale with a new track, a pause or a start.
    bool moved = false;
    if (properties.contains(u"PlaybackStatus"_s)) {
        m_playing = properties.value(u"PlaybackStatus"_s).toString() == u"Playing"_s;
        moved = true;
    }
    if (properties.contains(u"Metadata"_s)) {
        const QVariant raw = properties.value(u"Metadata"_s);
        const QVariantMap metadata = raw.canConvert<QDBusArgument>() ? qdbus_cast<QVariantMap>(raw.value<QDBusArgument>()) : raw.toMap();
        m_title = metadata.value(u"xesam:title"_s).toString();
        const QVariant artist = metadata.value(u"xesam:artist"_s);
        m_artist = artist.typeId() == QMetaType::QStringList ? artist.toStringList().join(u", "_s) : artist.toString();
        m_length = metadata.value(u"mpris:length"_s).toLongLong();
        // An object path, though some players send a string.
        const QVariant track = metadata.value(u"mpris:trackid"_s);
        m_trackId = track.typeId() == qMetaTypeId<QDBusObjectPath>() ? track.value<QDBusObjectPath>().path() : track.toString();
        moved = true;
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
    if (properties.contains(u"CanSeek"_s)) {
        m_canSeek = properties.value(u"CanSeek"_s).toBool();
    }
    Q_EMIT stateChanged();
    // All the properties at once come with the position; a change of some does not.
    if (properties.contains(u"Position"_s)) {
        setPosition(properties.value(u"Position"_s).toLongLong());
    } else if (moved) {
        updatePosition();
    }
}

bool MediaPlayer::seekable() const
{
    // A live stream says no length, or an enormous one.
    constexpr qint64 week = 7LL * 24 * 3600 * 1000000;
    return m_canSeek && m_length > 0 && m_length < week;
}

QString MediaPlayer::timeText(qint64 microseconds)
{
    const qint64 seconds = qMax<qint64>(0, microseconds) / 1000000;
    // A QChar: Qt 6.8 cannot choose an arg() for a char16_t fill (BUG-106).
    constexpr QChar zero(u'0');
    const QString minutes = u"%1:%2"_s.arg(seconds / 60 % 60, seconds >= 3600 ? 2 : 1, 10, zero).arg(seconds % 60, 2, 10, zero);
    return seconds >= 3600 ? u"%1:%2"_s.arg(seconds / 3600).arg(minutes) : minutes;
}

void MediaPlayer::setPosition(qint64 position)
{
    if (position != m_position) {
        m_position = position;
        Q_EMIT positionChanged();
    }
}

void MediaPlayer::updatePosition()
{
    if (m_service.isEmpty()) {
        return;
    }
    auto message = QDBusMessage::createMethodCall(m_service, objectPath, u"org.freedesktop.DBus.Properties"_s, u"Get"_s);
    message << playerInterface << u"Position"_s;
    const int generation = m_positionGeneration;
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(message), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, generation](QDBusPendingCallWatcher *w) {
        w->deleteLater();
        QDBusPendingReply<QDBusVariant> r = *w;
        if (generation == m_positionGeneration && !r.isError()) {
            setPosition(r.value().variant().toLongLong());
        }
    });
}

void MediaPlayer::seeked(qlonglong position)
{
    ++m_positionGeneration;
    setPosition(position);
}

void MediaPlayer::seek(qint64 position)
{
    if (!seekable()) {
        return;
    }
    const qint64 target = qBound<qint64>(0, position, m_length);
    // By track, so that a jump asked for one track can't land in the next; a player
    // that names no track can only be moved from where it is.
    if (m_trackId.isEmpty()) {
        call(u"Seek"_s, {target - m_position});
    } else {
        call(u"SetPosition"_s, {QVariant::fromValue(QDBusObjectPath(m_trackId)), target});
    }
    // Shown at once; the next question to the player corrects it.
    ++m_positionGeneration;
    setPosition(target);
    // Players round, or stop at the nearest frame they can, and a paused one is not
    // asked again otherwise.
    QTimer::singleShot(300, this, &MediaPlayer::updatePosition);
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

void MediaPlayer::call(const QString &method, const QVariantList &arguments)
{
    if (m_service.isEmpty()) {
        return;
    }
    auto message = QDBusMessage::createMethodCall(m_service, objectPath, playerInterface, method);
    message.setArguments(arguments);
    QDBusConnection::sessionBus().asyncCall(message);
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
