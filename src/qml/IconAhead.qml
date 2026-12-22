// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami

// Draws an icon ahead of time at the size it has while the dock is zoomed, into the icon
// loader's cache. Drawn from its SVG as the pointer enters, a dozen icons take longer than
// a frame. Done with an unseen icon, there for one frame, so that it is found again: the
// cache knows icons by their size and the colours they were asked for in.
Loader {
    id: ahead

    required property var like      // the Kirigami.Icon that will be shown
    required property int size
    required property bool idle     // nothing moves just now

    property bool due: true
    readonly property var source: like.source
    onSourceChanged: again()
    onSizeChanged: again()
    onIdleChanged: if (idle && due) wait.restart()
    function again() {
        due = true;
        if (idle) {
            wait.restart();
        }
    }

    visible: false
    active: false
    sourceComponent: Kirigami.Icon {
        width: ahead.size
        height: ahead.size
        source: ahead.source
        fallback: ahead.like.fallback
        isMask: ahead.like.isMask
        color: ahead.like.color
        roundToIconSize: false
        animated: false
        onStatusChanged: if (status === Kirigami.Icon.Ready) Qt.callLater(() => ahead.active = false)
    }

    Timer {
        id: wait
        interval: 400
        running: true
        onTriggered: {
            if (ahead.idle && ahead.due && ahead.size > 0) {
                ahead.due = false;
                ahead.active = true;
            }
        }
    }
}
