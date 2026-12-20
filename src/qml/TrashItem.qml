// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// The Trash at the end of the dock: click to open, drop files to delete them.
Item {
    id: trashItem

    required property var dock

    property real slotX: 0
    property real slotWidth: dock.slotSize
    property real zoom: 1

    readonly property string title: Trash.empty ? i18nc("@info:tooltip", "Trash")
                                                : i18nc("@info:tooltip", "Trash (contains items)")
    readonly property alias pressed: mouseArea.pressed

    x: slotX
    width: slotWidth
    y: dock.baselineY - dock.iconSize * zoom
    height: dock.height - y

    Behavior on x {
        enabled: trashItem.dock.animateLayout
        NumberAnimation {
            duration: Kirigami.Units.longDuration
            easing.type: Easing.OutCubic
        }
    }

    Kirigami.Icon {
        id: icon
        readonly property int renderSize: dock.hiResIcons ? Math.ceil(dock.iconSize * dock.maxZoom) : dock.iconSize

        width: renderSize
        height: renderSize
        anchors.horizontalCenter: parent.horizontalCenter
        y: dock.iconSize * trashItem.zoom - renderSize

        source: Trash.empty ? "user-trash" : "user-trash-full"
        roundToIconSize: false
        smooth: true
        transformOrigin: Item.Bottom
        scale: dock.iconSize * trashItem.zoom / renderSize
        transform: Translate {
            y: -dock.impactLift(trashItem.slotX + trashItem.slotWidth / 2)
        }
        opacity: mouseArea.pressed ? 0.7 : 1
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                DockMenus.showTrashMenu(trashItem);
            } else {
                trashItem.dock.closeLauncher();
                Trash.open();
            }
        }
    }
}
