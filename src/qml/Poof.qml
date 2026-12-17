// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// A small puff of smoke where an app was dragged off the dock.
// Create it with a centre point and an icon; it destroys itself when done.
Item {
    id: poof

    property var iconSource
    property real size: 48

    width: size
    height: size

    readonly property int duration: Math.max(Kirigami.Units.longDuration * 2, 1)

    // The icon shrinks into the cloud.
    Kirigami.Icon {
        id: ghost
        anchors.centerIn: parent
        width: poof.size
        height: poof.size
        source: poof.iconSource
        roundToIconSize: false
    }

    Repeater {
        id: puffs
        model: 7

        delegate: Rectangle {
            required property int index

            readonly property real angle: index / 7 * Math.PI * 2 + 0.3
            readonly property real baseSize: poof.size * (0.28 + 0.1 * (index % 3))
            property real t: 0

            width: baseSize * (0.6 + t * 0.8)
            height: width
            radius: width / 2
            x: poof.width / 2 - width / 2 + Math.cos(angle) * poof.size * 0.55 * t
            y: poof.height / 2 - height / 2 + Math.sin(angle) * poof.size * 0.45 * t - poof.size * 0.15 * t
            color: DockTheme.textColor
            opacity: 0.55 * (1 - t)

            NumberAnimation on t {
                from: 0
                to: 1
                duration: poof.duration
                easing.type: Easing.OutCubic
            }
        }
    }

    ParallelAnimation {
        running: true
        NumberAnimation {
            target: ghost
            property: "scale"
            to: 0.1
            duration: poof.duration * 0.6
            easing.type: Easing.InCubic
        }
        NumberAnimation {
            target: ghost
            property: "opacity"
            to: 0
            duration: poof.duration * 0.6
        }
        onFinished: destroyTimer.start()
    }

    Timer {
        id: destroyTimer
        interval: poof.duration * 0.5
        onTriggered: poof.destroy()
    }
}
