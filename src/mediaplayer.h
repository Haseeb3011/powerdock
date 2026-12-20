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

    Q_INVOKABLE void playPause();
    Q_INVOKABLE void previous();
    Q_INVOKABLE void next();

    /// Whether a player with this MPRIS desktop entry and bus name belongs to the app.
    /// When the app's process and the player's are both known, they decide; otherwise the names do.
    /// (Public so that it can be tried without a bus.)
    static bool matches(const QString &appId, const QString &desktopEntry, const QString &busName, int appPid = 0, int playerPid = 0);

Q_SIGNALS:
    void desktopIdChanged();
    void pidChanged();
    void stateChanged();

private Q_SLOTS:
    void propertiesChanged(const QString &interface, const QVariantMap &changed, const QStringList &invalidated);
    void ownerChanged(const QString &name, const QString &oldOwner, const QString &newOwner);

private:
    void search();
    void choose(const QStringList &services, const QStringList &entries, const QStringList &statuses, const QList<int> &pids);
    void use(const QString &service);
    void letGo();
    void read(const QVariantMap &properties);
    void call(const QString &method);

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
    int m_generation = 0; // answers from an older search are dropped
};
