// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami

// The window preview card in its place on the dock. In a file of its own, loaded by
// the dock when the pointer first rests on an app with windows (Dock.qml).
WindowPreview {
    id: card

    required property var dock     // the Dock window
    required property var control  // its PreviewController

    appItem: control.current
    candidate: control.target
    vertical: dock.vertical
    maximumWidth: dock.width - Kirigami.Units.largeSpacing * 2
    maximumHeight: dock.height - Kirigami.Units.largeSpacing * 2
    // Centred on the icon's resting position, so it doesn't move with the
    // zoom, and kept on the screen.
    function placeAlong(length, room) {
        if (!shownItem) {
            return 0;
        }
        const centre = dock.contentStart + dock.restCentre(shownItem.index);
        return Math.round(Math.max(Kirigami.Units.largeSpacing,
                                   Math.min(room - length - Kirigami.Units.largeSpacing, centre - length / 2)));
    }
    x: !dock.vertical ? placeAlong(width, dock.width)
       : dock.onRight ? Math.round(dock.zoomedEnd - Kirigami.Units.smallSpacing - width)
                      : Math.round(dock.zoomedEnd + Kirigami.Units.smallSpacing)
    y: dock.vertical ? placeAlong(height, dock.height)
                     : Math.round(dock.zoomedEnd - Kirigami.Units.smallSpacing - height)
    onWindowActivated: control.dismiss()
}
