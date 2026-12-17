// SPDX-License-Identifier: GPL-2.0-or-later

#include "launcherwindow.h"

#include <LayerShellQt/Window>

LauncherWindow::LauncherWindow(QWindow *parent)
    : ShellWindow(parent)
{
    LayerShellQt::Window *layer = layerWindow();
    layer->setScope(QStringLiteral("dock"));
    // Overlay: the launcher also opens above fullscreen windows.
    layer->setLayer(LayerShellQt::Window::LayerOverlay);
    layer->setAnchors(LayerShellQt::Window::Anchors(LayerShellQt::Window::AnchorTop | LayerShellQt::Window::AnchorBottom
                                                    | LayerShellQt::Window::AnchorLeft | LayerShellQt::Window::AnchorRight));
    // -1: cover the whole screen, ignoring space reserved by panels.
    layer->setExclusiveZone(-1);
    layer->setKeyboardInteractivity(LayerShellQt::Window::KeyboardInteractivityExclusive);
#ifdef HAVE_LAYERSHELL_ACTIVATE_ON_SHOW
    layer->setActivateOnShow(true);
#endif
}

bool LauncherWindow::underDock() const
{
    return m_underDock;
}

void LauncherWindow::setUnderDock(bool under)
{
    if (m_underDock == under) {
        return;
    }
    m_underDock = under;
    layerWindow()->setLayer(under ? LayerShellQt::Window::LayerTop : LayerShellQt::Window::LayerOverlay);
    Q_EMIT underDockChanged();
}
