// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include "shellwindow.h"

/*
 * The app launcher's surface: a transparent surface over the whole screen that
 * holds the keyboard while open, so typing searches at once and a click
 * anywhere outside the card closes it. Hidden until QML shows it. It sits on
 * the top layer, under its screen's dock (on the overlay layer meanwhile), so
 * the dock can still be clicked.
 */
class LauncherWindow : public ShellWindow
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit LauncherWindow(QWindow *parent = nullptr);
};
