// SPDX-License-Identifier: GPL-2.0-or-later

#include "popupwindow.h"

PopupWindow::PopupWindow(QWindow *parent)
    : ShellWindow(parent, false)
{
    setFlags(Qt::Popup | Qt::FramelessWindowHint);
}
