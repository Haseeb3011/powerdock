// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import io.github.haseeb3011.powerdock

// An icon with its name under it: an app, a file or a folder of favorites.
Item {
    id: tile

    property var icon: ""
    // The icons inside, if this is a folder.
    property var folderIcons: null
    property alias text: label.text
    property alias labelFont: label.font
    property int iconSize: Kirigami.Units.iconSizes.large
    property bool highlighted: false
    // Something dragged would go into this tile.
    property bool marked: false

    ItemFrame {
        anchors.fill: parent
        prefix: tile.marked ? "selected+hover" : "hover"
        shown: tile.highlighted || tile.marked
    }

    Item {
        id: iconArea
        width: tile.iconSize
        height: tile.iconSize
        anchors.horizontalCenter: parent.horizontalCenter
        y: Kirigami.Units.largeSpacing

        Kirigami.Icon {
            anchors.fill: parent
            source: tile.icon
            visible: !tile.folderIcons
        }

        Loader {
            anchors.fill: parent
            active: !!tile.folderIcons
            sourceComponent: KSvg.FrameSvgItem {
                imagePath: "widgets/button"
                prefix: "normal"

                Grid {
                    id: minis
                    readonly property int miniSize: Math.floor((tile.iconSize - 10) / 2)
                    anchors.centerIn: parent
                    columns: 2
                    spacing: 2

                    Repeater {
                        model: tile.folderIcons ? tile.folderIcons.slice(0, 4) : []
                        delegate: Kirigami.Icon {
                            required property var modelData
                            width: minis.miniSize
                            height: width
                            source: modelData
                            roundToIconSize: false
                        }
                    }
                }
            }
        }
    }

    LauncherLabel {
        id: label
        anchors {
            top: iconArea.bottom
            left: parent.left
            right: parent.right
            margins: Kirigami.Units.smallSpacing
        }
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        maximumLineCount: 2
        font: Kirigami.Theme.smallFont
    }
}
