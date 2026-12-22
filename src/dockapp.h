// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QIcon>
#include <QObject>
#include <QVariantMap>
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
    /// Goes up when the icon theme changes: read it where iconFill() is used.
    Q_PROPERTY(int iconThemeRevision READ iconThemeRevision NOTIFY iconThemeChanged)

public:
    explicit DockApp(QObject *parent = nullptr);

    bool startAtLogin() const;
    void setStartAtLogin(bool enable);

    QString version() const;
    int iconThemeRevision() const;

    /// How much of its square an icon (theme name or image file) fills, 0 to 1,
    /// by its longer side. 1 if it can't be loaded.
    Q_INVOKABLE qreal iconFill(const QString &icon, const QString &fallback = {}) const;

    /// How long KWin's minimise animation lasts at normal speed, in milliseconds: Magic
    /// Lamp's own setting (250 unless changed), 250 for the default Squash, 0 when
    /// neither is on. Read from kwinrc each time, so a change is seen at once.
    Q_INVOKABLE int minimizeAnimationMs() const;

    /// An icon by theme name or file path, ready to draw. (Kirigami.Icon loads a name in
    /// the background, which would leave a new icon's place empty for a few frames.)
    Q_INVOKABLE QIcon icon(const QString &name) const;

    /// The installed app behind a launcher URL: storageId, name and icon; empty if there is none.
    Q_INVOKABLE QVariantMap appInfo(const QString &launcherUrl) const;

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
    void iconThemeChanged();

private Q_SLOTS:
    void iconThemeSwitched();

private:
    QTimer *m_trim = nullptr;
    int m_iconThemeRevision = 0;
};
