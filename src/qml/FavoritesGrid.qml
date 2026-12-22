// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

import "FavoriteLayout.js" as FavoriteLayout

// The favorites as tiles, with folders. Dragging a tile onto another makes a
// folder, dragging between tiles reorders, and a folder opens as a popup.
Item {
    id: grid

    // The arrangement to show (FavoriteLayout.reconcile) and the favorites by key.
    property var entries: []
    property var favorites: ({})
    property int columns: 6
    property int openFolder: -1
    // The tile chosen with the keyboard, an index into `entries`.
    property int currentIndex: -1
    // What an open folder and a dragged icon are drawn over.
    property Item overlay: grid
    // How far in a tile has arrived, as the launcher opens: (order, count) => 0…1.
    property var arrival: null

    // How far an open folder is out, 0 to 1.
    readonly property bool popupVisible: popup.item?.popupVisible ?? false

    signal edited(var layout)
    signal activated(string key)
    // `folder` is the folder the tile is in (-1: none); `key` is empty for a folder.
    signal menuRequested(string key, int folder, int index, Item item, point position)
    signal nameFieldLeft
    signal typed(string text)

    readonly property real cellWidth: Math.floor(width / columns)
    readonly property real cellHeight: Kirigami.Units.iconSizes.large + Kirigami.Units.gridUnit * 2.6

    // The open folder's entry.
    readonly property var panel: openFolder >= 0 && FavoriteLayout.isFolder(entries[openFolder]) ? entries[openFolder] : null

    implicitHeight: Math.ceil(entries.length / columns) * cellHeight

    // While apply() saves, the open folder may be at another index for a moment.
    property bool applying: false
    onEntriesChanged: if (!applying && openFolder >= 0 && !FavoriteLayout.isFolder(entries[openFolder])) openFolder = -1

    // Where and when a folder was last clicked open.
    property point openedAt
    property double openedTime: 0

    // The second half of a double-click on a folder lands in the popup that has
    // just grown under the pointer: it must not start an app (BUG-054).
    function secondClick(at) {
        return Date.now() - openedTime < Application.styleHints.mouseDoubleClickInterval
               && Math.hypot(at.x - openedAt.x, at.y - openedAt.y) <= Application.styleHints.startDragDistance;
    }

    // Close the folder without the animation.
    function close() {
        openFolder = -1;
        popup.item?.snap();
    }

    // Tiles sliding under a resting pointer, as the arrow keys scroll them,
    // must not take the selection (shared with the open folder's tiles).
    readonly property PointerWatch pointer: PointerWatch {}

    function reset() {
        close();
        pointer.forget();
        currentIndex = -1;
        drag = null;
        drop = null;
    }

    // Enter: what the keyboard is on.
    function activate() {
        if (openFolder >= 0) {
            popup.item?.activate();
        } else if (FavoriteLayout.isFolder(entries[currentIndex])) {
            openFolder = currentIndex;
            popup.item.currentIndex = 0;
        } else if (entries[currentIndex] !== undefined) {
            activated(entries[currentIndex]);
        }
    }

    // Arrow keys, in the open folder if there is one.
    function navigate(dx, dy) {
        if (openFolder >= 0) {
            popup.item?.navigate(dx, dy);
        } else if (currentIndex < 0 || currentIndex >= entries.length) {
            currentIndex = entries.length > 0 ? 0 : -1;
        } else {
            const next = currentIndex + dx + dy * columns;
            if (next >= 0 && next < entries.length) {
                currentIndex = next;
            } else if (dy > 0 && Math.floor(currentIndex / columns) < Math.floor((entries.length - 1) / columns)) {
                currentIndex = entries.length - 1;
            }
        }
    }

    // ---- Dragging -------------------------------------------------------------

    // What is being dragged: { key, folder, index, x, y, left (its folder) }.
    property var drag: null
    // Where it would land: { type: "move" | "onto" | "inside", to }.
    property var drop: null

    function startDrag(source, point) {
        currentIndex = -1;
        drag = { key: source.key, folder: source.folder, index: source.index, x: point.x, y: point.y, left: false };
        dragMove(point);
    }

    function dragMove(point) {
        // Out of its folder's popup, which then closes, for good.
        let left = drag.left;
        let inside = -1;
        if (drag.folder >= 0 && !left) {
            inside = popup.item.dropIndexAt(grid, point);
            left = inside < 0;
        }
        drag = Object.assign({}, drag, { x: point.x, y: point.y, left: left });
        if (drag.folder >= 0 && !left) {
            drop = { type: "inside", to: inside };
            return;
        }
        const column = Math.max(0, Math.min(columns - 1, Math.floor(point.x / cellWidth)));
        const fraction = Math.max(0, Math.min(1, point.x / cellWidth - column));
        const after = fraction >= 0.5 ? 1 : 0;
        const i = Math.max(0, Math.floor(point.y / cellHeight)) * columns + column;
        const itself = drag.folder < 0 && drag.index === i;
        // The middle of a tile takes the app in; its edges put it beside.
        if (drag.key !== "" && !itself && i < entries.length && fraction > 0.25 && fraction < 0.75) {
            drop = { type: "onto", to: i };
        } else {
            drop = { type: "move", to: Math.min(entries.length, i + after) };
        }
    }

    function endDrag() {
        const from = drag;
        const to = drop;
        drag = null;
        drop = null;
        if (!from || !to) {
            return;
        }
        let result;
        if (to.type === "inside") {
            result = FavoriteLayout.moveInside(entries, from.folder, from.key, to.to);
        } else if (to.type === "onto") {
            result = FavoriteLayout.dropOn(entries, from.key, to.to);
        } else if (from.folder >= 0) {
            result = FavoriteLayout.moveKey(entries, from.key, to.to);
        } else {
            result = FavoriteLayout.moveEntry(entries, from.index, to.to);
        }
        apply(result, from.key, from.left);
    }

    // Save a new arrangement, keeping the open folder open wherever it moved.
    function apply(layout, movedKey, close) {
        const stays = panel && !close ? panel.keys.filter(key => key !== movedKey) : [];
        const reopen = layout.findIndex(entry => FavoriteLayout.isFolder(entry) && stays.some(key => entry.keys.includes(key)));
        applying = true;
        edited(layout);
        openFolder = reopen;
        applying = false;
    }

    // ---- Tiles ----------------------------------------------------------------

    Repeater {
        model: grid.entries

        delegate: FavoriteTile {
            required property var modelData
            required property int index

            readonly property real arrived: grid.arrival ? grid.arrival(index, grid.entries.length) : 1

            grid: parent
            key: FavoriteLayout.isFolder(modelData) ? "" : modelData
            position: index
            x: (index % grid.columns) * cellWidth
            y: Math.floor(index / grid.columns) * cellHeight
            highlighted: grid.drag ? false : grid.currentIndex >= 0 ? grid.currentIndex === index : hovered
            marked: grid.drop?.type === "onto" && index === grid.drop.to
            layer.enabled: arrived < 1
            layer.smooth: true
            opacity: (grid.drag?.folder < 0 && grid.drag.index === index ? 0.3 : 1) * arrived
            transform: [
                Scale {
                    origin.x: width / 2
                    origin.y: height / 2
                    xScale: 0.9 + 0.1 * arrived
                    yScale: xScale
                },
                Translate {
                    y: 14 * (1 - arrived)
                }
            ]
            onPointerMoved: grid.currentIndex = -1
            onActivated: if (key === "") grid.openFolder = index
        }
    }

    // ---- Over the tiles -------------------------------------------------------

    // There from the first folder on, not only from the moment one opens: a popup
    // window needs its size and place before it shows (BUG-098).
    Loader {
        id: popup
        property bool made: false
        readonly property bool wanted: grid.entries.some(FavoriteLayout.isFolder)
        onWantedChanged: if (wanted) made = true
        parent: grid.overlay
        anchors.fill: parent
        active: made
        sourceComponent: FolderPopup {
            owner: grid
        }
    }

    // The drop line between tiles.
    Rectangle {
        // After the last tile of a full row, the line goes at that row's end.
        readonly property int to: grid.drop?.type === "move" ? grid.drop.to : -1
        readonly property bool atRowEnd: to > 0 && to === grid.entries.length && to % grid.columns === 0
        readonly property int at: atRowEnd ? to - 1 : to

        visible: to >= 0
        x: Math.max(0, (atRowEnd ? grid.columns : to % grid.columns) * grid.cellWidth - 1)
        y: Math.floor(at / grid.columns) * grid.cellHeight + Kirigami.Units.largeSpacing
        width: 2
        height: grid.cellHeight - Kirigami.Units.largeSpacing * 2
        color: DockTheme.highlightColor
    }

    Kirigami.Icon {
        readonly property var favorite: grid.drag ? grid.favorites[grid.drag.key] : null
        readonly property point at: grid.drag && parent ? parent.mapFromItem(grid, grid.drag.x, grid.drag.y) : Qt.point(0, 0)

        parent: grid.overlay
        z: 1
        // Inside its folder, the popup draws it.
        visible: !!grid.drag && (grid.drag.folder < 0 || grid.drag.left)
        x: at.x - width / 2
        y: at.y - height / 2
        width: Kirigami.Units.iconSizes.large
        height: width
        source: favorite?.icon ?? "folder"
        opacity: 0.85
    }
}
