// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick

// A favorite or a folder of them as a tile that can be clicked, right-clicked
// and dragged, in the grid or in an open folder.
AppTile {
    id: tile

    required property var grid // FavoritesGrid
    // Empty for a folder.
    property string key: ""
    // The folder the tile is in (-1: none), and its place there or in the grid.
    property int folderIndex: -1
    property int position: 0

    readonly property bool hovered: area.containsMouse
    readonly property var folder: key === "" ? grid.entries[position] : null
    readonly property var favorite: grid.favorites[key]

    signal pointerMoved
    signal activated

    width: grid.cellWidth
    height: grid.cellHeight
    icon: favorite?.icon ?? ""
    folderIcons: folder?.keys ? folder.keys.map(other => grid.favorites[other]?.icon ?? "") : null
    text: folder?.keys ? folder.name || i18nc("@label a folder without a name", "Folder") : favorite?.name ?? ""
    onActivated: if (key !== "") grid.activated(key)

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        property point pressPoint
        property bool dragged: false

        onPressed: mouse => {
            pressPoint = Qt.point(mouse.x, mouse.y);
            dragged = false;
        }
        onPositionChanged: mouse => {
            // Through global coordinates: the tile may be in the folder's popup window.
            const point = tile.grid.mapFromGlobal(area.mapToGlobal(mouse.x, mouse.y));
            if (tile.grid.drag) {
                tile.grid.dragMove(point);
            } else if (pressedButtons & Qt.LeftButton
                       && Math.hypot(mouse.x - pressPoint.x, mouse.y - pressPoint.y) > Application.styleHints.startDragDistance) {
                dragged = true;
                tile.grid.startDrag({ key: tile.key, folder: tile.folderIndex, index: tile.position }, point);
            } else if (!pressed && tile.grid.pointer.moved(area, mouse.x, mouse.y)) {
                tile.pointerMoved();
            }
        }
        onReleased: if (tile.grid.drag) tile.grid.endDrag()
        onCanceled: {
            tile.grid.drag = null;
            tile.grid.drop = null;
        }
        onClicked: mouse => {
            const at = area.mapToGlobal(mouse.x, mouse.y);
            if (dragged || tile.grid.secondClick(at)) {
                return;
            }
            if (mouse.button === Qt.RightButton) {
                tile.grid.menuRequested(tile.key, tile.folderIndex, tile.position, area, Qt.point(mouse.x, mouse.y));
            } else {
                if (tile.key === "") {
                    tile.grid.openedAt = at;
                    tile.grid.openedTime = Date.now();
                }
                tile.activated();
            }
        }
    }
}
