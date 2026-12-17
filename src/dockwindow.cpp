// SPDX-License-Identifier: GPL-2.0-or-later

#include "dockwindow.h"

#include <QGuiApplication>
#include <QMetaMethod>
#include <QRegion>
#include <QScreen>

#include <KSvg/FrameSvg>
#include <KWindowEffects>
#include <LayerShellQt/Window>
#include <Plasma/Theme>

DockWindow::DockWindow(QWindow *parent)
    : QQuickWindow(parent)
    , m_theme(std::make_unique<Plasma::Theme>())
{
    setColor(Qt::transparent);
    setFlag(Qt::FramelessWindowHint);

    // Must be configured before the platform window is created (i.e. before show()).
    m_layerWindow = LayerShellQt::Window::get(this);
    m_layerWindow->setScope(QStringLiteral("dock"));
    m_layerWindow->setLayer(LayerShellQt::Window::LayerTop);
    m_layerWindow->setAnchors(LayerShellQt::Window::Anchors(LayerShellQt::Window::AnchorBottom | LayerShellQt::Window::AnchorLeft
                                                            | LayerShellQt::Window::AnchorRight));
    m_layerWindow->setExclusiveEdge(LayerShellQt::Window::AnchorBottom);
    m_layerWindow->setExclusiveZone(m_exclusiveZone);
    m_layerWindow->setKeyboardInteractivity(LayerShellQt::Window::KeyboardInteractivityNone);
    m_layerWindow->setActivateOnShow(false);
    m_layerWindow->setWantsToBeOnActiveScreen(false);

    connect(m_theme.get(), &Plasma::Theme::themeChanged, this, &DockWindow::scheduleEffectsUpdate);
    connect(
        this,
        &QQuickWindow::afterSynchronizing,
        this,
        [this] {
            if (m_effectsUpdatePending) {
                m_effectsUpdatePending = false;
                updateEffects();
            }
        },
        Qt::QueuedConnection);
    connect(this, &QWindow::widthChanged, this, &DockWindow::scheduleEffectsUpdate);
    connect(this, &QWindow::heightChanged, this, &DockWindow::scheduleEffectsUpdate);
    connect(this, &QWindow::screenChanged, this, [this](QScreen *newScreen) {
        if (newScreen) {
            connect(newScreen, &QScreen::geometryChanged, this, &DockWindow::handleScreenGeometryChanged, Qt::UniqueConnection);
        }
        handleScreenGeometryChanged();
    });
}

DockWindow::~DockWindow() = default;

QList<QQuickItem *> DockWindow::blurItems() const
{
    QList<QQuickItem *> items;
    for (const auto &item : m_blurItems) {
        if (item) {
            items.append(item);
        }
    }
    return items;
}

void DockWindow::setBlurItems(const QList<QQuickItem *> &items)
{
    if (blurItems() == items) {
        return;
    }
    for (const auto &item : std::as_const(m_blurItems)) {
        if (item) {
            disconnect(item, nullptr, this, nullptr);
        }
    }
    m_blurItems.clear();

    const QMetaMethod slot = metaObject()->method(metaObject()->indexOfMethod("scheduleEffectsUpdate()"));
    Q_ASSERT(slot.isValid());
    for (QQuickItem *item : items) {
        if (!item) {
            continue;
        }
        m_blurItems.append(item);
        connect(item, &QQuickItem::xChanged, this, &DockWindow::scheduleEffectsUpdate);
        connect(item, &QQuickItem::yChanged, this, &DockWindow::scheduleEffectsUpdate);
        connect(item, &QQuickItem::widthChanged, this, &DockWindow::scheduleEffectsUpdate);
        connect(item, &QQuickItem::heightChanged, this, &DockWindow::scheduleEffectsUpdate);
        connect(item, &QQuickItem::visibleChanged, this, &DockWindow::scheduleEffectsUpdate);
        connect(item, &QQuickItem::opacityChanged, this, &DockWindow::scheduleEffectsUpdate);

        // FrameSvgItem announces a new shape (theme change, resize) via maskChanged.
        const QMetaObject *mo = item->metaObject();
        const int signalIndex = mo->indexOfSignal("maskChanged()");
        if (signalIndex >= 0) {
            connect(item, mo->method(signalIndex), this, slot);
        }
    }

    scheduleEffectsUpdate();
    Q_EMIT blurItemsChanged();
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
    m_layerWindow->setExclusiveZone(zone);
    Q_EMIT exclusiveZoneChanged();
}

QRect DockWindow::screenGeometry() const
{
    return screen() ? screen()->geometry() : QRect();
}

void DockWindow::classBegin()
{
}

void DockWindow::componentComplete()
{
    if (QScreen *s = screen()) {
        connect(s, &QScreen::geometryChanged, this, &DockWindow::handleScreenGeometryChanged, Qt::UniqueConnection);
    }
    fitToScreen();
    updateInputMask();
    show();
    updateEffects();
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

void DockWindow::handleScreenGeometryChanged()
{
    fitToScreen();
    Q_EMIT screenGeometryChanged();
}

void DockWindow::scheduleEffectsUpdate()
{
    // Coalesce the many geometry changes of one animation frame into one
    // protocol update, sent after the next scene sync: FrameSvgItem only
    // resizes its mask while rendering, so reading it earlier gives a stale shape.
    m_effectsUpdatePending = true;
    update();
}

void DockWindow::updateEffects()
{
    if (!isVisible()) {
        return;
    }

    QRegion region;
    for (const auto &item : std::as_const(m_blurItems)) {
        if (!item || !item->isVisible() || item->opacity() <= 0.0 || item->width() <= 0 || item->height() <= 0) {
            continue;
        }
        QRegion itemMask;
        const QVariant imagePath = item->property("imagePath");
        if (imagePath.isValid() && !imagePath.toString().isEmpty()) {
            // Like Plasma's PanelView: compute the shape from our own FrameSvg
            // resized to the item's exact size. FrameSvgItem's mask() lags behind resizes.
            const QString prefix = item->property("prefix").toString();
            const QString key = imagePath.toString() + u'|' + prefix;
            KSvg::FrameSvg *svg = m_frameSvgs.value(key);
            if (!svg) {
                svg = new KSvg::FrameSvg(this);
                svg->setImagePath(imagePath.toString());
                svg->setElementPrefix(prefix);
                m_frameSvgs.insert(key, svg);
            }
            svg->resizeFrame(item->size());
            itemMask = svg->mask();
        }
        if (itemMask.isEmpty()) {
            itemMask = QRegion(QRect(0, 0, qRound(item->width()), qRound(item->height())));
        }
        region += itemMask.translated(item->mapToScene(QPointF(0, 0)).toPoint());
    }

    if (region.isEmpty()) {
        // A null region would mean "whole window": disable instead.
        KWindowEffects::enableBlurBehind(this, false);
        KWindowEffects::enableBackgroundContrast(this, false);
        return;
    }

    KWindowEffects::enableBlurBehind(this, m_theme->blurBehindEnabled(), region);
    KWindowEffects::enableBackgroundContrast(this,
                                             m_theme->backgroundContrastEnabled(),
                                             m_theme->backgroundContrast(),
                                             m_theme->backgroundIntensity(),
                                             m_theme->backgroundSaturation(),
                                             region);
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
