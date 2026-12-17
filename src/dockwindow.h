// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include "shellwindow.h"

#include <QRect>

/*
 * The dock's top-level surface.
 *
 * Anchored to the bottom edge and spanning the full screen width. Only the
 * regions described by `inputRect` and `popupRect` take pointer input; the rest
 * of the (transparent) surface is click-through, which is what lets icons zoom
 * up over windows without blocking them.
 */
class DockWindow : public ShellWindow
{
    Q_OBJECT
    QML_ELEMENT

    /// Area of the window, in window coordinates, that accepts pointer input.
    Q_PROPERTY(QRect inputRect READ inputRect WRITE setInputRect NOTIFY inputRectChanged)

    /// A second input area, for a popup above the dock (the window preview).
    Q_PROPERTY(QRect popupRect READ popupRect WRITE setPopupRect NOTIFY popupRectChanged)

    /// Space reserved at the screen edge so maximised windows stop above the dock.
    Q_PROPERTY(int exclusiveZone READ exclusiveZone WRITE setExclusiveZone NOTIFY exclusiveZoneChanged)

    /// Lift the dock above overlay windows, for the full-screen launcher.
    Q_PROPERTY(bool overlay READ overlay WRITE setOverlay NOTIFY overlayChanged)

    /// Geometry of the screen the dock is on, in global (compositor) coordinates.
    Q_PROPERTY(QRect screenGeometry READ screenGeometry NOTIFY screenGeometryChanged)

public:
    explicit DockWindow(QWindow *parent = nullptr);

    QRect inputRect() const;
    void setInputRect(const QRect &rect);

    QRect popupRect() const;
    void setPopupRect(const QRect &rect);

    int exclusiveZone() const;
    void setExclusiveZone(int zone);

    bool overlay() const;
    void setOverlay(bool overlay);

    QRect screenGeometry() const;

    void componentComplete() override;

Q_SIGNALS:
    void inputRectChanged();
    void popupRectChanged();
    void exclusiveZoneChanged();
    void overlayChanged();
    void screenGeometryChanged();

private:
    void handleScreenGeometryChanged();
    void fitToScreen();
    void updateInputMask();

    QRect m_inputRect;
    QRect m_popupRect;
    int m_exclusiveZone = 0;
    bool m_overlay = false;
};
