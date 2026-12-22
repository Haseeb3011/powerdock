// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// The Trash at the end of the dock: click to open, drop files to delete them.
DockTile {
    id: trashItem

    readonly property string title: Trash.empty ? i18nc("@info:tooltip", "Trash")
                                                : i18nc("@info:tooltip", "Trash (contains items)")
    readonly property alias pressed: mouseArea.pressed

    Kirigami.Icon {
        id: icon
        readonly property int renderSize: dock.hiResIcons ? dock.zoomedIconSize : dock.iconSize

        width: renderSize
        height: renderSize
        x: trashItem.iconX(renderSize)
        y: trashItem.iconY(renderSize)

        source: Trash.empty ? "user-trash" : "user-trash-full"
        roundToIconSize: false
        smooth: true
        transformOrigin: trashItem.iconOrigin
        scale: trashItem.side / renderSize
        transform: Translate {
            readonly property real lift: dock.impactClock < 0 ? 0 : dock.impactLift(trashItem.slotStart + trashItem.slotLength / 2)
            x: trashItem.awayX(lift)
            y: trashItem.awayY(lift)
        }
        opacity: mouseArea.pressed ? 0.7 : 1
    }

    IconAhead {
        like: icon
        size: dock.zoomedIconSize
        idle: !dock.hiResIcons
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
