// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QHash>
#include <QPointer>
#include <QRegion>
#include <QQmlParserStatus>
#include <QQuickItem>
#include <QQuickWindow>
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
 * Common base of PowerDock's surfaces: a transparent window that applies the
 * Plasma Style's blur and contrast behind chosen items. A Wayland layer-shell
 * surface, except for popups.
 */
class ShellWindow : public QQuickWindow, public QQmlParserStatus
{
    Q_OBJECT
    Q_INTERFACES(QQmlParserStatus)
    QML_ELEMENT
    QML_UNCREATABLE("Use DockWindow, LauncherWindow or PopupWindow")

    /// Items whose shapes receive Plasma's blur and background contrast.
    /// Normally KSvg.FrameSvgItems: their frame shape is used.
    /// The screen the window is on (connector name). Set it before showing the
    /// window; empty leaves the choice to KWin, which takes the active screen.
    Q_PROPERTY(QString screenName READ screenName WRITE setScreenName NOTIFY screenNameChanged)

    Q_PROPERTY(QList<QQuickItem *> blurItems READ blurItems WRITE setBlurItems NOTIFY blurItemsChanged)

public:
    /// `layerShell` is false for a popup of one of the other surfaces.
    explicit ShellWindow(QWindow *parent = nullptr, bool layerShell = true);
    ~ShellWindow() override;

    QString screenName() const;
    void setScreenName(const QString &name);

    QList<QQuickItem *> blurItems() const;
    void setBlurItems(const QList<QQuickItem *> &items);

    /// Re-send the blur region, e.g. while blurred items move by a transform.
    Q_INVOKABLE void scheduleEffectsUpdate();

    void classBegin() override;
    void componentComplete() override;

Q_SIGNALS:
    void screenNameChanged();
    void blurItemsChanged();

protected:
    /// Configured by subclasses in their constructors. Null for a popup.
    LayerShellQt::Window *layerWindow() const;

private:
    QRegion blurRegion();
    void sendEffects();
    void blurNothing();

    LayerShellQt::Window *m_layerWindow = nullptr;
    std::unique_ptr<Plasma::Theme> m_theme;
    QList<QPointer<QQuickItem>> m_blurItems;
    QHash<QString, KSvg::FrameSvg *> m_frameSvgs;
    bool m_effectsUpdatePending = false;
    // The blur region of the frame being drawn, until it is sent.
    QRegion m_region;
    QRegion m_sentRegion;
    bool m_regionReady = false;
    QMetaObject::Connection m_visibleConnection;
};
