// SPDX-License-Identifier: GPL-2.0-or-later

#include "dockwindow.h"

#include <QGuiApplication>
#include <QRegion>
#include <QScreen>

#include <LayerShellQt/Window>

DockWindow::DockWindow(QWindow *parent)
    : ShellWindow(parent)
{
    LayerShellQt::Window *layer = layerWindow();
    layer->setScope(QStringLiteral("dock"));
    layer->setLayer(LayerShellQt::Window::LayerTop);
    layer->setAnchors(LayerShellQt::Window::Anchors(LayerShellQt::Window::AnchorBottom | LayerShellQt::Window::AnchorLeft
                                                    | LayerShellQt::Window::AnchorRight));
    layer->setExclusiveEdge(LayerShellQt::Window::AnchorBottom);
    layer->setExclusiveZone(m_exclusiveZone);
    layer->setKeyboardInteractivity(LayerShellQt::Window::KeyboardInteractivityNone);
#ifdef HAVE_LAYERSHELL_ACTIVATE_ON_SHOW
    layer->setActivateOnShow(false);
#endif

    connect(this, &QWindow::screenChanged, this, [this](QScreen *newScreen) {
        if (newScreen) {
            connect(newScreen, &QScreen::geometryChanged, this, &DockWindow::handleScreenGeometryChanged, Qt::UniqueConnection);
        }
        handleScreenGeometryChanged();
    });
}

QRect DockWindow::inputRect() const
{
    return m_inputRect;
}

void DockWindow::setInputRect(const QRect &rect)
{
    if (m_inputRect == rect) {
        return;
    }
    m_inputRect = rect;
    updateInputMask();
    Q_EMIT inputRectChanged();
}

QRect DockWindow::popupRect() const
{
    return m_popupRect;
}

void DockWindow::setPopupRect(const QRect &rect)
{
    if (m_popupRect == rect) {
        return;
    }
    m_popupRect = rect;
    updateInputMask();
    Q_EMIT popupRectChanged();
}

int DockWindow::exclusiveZone() const
{
    return m_exclusiveZone;
}

void DockWindow::setExclusiveZone(int zone)
{
    if (m_exclusiveZone == zone) {
        return;
    }
    m_exclusiveZone = zone;
    layerWindow()->setExclusiveZone(zone);
    Q_EMIT exclusiveZoneChanged();
}

bool DockWindow::overlay() const
{
    return m_overlay;
}

void DockWindow::setOverlay(bool overlay)
{
    if (m_overlay == overlay) {
        return;
    }
    m_overlay = overlay;
    layerWindow()->setLayer(overlay ? LayerShellQt::Window::LayerOverlay : LayerShellQt::Window::LayerTop);
    requestUpdate(); // the change is applied with the next frame
    Q_EMIT overlayChanged();
}

QRect DockWindow::screenGeometry() const
{
    return screen() ? screen()->geometry() : QRect();
}

void DockWindow::componentComplete()
{
    if (QScreen *s = screen()) {
        connect(s, &QScreen::geometryChanged, this, &DockWindow::handleScreenGeometryChanged, Qt::UniqueConnection);
    }
    fitToScreen();
    updateInputMask();
    show();
}

void DockWindow::handleScreenGeometryChanged()
{
    fitToScreen();
    Q_EMIT screenGeometryChanged();
}

void DockWindow::fitToScreen()
{
    QScreen *s = screen() ? screen() : QGuiApplication::primaryScreen();
    if (!s) {
        return;
    }
    if (screen() != s) {
        setScreen(s);
    }
    // Anchored left+right, so the compositor stretches us anyway; keep Qt's idea in sync.
    setWidth(s->geometry().width());
}

void DockWindow::updateInputMask()
{
    QRegion region;
    if (!m_inputRect.isEmpty()) {
        region += m_inputRect;
    }
    if (!m_popupRect.isEmpty()) {
        region += m_popupRect;
    }
    // Never leave the surface without a mask: an empty QRegion means "accept input everywhere".
    setMask(region.isEmpty() ? QRegion(QRect(0, height() - 1, width(), 1)) : region);
}
