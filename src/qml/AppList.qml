// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
import io.github.haseeb3011.powerdock

// Every installed app under its first letter.
ListView {
    id: list

    signal launched(string appId)
    signal menuRequested(string appId, Item item, point position)

    readonly property var apps: AppLauncher.apps
    // Short of the scroll bar, so that headings and highlights do not cross it.
    readonly property real rowWidth: width - (scrollBar.visible ? scrollBar.width : 0)

    function letterOf(row) {
        const letter = (apps[row]?.name ?? "").charAt(0).toLocaleUpperCase();
        return letter.toLocaleLowerCase() !== letter ? letter : "#";
    }

    // Rows scrolling under a resting pointer must not take the selection.
    readonly property PointerWatch pointer: PointerWatch {}

    function step(rows) {
        currentIndex = Math.max(0, Math.min(count - 1, currentIndex + rows));
    }

    function activate() {
        if (apps[currentIndex]) {
            launched(apps[currentIndex].id);
        }
    }

    function reset() {
        currentIndex = -1;
        pointer.forget();
        positionViewAtBeginning();
    }

    clip: true
    boundsBehavior: Flickable.StopAtBounds
    QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {
        id: scrollBar
        leftInset: 0
        rightInset: 0
    }
    model: apps
    currentIndex: -1
    highlightMoveDuration: 0
    highlightFollowsCurrentItem: false

    delegate: Column {
        id: row
        required property var modelData
        required property int index

        readonly property string letter: list.letterOf(index)

        width: list.rowWidth

        PlasmaExtras.ListSectionHeader {
            visible: row.index === 0 || list.letterOf(row.index - 1) !== row.letter
            width: parent.width
            text: row.letter
            // The search field keeps the keyboard.
            focusPolicy: Qt.NoFocus
        }
        Item {
            width: parent.width
            height: Kirigami.Units.gridUnit * 2.1

            KSvg.FrameSvgItem {
                anchors.fill: parent
                imagePath: "widgets/viewitem"
                prefix: "hover"
                // One row only: the keyboard's while it has one (BUG-057).
                visible: list.currentIndex >= 0 ? list.currentIndex === row.index : area.containsMouse
            }
            Kirigami.Icon {
                id: appIcon
                x: Kirigami.Units.largeSpacing
                anchors.verticalCenter: parent.verticalCenter
                width: Kirigami.Units.iconSizes.medium
                height: width
                source: row.modelData.icon
            }
            LauncherLabel {
                anchors {
                    left: appIcon.right
                    right: parent.right
                    margins: Kirigami.Units.largeSpacing
                    verticalCenter: parent.verticalCenter
                }
                text: row.modelData.name
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onPositionChanged: mouse => {
                    if (list.pointer.moved(area, mouse.x, mouse.y)) {
                        list.currentIndex = -1;
                    }
                }
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        list.menuRequested(row.modelData.id, area, Qt.point(mouse.x, mouse.y));
                    } else {
                        list.launched(row.modelData.id);
                    }
                }
            }
        }
    }
}
