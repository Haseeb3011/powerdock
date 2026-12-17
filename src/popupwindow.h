// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include "shellwindow.h"

/*
 * A popup of one of PowerDock's surfaces (an open folder in the launcher): a
 * window of its own, so that the compositor blurs what is behind it by the
 * Plasma Style's settings, as it does for Plasma's popups. It takes the
 * keyboard while open and the compositor closes it on a click elsewhere.
 */
class PopupWindow : public ShellWindow
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit PopupWindow(QWindow *parent = nullptr);
};
