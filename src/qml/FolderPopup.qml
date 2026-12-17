// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PlasmaComponents
import io.github.haseeb3011.powerdock

import "FavoriteLayout.js" as FavoriteLayout

// A folder of favorites, opened: a Plasma popup that grows out of its tile. It
// covers its parent, and a click beside it closes the folder.
Item {
    id: popup

    required property var owner // FavoritesGrid

    readonly property bool wanted: owner.openFolder >= 0 && !!owner.panel && !owner.drag?.left
    // How far it is open, 0 to 1.
    property real shown: 0
    // What it shows, kept while it shrinks away.
    property var folder: null
    property int folderIndex: -1
    // The tile chosen with the keyboard.
    property int currentIndex: -1

    readonly property int count: folder?.keys.length ?? 0
    // Up to 4 apps make a square; a bigger folder gets wider, then scrolls.
    readonly property int columns: count <= 4 ? 2 : count <= 9 ? 3 : 4
    readonly property int shownRows: Math.min(3, Math.ceil(count / columns))
    // Room beside the tiles for the scroll bar, when there is one.
    readonly property real barSpace: count > columns * 3 ? bar.width : 0
    // The middle of the folder's icon, where the popup grows from.
    property point anchorPoint

    anchors.fill: parent
    // Stays while something dragged out of it is still held.
    visible: shown > 0 || (owner.drag?.folder ?? -1) >= 0

    function take() {
        if (owner.panel) {
            folder = owner.panel;
            folderIndex = owner.openFolder;
        }
    }

    function place() {
        anchorPoint = mapFromItem(owner, (folderIndex % owner.columns + 0.5) * owner.cellWidth,
                                  Math.floor(folderIndex / owner.columns) * owner.cellHeight
                                  + Kirigami.Units.largeSpacing + Kirigami.Units.iconSizes.large / 2);
    }

    function snap() {
        animation.stop();
        shown = 0;
        currentIndex = -1;
    }

    function navigate(dx, dy) {
        if (currentIndex < 0) {
            currentIndex = 0;
        } else {
            currentIndex = Math.max(0, Math.min(count - 1, currentIndex + dx + dy * columns));
        }
        const top = Math.floor(currentIndex / columns) * owner.cellHeight;
        area.contentY = Math.max(top + owner.cellHeight - area.height, Math.min(area.contentY, top));
    }

    function activate() {
        if (folder && folder.keys[currentIndex] !== undefined) {
            owner.activated(folder.keys[currentIndex]);
        }
    }

    // Where in the folder something dragged to `point` (of `item`) would go, or
    // -1 if that is outside the popup.
    function dropIndexAt(item, point) {
        const onCard = card.mapFromItem(item, point.x, point.y);
        const slack = Kirigami.Units.gridUnit;
        if (onCard.x < -slack || onCard.y < -slack || onCard.x > card.width + slack || onCard.y > card.height + slack) {
            return -1;
        }
        const at = area.mapFromItem(item, point.x, point.y);
        const column = Math.max(0, Math.min(columns - 1, Math.floor(at.x / owner.cellWidth)));
        const row = Math.max(0, Math.floor((at.y + area.contentY) / owner.cellHeight));
        const after = at.x / owner.cellWidth - column >= 0.5 ? 1 : 0;
        return Math.min(count, row * columns + column + after);
    }

    onWantedChanged: {
        if (wanted) {
            take();
            if (shown === 0) {
                currentIndex = -1;
                area.contentY = 0;
            }
            place();
        } else if (nameField.activeFocus) {
            owner.nameFieldLeft();
        }
        animation.stop();
        animation.from = shown;
        animation.to = wanted ? 1 : 0;
        // Plasma's animation speed; "instant" makes both 0.
        animation.duration = (wanted ? 200 : 150) * Kirigami.Units.longDuration / 200;
        animation.start();
    }

    Connections {
        target: popup.owner
        function onPanelChanged() {
            popup.take();
        }
    }

    NumberAnimation {
        id: animation
        target: popup
        property: "shown"
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.2, 0.8, 0.2, 1, 1, 1]
    }

    MouseArea {
        anchors.fill: parent
        enabled: popup.wanted
        hoverEnabled: true
        acceptedButtons: Qt.AllButtons
        onClicked: popup.owner.openFolder = -1
        onWheel: {}
    }

    Item {
        id: card

        readonly property real edge: Kirigami.Units.largeSpacing

        width: popup.columns * popup.owner.cellWidth + popup.barSpace + edge * 2 + frame.margins.left + frame.margins.right
        // The tiles leave room under their names, so no padding below them.
        height: nameField.height + popup.shownRows * popup.owner.cellHeight + edge
                + frame.margins.top + frame.margins.bottom
        // Around the folder, but never out of the panel.
        x: Math.round(Math.max(edge, Math.min(popup.width - width - edge, popup.anchorPoint.x - width / 2)))
        y: Math.round(Math.max(edge, Math.min(popup.height - height - edge, popup.anchorPoint.y - height / 2)))
        opacity: Math.min(1, popup.shown * 2)
        transform: Scale {
            origin.x: popup.anchorPoint.x - card.x
            origin.y: popup.anchorPoint.y - card.y
            xScale: 0.25 + 0.75 * popup.shown
            yScale: xScale
        }

        KSvg.FrameSvgItem {
            anchors {
                fill: parent
                topMargin: -margins.top
                leftMargin: -margins.left
                rightMargin: -margins.right
                bottomMargin: -margins.bottom
            }
            imagePath: "dialogs/background"
            prefix: "shadow"
        }
        KSvg.FrameSvgItem {
            id: frame
            anchors.fill: parent
            imagePath: "dialogs/background"
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onClicked: popup.owner.nameFieldLeft()
        }

        PlasmaComponents.TextField {
            id: nameField
            x: frame.margins.left + card.edge
            y: frame.margins.top + card.edge
            width: parent.width - x * 2
            horizontalAlignment: TextInput.AlignHCenter
            maximumLength: 60
            font.bold: true
            color: DockTheme.textColor
            placeholderTextColor: Qt.alpha(DockTheme.textColor, 0.55)
            selectionColor: DockTheme.highlightColor
            selectedTextColor: DockTheme.highlightedTextColor
            placeholderText: i18nc("@info:placeholder", "Name this folder")
            text: popup.folder?.name ?? ""
            // Saved as it is typed: the launcher may close at any moment.
            onTextEdited: popup.owner.edited(FavoriteLayout.rename(popup.owner.entries, popup.folderIndex, text))
            onAccepted: popup.owner.nameFieldLeft()
            Keys.onEscapePressed: popup.owner.nameFieldLeft()

            // Plain text until it is being renamed: only then the field's frame.
            Binding {
                target: nameField.background
                property: "opacity"
                value: nameField.activeFocus ? 1 : 0
            }
        }

        Flickable {
            id: area
            x: frame.margins.left + card.edge
            y: nameField.y + nameField.height
            width: popup.columns * popup.owner.cellWidth + popup.barSpace
            height: popup.shownRows * popup.owner.cellHeight
            clip: true
            contentHeight: tiles.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentHeight > height && !popup.owner.drag
            QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {
                id: bar
            }

            Grid {
                id: tiles
                columns: popup.columns

                Repeater {
                    model: popup.folder?.keys ?? []
                    delegate: FavoriteTile {
                        required property string modelData
                        required property int index

                        grid: popup.owner
                        key: modelData
                        folderIndex: popup.folderIndex
                        position: index
                        highlighted: popup.owner.drag ? false : hovered || popup.currentIndex === index
                        opacity: popup.owner.drag?.folder >= 0 && popup.owner.drag.key === key ? 0.3 : 1
                        onPointerMoved: popup.currentIndex = -1
                    }
                }
            }

            // Where something dragged would go.
            Rectangle {
                readonly property int to: popup.owner.drop?.type === "inside" ? popup.owner.drop.to : -1
                readonly property bool atRowEnd: to > 0 && to === popup.count && to % popup.columns === 0
                readonly property int at: atRowEnd ? to - 1 : to

                visible: to >= 0
                x: Math.max(0, (atRowEnd ? popup.columns : to % popup.columns) * popup.owner.cellWidth - 1)
                y: Math.floor(at / popup.columns) * popup.owner.cellHeight + Kirigami.Units.largeSpacing
                width: 2
                height: popup.owner.cellHeight - Kirigami.Units.largeSpacing * 2
                color: DockTheme.highlightColor
            }
        }
    }
}
