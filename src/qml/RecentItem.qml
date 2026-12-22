// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// An app that was open and is not pinned: its icon, with no dot; a click opens it.
Item {
    id: recent

    required property int index
    required property var model

    required property var dock

    property real slotX: 0
    property real slotWidth: dock.slotSize
    property real zoom: 1

    readonly property string url: model.url
    readonly property string title: model.name
    readonly property alias pressed: mouseArea.pressed
    property bool replaced: false // the app's own row shows it now
    property bool placed: false
    property bool tookOver: false

    // 0 -> 1 when the icon first appears, as a task's does.
    property real appear: dock.animationsEnabled ? 0 : 1
    NumberAnimation {
        id: grow
        target: recent
        property: "appear"
        to: 1
        duration: Kirigami.Units.longDuration
        easing.type: Easing.OutCubic
    }
    function takeOver() {
        tookOver = true;
        grow.stop();
        appear = 1;
    }

    // Bounces from the click until the app's row takes over.
    property bool launching: false
    property real bounce: 0
    SequentialAnimation {
        running: recent.launching && recent.dock.animationsEnabled && DockSettings.bounceOnLaunch
        loops: Animation.Infinite
        alwaysRunToEnd: true
        NumberAnimation {
            target: recent; property: "bounce"; to: 1
            duration: Kirigami.Units.longDuration * 1.4; easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: recent; property: "bounce"; to: 0
            duration: Kirigami.Units.longDuration * 1.4; easing.type: Easing.InQuad
        }
    }
    Timer {
        // Give up bouncing if the app never shows a window.
        running: recent.launching
        interval: 10000
        onTriggered: recent.launching = false
    }

    function open() {
        dock.closeLauncher();
        launching = true;
        AppLauncher.launch(model.storageId);
    }

    x: slotX
    Behavior on x {
        enabled: recent.dock.animateLayout && recent.placed && recent.appear >= 1
        NumberAnimation {
            duration: Kirigami.Units.longDuration
            easing.type: Easing.OutCubic
        }
    }
    width: slotWidth
    y: dock.baselineY - dock.iconSize * zoom
    height: dock.height - y
    visible: !replaced

    Kirigami.Icon {
        readonly property int renderSize: dock.hiResIcons ? Math.ceil(dock.iconSize * dock.maxZoom) : dock.iconSize

        width: renderSize
        height: renderSize
        anchors.horizontalCenter: parent.horizontalCenter
        y: dock.iconSize * recent.zoom - renderSize

        source: DockApp.icon(recent.model.icon)
        animated: false
        roundToIconSize: false
        smooth: true
        transformOrigin: Item.Bottom
        scale: dock.iconSize * recent.zoom * recent.appear / renderSize
        transform: Translate {
            y: -recent.bounce * dock.bounceHeight - dock.impactLift(recent.slotX + recent.slotWidth / 2)
        }
        opacity: mouseArea.pressed ? 0.7 : 1
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                DockMenus.showRecentMenu(recent.url, recent.model.storageId, recent);
            } else {
                recent.open();
            }
        }
    }

    Component.onCompleted: {
        if (appear < 1) {
            grow.start();
        }
        Qt.callLater(() => placed = true);
    }
}
