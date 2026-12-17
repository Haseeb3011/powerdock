// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// The app launcher's button at the start of the dock.
Item {
    id: button

    required property var dock

    property real slotX: 0
    property real slotWidth: dock.slotSize
    property real zoom: 1

    readonly property string title: i18nc("@info:tooltip", "Applications")
    readonly property alias pressed: mouseArea.pressed

    x: slotX
    width: slotWidth
    y: dock.baselineY - dock.iconSize * zoom
    height: dock.height - y

    Behavior on x {
        enabled: button.dock.animateLayout
        NumberAnimation {
            duration: Kirigami.Units.longDuration
            easing.type: Easing.OutCubic
        }
    }

    Kirigami.Icon {
        readonly property int renderSize: dock.hiResIcons ? Math.ceil(dock.iconSize * dock.maxZoom) : dock.iconSize

        width: renderSize
        height: renderSize
        anchors.horizontalCenter: parent.horizontalCenter
        y: dock.iconSize * button.zoom - renderSize

        // A plain app grid, not a distribution or vendor logo (icon themes turn
        // "start-here" into one). Tinted like the Plasma Style's text.
        source: "view-app-grid-symbolic"
        fallback: "view-grid"
        isMask: true
        color: DockTheme.textColor
        roundToIconSize: false
        smooth: true
        transformOrigin: Item.Bottom
        scale: dock.iconSize * button.zoom / renderSize
        opacity: mouseArea.pressed ? 0.7 : 1
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                DockMenus.showDockMenu(button);
            } else {
                button.dock.toggleLauncher();
            }
        }
    }
}
