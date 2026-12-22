// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import io.github.haseeb3011.powerdock

// The preview card's seek row: how far the track is, its length, and Plasma's slider
// to jump within it.
Item {
    id: bar

    required property MediaPlayer player
    readonly property alias pressed: slider.pressed

    // Not bindings: the slider is left alone while it is held.
    function sync() {
        if (!slider.pressed) {
            slider.to = Math.max(1, player.length);
            slider.value = player.position;
        }
    }

    Component.onCompleted: {
        sync();
        player.updatePosition();
    }

    Connections {
        target: bar.player
        function onPositionChanged() { bar.sync(); }
        function onStateChanged() { bar.sync(); }
    }

    // Players don't announce their position, so it is asked for, only while this is up.
    Timer {
        interval: 500
        repeat: true
        running: bar.visible && bar.player.playing
        onTriggered: bar.player.updatePosition()
    }

    component Time: Text {
        anchors.verticalCenter: parent.verticalCenter
        color: DockTheme.tooltipTextColor
        font: Kirigami.Theme.smallFont
        opacity: 0.8
        renderType: Text.NativeRendering
    }

    Time {
        id: elapsed
        // As wide as the length, so the bar doesn't move as the digits change.
        width: total.implicitWidth
        horizontalAlignment: Text.AlignRight
        text: bar.player.timeText(slider.value)
    }

    PlasmaComponents.Slider {
        id: slider
        anchors.left: elapsed.right
        anchors.right: total.left
        anchors.leftMargin: Kirigami.Units.smallSpacing
        anchors.rightMargin: Kirigami.Units.smallSpacing
        anchors.verticalCenter: parent.verticalCenter
        from: 0
        // Scrolling over the card must not jump in the track.
        wheelEnabled: false
        focusPolicy: Qt.NoFocus
        onPressedChanged: {
            if (!pressed) {
                bar.player.seek(value);
            }
        }
    }

    Time {
        id: total
        anchors.right: parent.right
        text: bar.player.timeText(bar.player.length)
    }
}
