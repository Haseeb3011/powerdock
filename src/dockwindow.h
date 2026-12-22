// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include "shellwindow.h"

#include <QRect>

#include <memory>

class PanelSpace;

/*
 * The dock's top-level surface.
 *
 * Anchored to one edge of the screen (bottom, left or right) and spanning all of
 * it. Only the
 * described by `inputRect` and `popupRect` take pointer input; the rest
 * of the (transparent) surface is click-through, which is what lets icons zoom
 * over windows without blocking them.
 */
class DockWindow : public ShellWindow
{
    Q_OBJECT
    QML_ELEMENT

    /// The screen edge, as DockSettings.screenEdge. Fixed once the window is shown.
    Q_PROPERTY(int edge READ edge WRITE setEdge NOTIFY edgeChanged)

    /// How far the surface reaches in from its edge. Along the edge it fills the screen.
    Q_PROPERTY(int thickness READ thickness WRITE setThickness NOTIFY thicknessChanged)

    /// Area of the window, in window coordinates, that accepts pointer input.
    Q_PROPERTY(QRect inputRect READ inputRect WRITE setInputRect NOTIFY inputRectChanged)

    /// A second input area, for a popup above the dock (the window preview).
    Q_PROPERTY(QRect popupRect READ popupRect WRITE setPopupRect NOTIFY popupRectChanged)

    /// Space to keep clear at the screen edge, so that maximised windows stop
    /// short of the dock; 0 for none. Plasma's panels share it (PanelSpace).
    Q_PROPERTY(int reservedSpace READ reservedSpace WRITE setReservedSpace NOTIFY reservedSpaceChanged)

    /// The dock's length with its icons as small as it lets them get.
    Q_PROPERTY(int shortestLength READ shortestLength WRITE setShortestLength NOTIFY shortestLengthChanged)

    /// The length panels on the same edge leave the dock; 0 when they don't limit it.
    Q_PROPERTY(int lengthLimit READ lengthLimit NOTIFY lengthLimitChanged)

    /// How far in from the screen edge the dock stands, inside a panel; 0 usually.
    Q_PROPERTY(int edgeOffset READ edgeOffset NOTIFY edgeOffsetChanged)

    /// Lift the dock above overlay windows, for the full-screen launcher.
    Q_PROPERTY(bool overlay READ overlay WRITE setOverlay NOTIFY overlayChanged)

    /// Geometry of the screen the dock is on, in global (compositor) coordinates.
    Q_PROPERTY(QRect screenGeometry READ screenGeometry NOTIFY screenGeometryChanged)

public:
    enum Edge {
        BottomEdge = 0,
        LeftEdge = 1,
        RightEdge = 2,
    };

    explicit DockWindow(QWindow *parent = nullptr);
    ~DockWindow() override;

    int edge() const;
    void setEdge(int edge);

    int thickness() const;
    void setThickness(int thickness);

    QRect inputRect() const;
    void setInputRect(const QRect &rect);

    QRect popupRect() const;
    void setPopupRect(const QRect &rect);

    int reservedSpace() const;
    void setReservedSpace(int space);

    int shortestLength() const;
    void setShortestLength(int length);

    int lengthLimit() const;
    int edgeOffset() const;

    /// Where PanelSpace puts the dock's surface.
    void place(int zone, int offset, int lengthLimit);

    bool overlay() const;
    void setOverlay(bool overlay);

    QRect screenGeometry() const;

    void componentComplete() override;

Q_SIGNALS:
    void edgeChanged();
    void thicknessChanged();
    void inputRectChanged();
    void popupRectChanged();
    void reservedSpaceChanged();
    void shortestLengthChanged();
    void lengthLimitChanged();
    void edgeOffsetChanged();
    void overlayChanged();
    void screenGeometryChanged();

private:
    void handleScreenGeometryChanged();
    void fitToScreen();
    void updateInputMask();
    void updateInputMaskSoon();
    void applyEdge();
    void applyThickness();

    int m_edge = BottomEdge;
    int m_thickness = 0;
    bool m_complete = false;
    QRect m_inputRect;
    QRect m_popupRect;
    int m_reservedSpace = 0;
    int m_shortestLength = 0;
    int m_lengthLimit = 0;
    int m_edgeOffset = 0;
    int m_surfaceZone = 0;
    bool m_overlay = false;
    bool m_maskOutdated = false;
    std::unique_ptr<PanelSpace> m_panelSpace; // last: it goes before the rest
};
