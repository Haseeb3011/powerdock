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
        // Icon themes draw symbolic icons with a wide empty margin (the grid fills 60 to
        // 80% of its square): drawn larger, it looks the apps' size. Not their full 90%: a
        // square out to its corners looks bigger than a circle or shield as wide.
        readonly property real enlarge: {
            DockApp.iconThemeRevision;
            return Math.max(1, Math.min(1.8, 0.78 / DockApp.iconFill(source, fallback)));
        }
        // As even or odd as the icon size, so that it is centred on whole pixels.
        readonly property int restSize: dock.iconSize + 2 * Math.round(dock.iconSize * (enlarge - 1) / 2)
        readonly property int renderSize: dock.hiResIcons ? Math.ceil(restSize * dock.maxZoom) : restSize

        width: renderSize
        height: renderSize
        anchors.horizontalCenter: parent.horizontalCenter
        // Its middle where an app icon's is.
        y: (dock.iconSize + restSize) / 2 * button.zoom - renderSize

        // The user's choice, or a plain app grid: not a distribution or vendor
        // logo (icon themes turn "start-here" into one).
        readonly property string chosen: DockSettings.launcherIcon
        source: chosen || "view-app-grid-symbolic"
        fallback: "view-grid"
        // Symbolic icons are tinted like the Plasma Style's text; others keep their colours.
        isMask: !chosen || chosen.endsWith("-symbolic")
        color: isMask ? DockTheme.textColor : "transparent"
        roundToIconSize: false
        smooth: true
        transformOrigin: Item.Bottom
        scale: restSize * button.zoom / renderSize
        transform: Translate {
            y: -dock.rippleLift(button.slotX + button.slotWidth / 2)
        }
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
                button.dock.app.toggleLauncher(button.dock);
            }
        }
    }
}
