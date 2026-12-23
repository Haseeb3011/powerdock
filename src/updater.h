// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QObject>
#include <QString>
#include <QTimer>
#include <QtQml/qqmlregistration.h>

class QJSEngine;
class QQmlEngine;

/// Looks for a newer release on GitHub, and starts update.sh to install it apart from
/// the dock it replaces (ADR-102). Looks when asked, and once a day if that is on
/// (ADR-103); builds nothing until Update is pressed.
class Updater : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(State state READ state NOTIFY changed)
    /// The release the state is about, like "0.4.1".
    Q_PROPERTY(QString version READ version NOTIFY changed)
    /// The installer's last line while it runs, or why the check failed.
    Q_PROPERTY(QString message READ message NOTIFY changed)
    /// The version that was installed before the last update, if it is kept.
    Q_PROPERTY(QString previousVersion READ previousVersion NOTIFY changed)
    /// Whether this copy is the one in ~/.local that update.sh replaces.
    Q_PROPERTY(bool canInstall READ canInstall CONSTANT)

public:
    enum State {
        Idle,
        Checking,
        UpToDate,
        Available,
        CheckFailed,
        Installing,
        Updated,
        WentBack,
        RolledBack,
        Failed,
    };
    Q_ENUM(State)

    // No default argument: QML must get the instance below, not make its own.
    explicit Updater(QObject *parent);
    static Updater *instance();
    static Updater *create(QQmlEngine *, QJSEngine *);

    /// Look once a day, and say so when there is something newer (ADR-103).
    void setAutomatic(bool on);
    /// `powerdock --latest-release`: ask GitHub, print the newest release's tag, leave.
    static int printLatestRelease(int argc, char **argv);
    /// The daily look, if a day has passed since the last one.
    void checkIfDue();

    State state() const;
    QString version() const;
    QString message() const;
    QString previousVersion() const;
    bool canInstall() const;

    Q_INVOKABLE void check();
    /// Look again at what update.sh last wrote.
    Q_INVOKABLE void refresh();
    Q_INVOKABLE void install();
    Q_INVOKABLE void goBack();
    /// The same update in a terminal, which can ask for a password for missing packages.
    Q_INVOKABLE void installInTerminal();
    Q_INVOKABLE void openReleasePage();
    Q_INVOKABLE void openLog();

    /// The version in a tag name ("v0.4.1" gives "0.4.1"), empty if it is not one.
    static QString versionFromTag(const QString &tag);
    static bool isNewer(const QString &latest, const QString &current);
    /// Where update.sh writes what it did.
    static QString stateDir();

Q_SIGNALS:
    void changed();
    /// The notification about a new version was clicked.
    void showRequested();

private Q_SLOTS:
    void notificationClicked(uint id, const QString &action);

private:
    void setState(State state, const QString &message = {});
    void run(const QString &argument);
    void readRecord();
    void fetch(bool automatic);
    void answered(bool automatic, bool failed, const QString &answer);
    void notify(const QString &version);

    State m_state = Idle;
    QString m_version;
    QString m_message;
    QString m_record; // what update.sh wrote, as last read
    QTimer m_watch;
    QTimer m_daily;
    bool m_automatic = false;
    uint m_notification = 0;
};
