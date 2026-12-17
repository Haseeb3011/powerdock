// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QHash>
#include <QPointer>
#include <QQmlParserStatus>
#include <QQuickItem>
#include <QQuickWindow>
#include <QRect>
#include <QtQml/qqmlregistration.h>

#include <memory>

namespace Plasma
{
class Theme;
}

namespace KSvg
{
class FrameSvg;
}

namespace LayerShellQt
{
class Window;
}

/*
 * The dock's top-level surface.
 *
 * A Wayland layer-shell surface anchored to the bottom edge and spanning the
 * full screen width. Only the region described by `inputRect` takes pointer
 * input; the rest of the (transparent) surface is click-through, which is what
 * lets icons zoom up over windows without blocking them.
 */
class DockWindow : public QQuickWindow, public QQmlParserStatus
{
    Q_OBJECT
    Q_INTERFACES(QQmlParserStatus)
    QML_ELEMENT

    /// Items whose shapes receive Plasma's blur and background contrast.
    /// Normally KSvg.FrameSvgItems: their mask() is used when available.
    Q_PROPERTY(QList<QQuickItem *> blurItems READ blurItems WRITE setBlurItems NOTIFY blurItemsChanged)

    /// Area of the window, in window coordinates, that accepts pointer input.
    Q_PROPERTY(QRect inputRect READ inputRect WRITE setInputRect NOTIFY inputRectChanged)

    /// A second input area, for a popup above the dock (the window preview).
    Q_PROPERTY(QRect popupRect READ popupRect WRITE setPopupRect NOTIFY popupRectChanged)

    /// Space reserved at the screen edge so maximised windows stop above the dock.
    Q_PROPERTY(int exclusiveZone READ exclusiveZone WRITE setExclusiveZone NOTIFY exclusiveZoneChanged)

    /// Geometry of the screen the dock is on, in global (compositor) coordinates.
    Q_PROPERTY(QRect screenGeometry READ screenGeometry NOTIFY screenGeometryChanged)

public:
    explicit DockWindow(QWindow *parent = nullptr);
    ~DockWindow() override;

    QList<QQuickItem *> blurItems() const;
    void setBlurItems(const QList<QQuickItem *> &items);

    QRect inputRect() const;
    void setInputRect(const QRect &rect);

    QRect popupRect() const;
    void setPopupRect(const QRect &rect);

    int exclusiveZone() const;
    void setExclusiveZone(int zone);

    QRect screenGeometry() const;

    /// Re-send the blur region, e.g. while blurred items move by a transform.
    Q_INVOKABLE void scheduleEffectsUpdate();

    void classBegin() override;
    void componentComplete() override;

Q_SIGNALS:
    void blurItemsChanged();
    void inputRectChanged();
    void popupRectChanged();
    void exclusiveZoneChanged();
    void screenGeometryChanged();

private:
    void handleScreenGeometryChanged();
    void fitToScreen();
    void updateEffects();
    void updateInputMask();

    LayerShellQt::Window *m_layerWindow = nullptr;
    std::unique_ptr<Plasma::Theme> m_theme;
    QList<QPointer<QQuickItem>> m_blurItems;
    QHash<QString, KSvg::FrameSvg *> m_frameSvgs;
    QRect m_inputRect;
    QRect m_popupRect;
    int m_exclusiveZone = 0;
    bool m_effectsUpdatePending = false;
};
