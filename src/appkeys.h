// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

class QAction;

/// Super+1 to Super+9, which open the first nine apps of the dock.
///
/// Plasma gives these keys to the "Activate Task Manager Entry" actions of its own task
/// manager, so, like the Super key of the launcher, they are taken from the current holder
/// when turned on (who held each is written to `powerdockrc`) and given back when turned off.
class AppKeys : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

public:
    explicit AppKeys(QObject *parent = nullptr);

    /// Take Super+1 to 9, or give them back to whoever had them.
    Q_INVOKABLE void setEnabled(bool enabled);

    /// For `--cleanup`: drop the shortcuts and give the keys back, without a running dock.
    static void releaseKeys();

Q_SIGNALS:
    /// The key for app number 1 to 9 was pressed.
    void pressed(int number);

private:
    QList<QAction *> m_actions; // m_actions[0] is for app 1
};
