// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QObject>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

class QAction;

/*
 * What the app launcher needs from the system: the installed applications,
 * starting them, the session actions, and the Super (Meta) key.
 */
class AppLauncher : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    /// Installed applications, sorted by name: { id, name, icon, category }. The category is the
    /// start menu's top-level one, empty for an app in none.
    Q_PROPERTY(QVariantList apps READ apps NOTIFY appsChanged)

    /// Who is logged in, and their picture (empty if they have none).
    Q_PROPERTY(QString userName READ userName CONSTANT)
    Q_PROPERTY(QString userPicture READ userPicture CONSTANT)

public:
    explicit AppLauncher(QObject *parent = nullptr);

    QVariantList apps() const;
    QString userName() const;
    QString userPicture() const;

    /// Let go of the list (a few hundred entries) until it is asked for again.
    Q_INVOKABLE void releaseApps();

    Q_INVOKABLE void launch(const QString &storageId);

    /// Ids of the applications used most, the most used first, as KDE's activity history has it.
    Q_INVOKABLE QStringList usedApps() const;

    Q_INVOKABLE void lockScreen();
    /// These three show Plasma's own confirmation screen first.
    Q_INVOKABLE void logOut();
    Q_INVOKABLE void restart();
    Q_INVOKABLE void shutDown();
    /// Suspend to RAM through Plasma's power management. False when it cannot.
    Q_INVOKABLE bool canSleep() const;
    Q_INVOKABLE void sleep();
    /// Open the Users page of System Settings.
    Q_INVOKABLE void accountSettings();
    /// Open one of the user's folders ("documents", "downloads", "pictures", "music", "videos", "home") in the file manager.
    Q_INVOKABLE void openFolder(const QString &name);

    /// Make the Super key open the launcher, or give the key back to whoever had it.
    Q_INVOKABLE void setSuperKeyEnabled(bool enabled);

    /// For `--cleanup`: drop the shortcut and give the Super key back, without a running dock.
    static void releaseSuperKey();

Q_SIGNALS:
    void appsChanged();
    void toggleRequested();

private:
    void reload();
    void load() const;

    mutable QVariantList m_apps;
    mutable bool m_loaded = false;
    QAction *m_toggle = nullptr;
};
