// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QObject>
#include <QTimer>
#include <QtQml/qqmlregistration.h>

/// App-level things the dock and its settings window need: login start, defaults.
class DockApp : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    /// Whether PowerDock starts when the user logs in (~/.config/autostart).
    Q_PROPERTY(bool startAtLogin READ startAtLogin WRITE setStartAtLogin NOTIFY startAtLoginChanged)
    Q_PROPERTY(QString version READ version CONSTANT)

public:
    explicit DockApp(QObject *parent = nullptr);

    bool startAtLogin() const;
    void setStartAtLogin(bool enable);

    QString version() const;

    /// Delete the login entry, whatever it contains.
    static void removeAutostart();

    /// Ask KWin to fade every window except these; an empty list ends it.
    Q_INVOKABLE void highlightWindows(const QStringList &windowIds);

    /// Return memory freed by a window that was taken down to the system, a moment from now.
    Q_INVOKABLE void trimMemorySoon();

    /// Restore every setting to its default, except the pinned apps and on/off.
    Q_INVOKABLE void resetToDefaults();

Q_SIGNALS:
    void startAtLoginChanged();

private:
    QTimer *m_trim = nullptr;
};
