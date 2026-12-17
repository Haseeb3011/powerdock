// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include "shellwindow.h"

/*
 * The app launcher's surface: a transparent overlay over the whole screen that
 * holds the keyboard while open, so typing searches at once and a click
 * anywhere outside the card closes it. Hidden until QML shows it.
 */
class LauncherWindow : public ShellWindow
{
    Q_OBJECT
    QML_ELEMENT

    /// One layer down, so that a dock can stay above it. Set before showing.
    Q_PROPERTY(bool underDock READ underDock WRITE setUnderDock NOTIFY underDockChanged)

public:
    explicit LauncherWindow(QWindow *parent = nullptr);

    bool underDock() const;
    void setUnderDock(bool under);

Q_SIGNALS:
    void underDockChanged();

private:
    bool m_underDock = false;
};
