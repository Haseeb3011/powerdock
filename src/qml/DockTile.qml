// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami

// The place of one icon in the dock, on whichever edge the dock is. It reaches
// from the screen edge to the far side of its (zoomed) icon.
Item {
    id: tile

    required property var dock // the Dock window

    // Along the dock: where the slot starts and how long it is.
    property real slotStart: 0
    property real slotLength: dock.slotSize
    property real zoom: 1
    // Whether a change of place is shown as a slide.
    property bool slides: true

    // The zoomed icon's side.
    readonly property real side: dock.iconSize * zoom

    x: !dock.vertical ? slotStart : dock.onRight ? dock.baseline - side : 0
    y: dock.vertical ? slotStart : dock.baseline - side
    width: !dock.vertical ? slotLength : dock.onRight ? dock.width - x : dock.baseline + side
    height: dock.vertical ? slotLength : dock.height - y

    // An icon is drawn `size` wide and scaled about its side nearest the screen
    // edge (iconOrigin). These place it so that that side is where the slot's is;
    // `beyond` takes it that much further towards the edge.
    readonly property int iconOrigin: !dock.vertical ? Item.Bottom : dock.onRight ? Item.Right : Item.Left
    function iconX(size, beyond = 0) {
        if (!dock.vertical) {
            return Math.round((width - size) / 2);
        }
        return dock.onRight ? side + beyond - size : width - side - beyond;
    }
    function iconY(size, beyond = 0) {
        return dock.vertical ? Math.round((height - size) / 2) : side + beyond - size;
    }

    // A move away from the screen edge (a bounce, the ripple).
    function awayX(distance) {
        return !dock.vertical ? 0 : dock.onRight ? -distance : distance;
    }
    function awayY(distance) {
        return dock.vertical ? 0 : -distance;
    }

    // Slide when icons are added, removed or reordered (not while zooming).
    Behavior on x {
        enabled: !tile.dock.vertical && tile.dock.animateLayout && tile.slides
        NumberAnimation {
            duration: Kirigami.Units.longDuration
            easing.type: Easing.OutCubic
        }
    }
    Behavior on y {
        enabled: tile.dock.vertical && tile.dock.animateLayout && tile.slides
        NumberAnimation {
            duration: Kirigami.Units.longDuration
            easing.type: Easing.OutCubic
        }
    }
}
