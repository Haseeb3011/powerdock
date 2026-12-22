// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PlasmaComponents
import io.github.haseeb3011.powerdock

import "Categories.js" as Categories

// "All apps" as boxes, one per category, like Windows' start menu: three apps to start with one
// click, the most used first, and the others small, which opens the category.
Item {
    id: root

    property var apps: []
    property int columns: 4
    property real cardSize: 140
    property int iconSize: Kirigami.Units.iconSizes.large
    // Where the opened category may go: the launcher's panel.
    property Item overlay: root
    // The name of the opened category, or "".
    property string opened: ""
    property Item openedCard: null
    // The box chosen with the keyboard.
    property int currentIndex: -1
    property var used: []
    readonly property var groups: Categories.groups(apps, i18nc("@title apps of no other category", "Other"), used)
    readonly property bool popupVisible: popup.item?.popupVisible ?? false
    readonly property real barWidth: scrollBar.implicitWidth

    signal launched(string appId)
    signal menuRequested(string appId, Item item, point position)
    // Typed while the opened category had the keyboard.
    signal typed(string text)

    function reset() {
        close();
        currentIndex = -1;
        area.contentY = 0;
        used = AppLauncher.usedApps();
    }

    // At once.
    function close() {
        opened = "";
        popup.item?.snap();
    }

    // One step back; false when there is nothing to step out of.
    function back() {
        if (opened === "") {
            return false;
        }
        opened = "";
        return true;
    }

    function open(name, card) {
        openedCard = card;
        opened = name;
    }

    function navigate(dx, dy) {
        const last = groups.length - 1;
        currentIndex = currentIndex < 0 ? 0 : Math.max(0, Math.min(last, currentIndex + dx + dy * columns));
        const card = cards.itemAt(currentIndex);
        if (card) {
            area.contentY = Math.max(card.y + card.height - area.height, Math.min(area.contentY, card.y));
        }
    }

    function activate() {
        const card = cards.itemAt(currentIndex);
        if (card) {
            open(groups[currentIndex].name, card);
        }
    }

    Component.onCompleted: used = AppLauncher.usedApps()

    Flickable {
        id: area
        anchors.fill: parent
        clip: true
        contentHeight: boxes.implicitHeight
        boundsBehavior: Flickable.StopAtBounds
        QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {
            id: scrollBar
            leftInset: 0
            rightInset: 0
        }

        Grid {
            id: boxes
            // In the middle, unless that would take them under the scroll bar.
            x: Math.round(Math.min((area.width - width) / 2, area.width - root.barWidth - width))
            columns: root.columns
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: Kirigami.Units.largeSpacing

            Repeater {
                id: cards
                model: root.groups

                delegate: Column {
                    id: card
                    required property var modelData
                    required property int index

                    // Three apps and the rest small, or up to four as they are.
                    readonly property bool more: modelData.apps.length > 4

                    spacing: Kirigami.Units.smallSpacing

                    KSvg.FrameSvgItem {
                        width: root.cardSize
                        height: root.cardSize
                        imagePath: "widgets/button"
                        prefix: "normal"

                        ItemFrame {
                            anchors.fill: parent
                            shown: root.currentIndex === card.index
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.open(card.modelData.name, card)
                        }

                        Grid {
                            id: icons
                            // Kept together in the middle, however big the box is.
                            readonly property real cell: root.iconSize + Math.round((root.cardSize - root.iconSize * 2) / 3.5)
                            anchors.centerIn: parent
                            columns: 2

                            Repeater {
                                model: card.modelData.apps.slice(0, card.more ? 3 : 4)
                                delegate: Item {
                                    id: slot
                                    required property var modelData

                                    width: icons.cell
                                    height: width

                                    ItemFrame {
                                        anchors.centerIn: parent
                                        width: root.iconSize + Kirigami.Units.smallSpacing * 2
                                        height: width
                                        shown: slotArea.containsMouse
                                    }
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        width: root.iconSize
                                        height: width
                                        source: slot.modelData.icon
                                    }
                                    MouseArea {
                                        id: slotArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                                        onClicked: mouse => {
                                            if (mouse.button === Qt.RightButton) {
                                                root.menuRequested(slot.modelData.id, slotArea, Qt.point(mouse.x, mouse.y));
                                            } else {
                                                root.launched(slot.modelData.id);
                                            }
                                        }
                                    }
                                    // There is no name in the box: it is said on hovering.
                                    // (Made when the pointer first comes, and then kept.)
                                    Loader {
                                        property bool made: false
                                        readonly property bool wanted: slotArea.containsMouse
                                        onWantedChanged: if (wanted) made = true
                                        anchors.fill: parent
                                        active: made
                                        sourceComponent: PlasmaComponents.ToolTip {
                                            visible: slotArea.containsMouse
                                            text: slot.modelData.name
                                        }
                                    }
                                }
                            }

                            // The others, small: opens the category.
                            Item {
                                visible: card.more
                                width: icons.cell
                                height: width

                                ItemFrame {
                                    anchors.centerIn: parent
                                    width: root.iconSize + Kirigami.Units.smallSpacing * 2
                                    height: width
                                    shown: moreArea.containsMouse
                                }
                                Grid {
                                    anchors.centerIn: parent
                                    columns: 2
                                    spacing: 2

                                    Repeater {
                                        model: card.more ? card.modelData.apps.slice(3, 7) : []
                                        delegate: Kirigami.Icon {
                                            required property var modelData
                                            width: Math.floor((root.iconSize - 2) / 2)
                                            height: width
                                            source: modelData.icon
                                            roundToIconSize: false
                                        }
                                    }
                                }
                                MouseArea {
                                    id: moreArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: root.open(card.modelData.name, card)
                                }
                            }
                        }
                    }

                    LauncherLabel {
                        width: root.cardSize
                        horizontalAlignment: Text.AlignHCenter
                        text: card.modelData.name

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.open(card.modelData.name, card)
                        }
                    }
                }
            }
        }
    }

    // Made when a category is first opened.
    Loader {
        id: popup
        parent: root.overlay
        anchors.fill: parent
        active: false
        sourceComponent: CategoryPopup {
            owner: root
        }
    }
    onOpenedChanged: if (opened !== "") popup.active = true
}
