// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QObject>
#include <QTimer>

#include <memory>

class DockWindow;
class QDBusServiceWatcher;
class SpaceStrip;

/*
 * Shares the dock's edge with Plasma's panels (ADR-091).
 *
 * As among panels, only the thickest reserves space on an edge, and the rest sit
 * at the screen edge beside it. So while the panels on the dock's edge leave its
 * middle free, the dock's own surface reserves nothing (-1), which also puts it at
 * the screen edge, and a dock thicker than the panel reserves the difference with
 * an invisible strip, which KWin places after the panels. It is then no longer
 * than the room between them.
 *
 * A panel in the middle (full width, or centred) would lie over the dock or under
 * it, so the dock stands just inside that one.
 *
 * With no panel reserving on the edge, the dock reserves for itself. Plasma is
 * asked about its panels only when something may have changed: the free length of
 * the screen (which a second invisible strip reports), Plasma's saved settings, or
 * the dock's own length.
 */
class PanelSpace : public QObject
{
    Q_OBJECT

public:
    explicit PanelSpace(DockWindow *dock);
    ~PanelSpace() override;

    /// Once the dock's screen and edge are settled.
    void start();
    /// The dock moved to another screen: the strips are made again.
    void reset();

    /// How much room the dock wants kept clear at its edge; 0 for none.
    void setWanted(int wanted);
    /// The dock's length with its icons as small as it lets them get.
    void setShortest(int length);

private:
    void apply();
    void watchSpace();
    void query();
    void measure(int thickestPanel, int room);

    DockWindow *m_dock;
    QDBusServiceWatcher *m_plasma;
    QTimer m_settle;
    // Its length is what reserving surfaces leave free.
    std::unique_ptr<SpaceStrip> m_gauge;
    // Reserves what the panels don't.
    std::unique_ptr<SpaceStrip> m_strut;
    int m_wanted = 0;
    int m_shortest = 0;
    int m_panel = 0; // what a Plasma panel holds on this edge
    int m_room = 0; // and the length those panels leave around the middle
    int m_surfaceZone = 0;
    int m_strutZone = 0;
    int m_query = 0; // only the latest answer counts
    bool m_started = false;
};
