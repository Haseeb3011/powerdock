// SPDX-License-Identifier: GPL-2.0-or-later

#include "shellwindow.h"

#include <QGuiApplication>
#include <QMetaMethod>
#include <QMouseEvent>
#include <QOpenGLContext>
#include <QOpenGLFunctions>
#include <QPointingDevice>
#include <QQuickGraphicsConfiguration>
#include <QRegion>
#include <QRunnable>
#include <QScreen>
#include <QThread>
#include <QTransform>

#include <KWindowEffects>
#include <LayerShellQt/Window>
#include <Plasma/Theme>

#include "frameshape.h"

ShellWindow::ShellWindow(QWindow *parent, bool layerShell)
    : QQuickWindow(parent)
    , m_theme(std::make_unique<Plasma::Theme>())
{
    setColor(Qt::transparent);
    setFlag(Qt::FramelessWindowHint);

    // Every window would get a depth and a stencil buffer as large as itself. Qt Quick
    // draws flat, back to front, without the first, and clips straight rectangles, the only
    // ones here, without the second. (Set here and not with Qt's environment variables:
    // apps started from the dock would inherit those.)
    QQuickGraphicsConfiguration graphics = graphicsConfiguration();
    graphics.setDepthBufferFor2D(false);
    setGraphicsConfiguration(graphics);
    QSurfaceFormat buffers = format();
    buffers.setDepthBufferSize(0);
    buffers.setStencilBufferSize(0);
    setFormat(buffers);

    // Must be configured before the platform window is created (i.e. before show()).
    if (layerShell) {
        m_layerWindow = LayerShellQt::Window::get(this);
#ifdef HAVE_LAYERSHELL_WANTS_ACTIVE_SCREEN
        m_layerWindow->setWantsToBeOnActiveScreen(false); // older LayerShellQt's default
#endif
    }

    m_moveTimer.setSingleShot(true);
    m_moveTimer.setTimerType(Qt::PreciseTimer);
    connect(&m_moveTimer, &QTimer::timeout, this, &ShellWindow::passHeldMove);

    connect(this, &QWindow::screenChanged, this, &ShellWindow::screenNameChanged);
    connect(m_theme.get(), &Plasma::Theme::themeChanged, this, [this] {
        m_sendAgain = true; // the same shape may be blurred differently now
        scheduleEffectsUpdate();
    });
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

bool ShellWindow::event(QEvent *event)
{
    switch (event->type()) {
    case QEvent::MouseMove:
        if (holdMove(static_cast<QMouseEvent *>(event))) {
            return true;
        }
        break;
    case QEvent::UpdateRequest:
        // A frame is about to be made: with the pointer where it is by now.
        passHeldMove();
        m_sinceFrame.start();
        break;
    default:
        // Nothing overtakes a move: a click lands where the pointer is.
        if (m_heldMove && (event->isInputEvent() || event->type() == QEvent::Enter || event->type() == QEvent::Leave
                           || event->type() == QEvent::DragEnter || event->type() == QEvent::Hide || event->type() == QEvent::Close
                           || event->type() == QEvent::FocusOut)) {
            passHeldMove();
        }
        break;
    }
    return QQuickWindow::event(event);
}

qint64 ShellWindow::frameTime() const
{
    const qreal rate = screen() ? screen()->refreshRate() : 60;
    return qRound64(1e9 / qBound(30.0, rate, 1000.0));
}

// Keeps a move that follows another within the same frame. True if it was kept.
bool ShellWindow::holdMove(QMouseEvent *move)
{
    const qint64 frame = frameTime();
    if (!m_heldMove && (!m_sinceMove.isValid() || m_sinceMove.nsecsElapsed() >= frame)) {
        m_sinceMove.start();
        return false;
    }
    m_heldMove.reset(move->clone());
    m_heldDevice = move->pointingDevice();
    if (!m_moveTimer.isActive()) {
        // While frames are being made, the next one passes it on. If none comes (the
        // pointer changed nothing so far), it must not wait for one.
        const bool drawing = m_sinceFrame.isValid() && m_sinceFrame.nsecsElapsed() < 2 * frame;
        m_moveTimer.start(qMax(1, qRound((drawing ? 1.5 : 0.5) * frame / 1e6)));
    }
    return true;
}

void ShellWindow::passHeldMove()
{
    if (!m_heldMove) {
        return;
    }
    m_moveTimer.stop();
    const std::unique_ptr<QMouseEvent> move = std::move(m_heldMove);
    m_sinceMove.start();
    if (m_heldDevice) { // still plugged in
        QQuickWindow::event(move.get());
    }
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

// Mesa keeps freed buffers for reuse and looks for old ones only when another is freed. A
// dock at rest draws nothing, so the tens of megabytes of a launcher that is gone would
// stay until somebody points at the dock. A texture is made and freed to have it look, for
// a few frames in a row: what one frame frees is in use until some frames later.
void ShellWindow::drainGraphicsCache(int frames)
{
    if (!isExposed() || frames <= 0) {
        return;
    }
    scheduleRenderJob(QRunnable::create([this] {
                          QOpenGLContext *context = QOpenGLContext::currentContext();
                          if (!context) {
                              return; // not drawn with OpenGL
                          }
                          beginExternalCommands();
                          QOpenGLFunctions *gl = context->functions();
                          GLuint texture = 0;
                          gl->glGenTextures(1, &texture);
                          gl->glBindTexture(GL_TEXTURE_2D, texture);
                          // Large enough to be a buffer of its own.
                          gl->glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, 512, 512, 0, GL_RGBA, GL_UNSIGNED_BYTE, nullptr);
                          gl->glBindTexture(GL_TEXTURE_2D, 0);
                          gl->glDeleteTextures(1, &texture);
                          endExternalCommands();
                      }),
                      QQuickWindow::AfterRenderingStage);
    connect(
        this, &QQuickWindow::frameSwapped, this,
        [this, frames] {
            drainGraphicsCache(frames - 1);
        },
        static_cast<Qt::ConnectionType>(Qt::QueuedConnection | Qt::SingleShotConnection));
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
        const QString imagePath = item->property("imagePath").toString();
        if (!imagePath.isEmpty()) {
            const QString prefix = item->property("prefix").toString();
            FrameShape *&shape = m_shapes[imagePath + u'|' + prefix];
            if (!shape) {
                shape = new FrameShape(imagePath, prefix, this);
            }
            itemMask = shape->at(size);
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
    if (region == m_sentRegion && !m_sendAgain) {
        return; // asking again would have the compositor do its work again
    }
    m_sendAgain = false;
    m_sentRegion = region;
    // Should this frame have been handed over first, the next one carries it.
    update();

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
