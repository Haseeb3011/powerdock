// SPDX-License-Identifier: GPL-2.0-or-later

#include "panelspace.h"

#include "dockwindow.h"

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDBusServiceWatcher>
#include <QPainter>
#include <QRasterWindow>
#include <QScreen>
#include <QStandardPaths>

#include <KDirWatch>
#include <KWindowEffects>
#include <LayerShellQt/Window>

#include <functional>

using namespace Qt::StringLiterals;

namespace
{
const QString plasmaService = u"org.kde.plasmashell"_s;
}

/*
 * An invisible layer-shell surface, one pixel thick. It takes no input, and its
 * scope is its own, so that KWin doesn't count it as a panel.
 */
class SpaceStrip : public QRasterWindow
{
public:
    SpaceStrip(QScreen *screen, LayerShellQt::Window::Anchors anchors)
    {
        QSurfaceFormat alpha = format();
        alpha.setAlphaBufferSize(8);
        setFormat(alpha);
        setFlags(Qt::FramelessWindowHint | Qt::WindowTransparentForInput | Qt::WindowDoesNotAcceptFocus);

        m_layer = LayerShellQt::Window::get(this);
        m_layer->setScope(u"powerdock-space"_s);
        // KWin places the Top layer's reservations, Plasma's panels among them, first.
        m_layer->setLayer(LayerShellQt::Window::LayerBottom);
        m_layer->setKeyboardInteractivity(LayerShellQt::Window::KeyboardInteractivityNone);
        m_layer->setAnchors(anchors);
#ifdef HAVE_LAYERSHELL_WANTS_ACTIVE_SCREEN
        m_layer->setWantsToBeOnActiveScreen(false);
#endif
        setScreen(screen);
        // Its screen is picked from the middle of its rectangle (BUG-066).
        setGeometry(QRect(screen->geometry().center(), QSize(1, 1)));
        // For effects that blur windows which didn't ask.
        KWindowEffects::enableBlurBehind(this, true, QRegion(-2, -2, 1, 1));
    }

    LayerShellQt::Window *layer() const
    {
        return m_layer;
    }

    std::function<void()> resized;

protected:
    void paintEvent(QPaintEvent *) override
    {
        QPainter painter(this);
        painter.setCompositionMode(QPainter::CompositionMode_Source);
        painter.fillRect(QRect(QPoint(), size()), Qt::transparent);
    }

    void resizeEvent(QResizeEvent *) override
    {
        if (resized) {
            resized();
        }
    }

private:
    LayerShellQt::Window *m_layer;
};

PanelSpace::PanelSpace(DockWindow *dock)
    : m_dock(dock)
    , m_plasma(new QDBusServiceWatcher(plasmaService, QDBusConnection::sessionBus(), QDBusServiceWatcher::WatchForRegistration, this))
{
    // Panels and the dock's own zones arrive in several steps.
    m_settle.setSingleShot(true);
    m_settle.setInterval(100);
    connect(&m_settle, &QTimer::timeout, this, &PanelSpace::query);
    const auto again = [this] {
        m_settle.start();
    };
    connect(m_plasma, &QDBusServiceWatcher::serviceRegistered, this, again);
    // A panel can change its length or alignment and reserve just as much. Plasma
    // saves that a few seconds later.
    auto *saved = new KDirWatch(this);
    const QString config = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    saved->addFile(config + u"/plasmashellrc"_s);
    saved->addFile(config + u"/plasma-org.kde.plasma.desktop-appletsrc"_s);
    connect(saved, &KDirWatch::dirty, this, again);
    connect(saved, &KDirWatch::created, this, again);
}

PanelSpace::~PanelSpace() = default;

void PanelSpace::start()
{
    m_started = true;
    watchSpace();
    apply();
}

void PanelSpace::reset()
{
    m_gauge.reset();
    m_strut.reset();
    m_strutZone = 0;
    m_panel = 0;
    ++m_query;
    if (m_started) {
        watchSpace();
        apply();
    }
}

void PanelSpace::setWanted(int wanted)
{
    m_wanted = wanted;
    if (m_started) {
        apply();
    }
}

void PanelSpace::setShortest(int length)
{
    m_shortest = length;
    if (m_started) {
        apply();
        // The dock is about to need more room, or less: see that what it knows
        // of the panels still holds.
        m_settle.start();
    }
}

void PanelSpace::watchSpace()
{
    QScreen *screen = m_dock->screen();
    if (m_gauge || !screen) {
        return;
    }
    using Layer = LayerShellQt::Window;
    // Stretched from one end to the other along the direction the dock takes room from.
    Layer::Anchors anchors(Layer::AnchorTop);
    anchors.setFlag(Layer::AnchorLeft);
    anchors.setFlag(m_dock->edge() == DockWindow::BottomEdge ? Layer::AnchorBottom : Layer::AnchorRight);
    m_gauge = std::make_unique<SpaceStrip>(screen, anchors);
    m_gauge->resized = [this] {
        m_settle.start();
    };
    m_gauge->show();
}

void PanelSpace::apply()
{
    const bool inside = m_panel > 0 && m_room < m_shortest;
    const bool beside = m_panel > 0 && !inside;
    // No panel: the dock reserves as it always has.
    const int surface = m_panel > 0 ? -1 : m_wanted;
    int extra = 0;
    if (m_wanted > 0 && m_panel > 0) {
        extra = inside ? m_wanted : qMax(0, m_wanted - m_panel);
    }

    m_surfaceZone = surface;
    m_dock->place(surface, inside ? m_panel : 0, beside ? m_room : 0);

    if (extra == m_strutZone) {
        return;
    }
    // A new strip each time: one that windows cover gets no frames, so a change
    // to it would not be sent until it showed again (BUG-090).
    m_strut.reset();
    m_strutZone = 0;
    if (extra == 0 || !m_dock->screen()) {
        return;
    }
    using Layer = LayerShellQt::Window;
    const Layer::Anchor edge = m_dock->edge() == DockWindow::LeftEdge ? Layer::AnchorLeft
        : m_dock->edge() == DockWindow::RightEdge                     ? Layer::AnchorRight
                                                                      : Layer::AnchorBottom;
    Layer::Anchors anchors(edge);
    anchors.setFlag(edge == Layer::AnchorBottom ? Layer::AnchorLeft : Layer::AnchorTop);
    anchors.setFlag(edge == Layer::AnchorBottom ? Layer::AnchorRight : Layer::AnchorBottom);
    m_strut = std::make_unique<SpaceStrip>(m_dock->screen(), anchors);
    m_strut->layer()->setExclusiveEdge(edge);
    m_strut->layer()->setExclusiveZone(extra);
    m_strut->show();
    m_strutZone = extra;
}

void PanelSpace::query()
{
    QScreen *screen = m_dock->screen();
    if (!m_started || !screen) {
        return;
    }
    const bool bottom = m_dock->edge() == DockWindow::BottomEdge;
    const QString location = bottom ? u"bottom"_s : m_dock->edge() == DockWindow::LeftEdge ? u"left"_s : u"right"_s;
    const int length = bottom ? screen->geometry().width() : screen->geometry().height();
    // The always-visible panels on this screen's edge (the others reserve
    // nothing): the thickest of them, and the longest stretch centred on the
    // edge that none of them reaches into. A floating panel that fits its
    // contents is that much longer than Plasma says.
    const QString script = QStringLiteral(
                               "var most = 0, L = %4, room = L;"
                               "panels().forEach(function (p) {"
                               "  var g = screenGeometry(p.screen);"
                               "  if (p.location != '%1' || p.hiding != 'none' || g.x != %2 || g.y != %3) return;"
                               "  most = Math.max(most, p.height);"
                               "  var custom = p.lengthMode == 'custom';"
                               "  var size = p.lengthMode == 'fill' ? L"
                               "    : custom ? Math.min(Math.max(p.length, p.minimumLength), p.maximumLength)"
                               "    : p.length + (p.floating ? 16 : 0);"
                               "  var offset = custom ? p.offset : 0;"
                               "  var start = p.lengthMode == 'fill' ? 0 : p.alignment == 'left' ? offset"
                               "    : p.alignment == 'right' ? L - offset - size : (L - size) / 2 + offset;"
                               "  room = Math.min(room, 2 * Math.max(0, start - L / 2, L / 2 - start - size));"
                               "});"
                               "print(most + ' ' + Math.floor(room));")
                               .arg(location)
                               .arg(screen->geometry().x())
                               .arg(screen->geometry().y())
                               .arg(length);
    QDBusMessage call = QDBusMessage::createMethodCall(plasmaService, u"/PlasmaShell"_s, u"org.kde.PlasmaShell"_s, u"evaluateScript"_s);
    call.setArguments({script});
    call.setAutoStartService(false); // without Plasma there are no panels to ask about

    const int number = ++m_query;
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(call), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, number](QDBusPendingCallWatcher *finished) {
        finished->deleteLater();
        if (number != m_query) {
            return;
        }
        const QDBusPendingReply<QString> reply = *finished;
        // Refused (widgets locked by an administrator) or no Plasma: no panels.
        const QStringList answer = reply.isError() ? QStringList() : reply.value().trimmed().split(u' ');
        measure(answer.value(0).toInt(), answer.value(1).toInt());
    });
}

void PanelSpace::measure(int thickestPanel, int room)
{
    QScreen *screen = m_dock->screen();
    if (!m_gauge || !screen) {
        return;
    }
    const bool bottom = m_dock->edge() == DockWindow::BottomEdge;
    const int free = bottom ? m_gauge->height() : m_gauge->width();
    const int length = bottom ? screen->geometry().height() : screen->geometry().width();
    // What others reserve along this direction. A panel that windows go below
    // calls itself always visible, but holds nothing: it shows up here.
    const int others = length - free - qMax(0, m_surfaceZone) - m_strutZone;
    m_panel = qBound(0, others, thickestPanel);
    m_room = room;
    apply();
}
