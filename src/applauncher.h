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

    /// Installed applications, sorted by name: { id, name, genericName, keywords, icon }.
    Q_PROPERTY(QVariantList apps READ apps NOTIFY appsChanged)

public:
    explicit AppLauncher(QObject *parent = nullptr);

    QVariantList apps() const;

    Q_INVOKABLE void launch(const QString &storageId);

    Q_INVOKABLE void lockScreen();
    /// These three show Plasma's own confirmation screen first.
    Q_INVOKABLE void logOut();
    Q_INVOKABLE void restart();
    Q_INVOKABLE void shutDown();

    /// Make the Super key open the launcher, or give the key back to whoever had it.
    Q_INVOKABLE void setSuperKeyEnabled(bool enabled);

    /// For `--cleanup`: drop the shortcut and give the Super key back, without a running dock.
    static void releaseSuperKey();

Q_SIGNALS:
    void appsChanged();
    void toggleRequested();

private:
    void reload();

    QVariantList m_apps;
    QAction *m_toggle = nullptr;
};
