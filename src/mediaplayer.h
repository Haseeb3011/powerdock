// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QList>
#include <QObject>
#include <QStringList>
#include <QTimer>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

/// The music player of an app, found by MPRIS (the standard D-Bus interface of players and browsers).
///
/// It does nothing until `desktopId` is set, which the window preview does while the
/// pointer is on an app, and lets go of the bus when it is cleared.
class MediaPlayer : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    /// The app's desktop file id, as the task list gives it ("spotify", "org.kde.dolphin.desktop").
    Q_PROPERTY(QString desktopId READ desktopId WRITE setDesktopId NOTIFY desktopIdChanged)
    /// The process that shows the app's windows (0 when not known). A player of another process is not the app's.
    Q_PROPERTY(int pid READ pid WRITE setPid NOTIFY pidChanged)
    Q_PROPERTY(bool available READ available NOTIFY stateChanged)
    Q_PROPERTY(bool playing READ playing NOTIFY stateChanged)
    Q_PROPERTY(QString title READ title NOTIFY stateChanged)
    Q_PROPERTY(QString artist READ artist NOTIFY stateChanged)
    Q_PROPERTY(bool canPrevious READ canPrevious NOTIFY stateChanged)
    Q_PROPERTY(bool canNext READ canNext NOTIFY stateChanged)
    Q_PROPERTY(bool canPlayPause READ canPlayPause NOTIFY stateChanged)
    /// Whether the player can jump within a track of known length (not a live stream).
    Q_PROPERTY(bool seekable READ seekable NOTIFY stateChanged)
    /// Of the track, in microseconds (0 when not told).
    Q_PROPERTY(qint64 length READ length NOTIFY stateChanged)
    /// Where the track is, in microseconds, as last asked: players don't announce it (see updatePosition).
    Q_PROPERTY(qint64 position READ position NOTIFY positionChanged)

public:
    explicit MediaPlayer(QObject *parent = nullptr);

    QString desktopId() const { return m_desktopId; }
    void setDesktopId(const QString &id);
    int pid() const { return m_pid; }
    void setPid(int pid);
    bool available() const { return !m_service.isEmpty(); }
    bool playing() const { return m_playing; }
    QString title() const { return m_title; }
    QString artist() const { return m_artist; }
    bool canPrevious() const { return m_canPrevious; }
    bool canNext() const { return m_canNext; }
    bool canPlayPause() const { return m_canPlayPause; }
    bool seekable() const;
    qint64 length() const { return m_length; }
    qint64 position() const { return m_position; }

    Q_INVOKABLE void playPause();
    Q_INVOKABLE void previous();
    Q_INVOKABLE void next();
    /// Ask the player where its track is.
    Q_INVOKABLE void updatePosition();
    /// Jump to a position in the track, in microseconds.
    Q_INVOKABLE void seek(qint64 position);
    /// "1:17", or "1:02:03" from an hour on.
    Q_INVOKABLE static QString timeText(qint64 microseconds);

    /// Whether a player with this MPRIS desktop entry and bus name belongs to the app.
    /// When the app's process and the player's are both known, they decide; otherwise the names do.
    /// (Public so that it can be tried without a bus.)
    static bool matches(const QString &appId, const QString &desktopEntry, const QString &busName, int appPid = 0, int playerPid = 0);

Q_SIGNALS:
    void desktopIdChanged();
    void pidChanged();
    void stateChanged();
    void positionChanged();

private Q_SLOTS:
    void propertiesChanged(const QString &interface, const QVariantMap &changed, const QStringList &invalidated);
    void ownerChanged(const QString &name, const QString &oldOwner, const QString &newOwner);
    void seeked(qlonglong position);

private:
    void search();
    void choose(const QStringList &services, const QStringList &entries, const QStringList &statuses, const QList<int> &pids);
    void use(const QString &service);
    void letGo();
    void read(const QVariantMap &properties);
    void call(const QString &method, const QVariantList &arguments = {});
    void setPosition(qint64 position);

    QString m_desktopId;
    int m_pid = 0;
    QTimer *m_searchTimer = nullptr; // one search for a change of both properties
    QString m_service;
    bool m_playing = false;
    QString m_title;
    QString m_artist;
    bool m_canPrevious = false;
    bool m_canNext = false;
    bool m_canPlayPause = false;
    bool m_canSeek = false;
    qint64 m_length = 0;
    qint64 m_position = 0;
    QString m_trackId;
    int m_positionGeneration = 0; // an answer asked before a seek is out of date
    int m_generation = 0; // answers from an older search are dropped
};
