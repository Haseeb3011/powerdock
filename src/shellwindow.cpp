// SPDX-License-Identifier: GPL-2.0-or-later

#include "shellwindow.h"

#include <QGuiApplication>
#include <QMetaMethod>
#include <QRegion>
#include <QScreen>
#include <QThread>
#include <QTransform>

#include <KSvg/FrameSvg>
#include <KWindowEffects>
#include <LayerShellQt/Window>
#include <Plasma/Theme>

ShellWindow::ShellWindow(QWindow *parent, bool layerShell)
    : QQuickWindow(parent)
    , m_theme(std::make_unique<Plasma::Theme>())
{
    setColor(Qt::transparent);
    setFlag(Qt::FramelessWindowHint);

    // Must be configured before the platform window is created (i.e. before show()).
    if (layerShell) {
        m_layerWindow = LayerShellQt::Window::get(this);
#ifdef HAVE_LAYERSHELL_WANTS_ACTIVE_SCREEN
        m_layerWindow->setWantsToBeOnActiveScreen(false); // older LayerShellQt's default
#endif
    }

    connect(this, &QWindow::screenChanged, this, &ShellWindow::screenNameChanged);
    connect(m_theme.get(), &Plasma::Theme::themeChanged, this, &ShellWindow::scheduleEffectsUpdate);
    // The compositor applies a blur region with the next frame it is handed, so it
    // has to leave with the frame it was measured for (BUG-051, BUG-063). It is
    // measured when that frame's animations have run, and sent once the scene is
    // synchronised: by then the frame before it is certainly gone.
    connect(this, &QQuickWindow::afterAnimating, this, [this] {
        if (m_effectsUpdatePending) {
            m_effectsUpdatePending = false;
            m_region = blurRegion();
            m_regionReady = true;
        }
    });
    connect(
        this, &QQuickWindow::afterSynchronizing, this,
        [this] {
            if (QThread::currentThread() == thread()) {
                sendEffects(); // drawn on this thread: not yet handed over
            } else {
                QMetaObject::invokeMethod(this, &ShellWindow::sendEffects, Qt::QueuedConnection);
            }
        },
        Qt::DirectConnection);
    connect(this, &QWindow::widthChanged, this, &ShellWindow::scheduleEffectsUpdate);
    connect(this, &QWindow::heightChanged, this, &ShellWindow::scheduleEffectsUpdate);
    // Effects belong to the platform surface, which is recreated on every show.
    // KWindowSystem puts the last region it was given on the new surface as it
    // appears, a frame before one can be measured here. So it is given "nothing"
    // ahead of the first show and on every hide (BUG-077).
    blurNothing();
    m_visibleConnection = connect(this, &QWindow::visibleChanged, this, [this](bool visible) {
        if (!visible) {
            blurNothing();
            m_sentRegion = QRegion();
            m_regionReady = false;
        }
        scheduleEffectsUpdate();
    });
}

ShellWindow::~ShellWindow()
{
    // Deleting a window hides it, which signals after this class's members are
    // gone: the handler must not run then (BUG-079).
    disconnect(m_visibleConnection);
}

LayerShellQt::Window *ShellWindow::layerWindow() const
{
    return m_layerWindow;
}

QString ShellWindow::screenName() const
{
    return screen() ? screen()->name() : QString();
}

void ShellWindow::setScreenName(const QString &name)
{
#ifdef HAVE_LAYERSHELL_WANTS_ACTIVE_SCREEN
    m_layerWindow->setWantsToBeOnActiveScreen(name.isEmpty());
#else
    m_layerWindow->setScreenConfiguration(name.isEmpty() ? LayerShellQt::Window::ScreenFromCompositor
                                                         : LayerShellQt::Window::ScreenFromQWindow);
#endif
    const auto screens = QGuiApplication::screens();
    for (QScreen *s : screens) {
        if (s->name() == name) {
            setScreen(s);
            // Creating the window, Qt picks its screen from the middle of its
            // rectangle. A new window is empty, and at a screen's corner its
            // middle falls on the screen before it (BUG-066).
            setPosition(s->geometry().center());
            break;
        }
    }
    Q_EMIT screenNameChanged();
}

QList<QQuickItem *> ShellWindow::blurItems() const
{
    QList<QQuickItem *> items;
    for (const auto &item : m_blurItems) {
        if (item) {
            items.append(item);
        }
    }
    return items;
}

void ShellWindow::setBlurItems(const QList<QQuickItem *> &items)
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
        connect(item, &QQuickItem::xChanged, this, &ShellWindow::scheduleEffectsUpdate);
        connect(item, &QQuickItem::yChanged, this, &ShellWindow::scheduleEffectsUpdate);
        connect(item, &QQuickItem::widthChanged, this, &ShellWindow::scheduleEffectsUpdate);
        connect(item, &QQuickItem::heightChanged, this, &ShellWindow::scheduleEffectsUpdate);
        connect(item, &QQuickItem::visibleChanged, this, &ShellWindow::scheduleEffectsUpdate);
        connect(item, &QQuickItem::opacityChanged, this, &ShellWindow::scheduleEffectsUpdate);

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

void ShellWindow::classBegin()
{
}

void ShellWindow::componentComplete()
{
}

void ShellWindow::scheduleEffectsUpdate()
{
    // Coalesce the many geometry changes of one animation frame into one
    // protocol update, sent with the next frame.
    m_effectsUpdatePending = true;
    update();
}

QRegion ShellWindow::blurRegion()
{
    QRegion region;
    for (const auto &item : std::as_const(m_blurItems)) {
        // Blur cannot fade: on something nearly faded away it would be left as
        // an empty blurred box.
        if (!item || !item->isVisible() || item->opacity() < 0.25 || item->width() <= 0 || item->height() <= 0) {
            continue;
        }
        const QSizeF size(item->width(), item->height());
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
            svg->resizeFrame(size);
            itemMask = svg->mask();
        }
        if (itemMask.isEmpty()) {
            itemMask = QRegion(QRect(QPoint(0, 0), size.toSize()));
        }
        // Where the item is drawn, also while a transform scales it (the
        // launcher grows out of its button).
        const QRectF drawn = item->mapRectToScene(QRectF(QPointF(0, 0), size));
        QTransform place;
        place.translate(drawn.x(), drawn.y());
        place.scale(drawn.width() / size.width(), drawn.height() / size.height());
        region += place.map(itemMask);
    }
    return region;
}

// Not the same as asking for no blur: blur effects that also blur windows which
// didn't ask (Better Blur's "force blur") would then take the whole window, for
// the launcher the whole screen. A region just outside the window is an answer,
// and blurs nothing.
void ShellWindow::blurNothing()
{
    KWindowEffects::enableBlurBehind(this, true, QRegion(-2, -2, 1, 1));
    KWindowEffects::enableBackgroundContrast(this, false);
}

void ShellWindow::sendEffects()
{
    if (!m_regionReady) {
        return;
    }
    m_regionReady = false;
    if (!isVisible()) {
        return;
    }
    const QRegion region = m_region;
    // Should this frame have been handed over first, the next one carries it.
    if (region != m_sentRegion) {
        m_sentRegion = region;
        update();
    }

    if (region.isEmpty() || !m_theme->blurBehindEnabled()) {
        blurNothing();
    } else {
        KWindowEffects::enableBlurBehind(this, true, region);
    }
    if (region.isEmpty()) {
        return; // a null region would mean "whole window"
    }
    KWindowEffects::enableBackgroundContrast(this,
                                             m_theme->backgroundContrastEnabled(),
                                             m_theme->backgroundContrast(),
                                             m_theme->backgroundIntensity(),
                                             m_theme->backgroundSaturation(),
                                             region);
}
