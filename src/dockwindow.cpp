// SPDX-License-Identifier: GPL-2.0-or-later

#include "dockwindow.h"

#include "panelspace.h"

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
    applyEdge();
    layer->setExclusiveZone(m_surfaceZone);
    m_panelSpace = std::make_unique<PanelSpace>(this);
    layer->setKeyboardInteractivity(LayerShellQt::Window::KeyboardInteractivityNone);
#ifdef HAVE_LAYERSHELL_ACTIVATE_ON_SHOW
    layer->setActivateOnShow(false);
#endif

    connect(this, &QQuickWindow::afterAnimating, this, [this] {
        if (m_maskOutdated) {
            updateInputMask();
        }
    });
    connect(this, &QWindow::screenChanged, this, [this](QScreen *newScreen) {
        if (newScreen) {
            connect(newScreen, &QScreen::geometryChanged, this, &DockWindow::handleScreenGeometryChanged, Qt::UniqueConnection);
        }
        handleScreenGeometryChanged();
        m_panelSpace->reset();
    });
}

DockWindow::~DockWindow() = default;

void DockWindow::applyEdge()
{
    using Layer = LayerShellQt::Window;
    const Layer::Anchor edge = m_edge == LeftEdge ? Layer::AnchorLeft : m_edge == RightEdge ? Layer::AnchorRight : Layer::AnchorBottom;
    // And both sides next to it, so that the surface runs the whole edge.
    Layer::Anchors anchors(edge);
    anchors.setFlag(m_edge == BottomEdge ? Layer::AnchorLeft : Layer::AnchorTop);
    anchors.setFlag(m_edge == BottomEdge ? Layer::AnchorRight : Layer::AnchorBottom);
    layerWindow()->setAnchors(anchors);
    layerWindow()->setExclusiveEdge(edge);
}

int DockWindow::edge() const
{
    return m_edge;
}

void DockWindow::setEdge(int edge)
{
    // A dock on another edge is another window: Main.qml makes it anew.
    if (m_complete || m_edge == edge || edge < BottomEdge || edge > RightEdge) {
        return;
    }
    m_edge = edge;
    applyEdge();
    applyThickness();
    Q_EMIT edgeChanged();
}

int DockWindow::thickness() const
{
    return m_thickness;
}

void DockWindow::setThickness(int thickness)
{
    if (m_thickness == thickness) {
        return;
    }
    m_thickness = thickness;
    applyThickness();
    Q_EMIT thicknessChanged();
}

void DockWindow::applyThickness()
{
    if (m_thickness <= 0) {
        return;
    }
    if (m_edge == BottomEdge) {
        setHeight(m_thickness);
    } else {
        setWidth(m_thickness);
    }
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
    updateInputMaskSoon();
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
    updateInputMaskSoon();
    Q_EMIT popupRectChanged();
}

int DockWindow::reservedSpace() const
{
    return m_reservedSpace;
}

void DockWindow::setReservedSpace(int space)
{
    if (m_reservedSpace == space) {
        return;
    }
    m_reservedSpace = space;
    m_panelSpace->setWanted(space);
    Q_EMIT reservedSpaceChanged();
}

int DockWindow::shortestLength() const
{
    return m_shortestLength;
}

void DockWindow::setShortestLength(int length)
{
    if (m_shortestLength == length) {
        return;
    }
    m_shortestLength = length;
    m_panelSpace->setShortest(length);
    Q_EMIT shortestLengthChanged();
}

int DockWindow::lengthLimit() const
{
    return m_lengthLimit;
}

int DockWindow::edgeOffset() const
{
    return m_edgeOffset;
}

void DockWindow::place(int zone, int offset, int lengthLimit)
{
    if (zone != m_surfaceZone || offset != m_edgeOffset) {
        m_surfaceZone = zone;
        layerWindow()->setExclusiveZone(zone);
        layerWindow()->setMargins(QMargins(m_edge == LeftEdge ? offset : 0, 0,
                                           m_edge == RightEdge ? offset : 0, m_edge == BottomEdge ? offset : 0));
        requestUpdate(); // the change is applied with the next frame
    }
    if (offset != m_edgeOffset) {
        m_edgeOffset = offset;
        Q_EMIT edgeOffsetChanged();
    }
    if (lengthLimit != m_lengthLimit) {
        m_lengthLimit = lengthLimit;
        Q_EMIT lengthLimitChanged();
    }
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
    m_complete = true;
    if (QScreen *s = screen()) {
        connect(s, &QScreen::geometryChanged, this, &DockWindow::handleScreenGeometryChanged, Qt::UniqueConnection);
    }
    fitToScreen();
    updateInputMask();
    // Now that the screen and the edge are settled.
    m_panelSpace->start();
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
    // Anchored to both ends of the edge, so the compositor stretches us anyway (to what
    // panels leave free); keep Qt's idea in sync.
    if (m_edge == BottomEdge) {
        setWidth(s->geometry().width());
    } else {
        setHeight(s->geometry().height());
    }
}

// The rectangle's sides change one after the other, and the mask is applied with the
// next frame anyway: set it once, for that frame.
void DockWindow::updateInputMaskSoon()
{
    m_maskOutdated = true;
    update();
}

void DockWindow::updateInputMask()
{
    m_maskOutdated = false;
    QRegion region;
    if (!m_inputRect.isEmpty()) {
        region += m_inputRect;
    }
    if (!m_popupRect.isEmpty()) {
        region += m_popupRect;
    }
    // Never leave the surface without a mask: an empty QRegion means "accept input everywhere".
    if (region.isEmpty()) {
        region = m_edge == LeftEdge ? QRect(0, 0, 1, height())
            : m_edge == RightEdge   ? QRect(width() - 1, 0, 1, height())
                                    : QRect(0, height() - 1, width(), 1);
    }
    setMask(region);
}
