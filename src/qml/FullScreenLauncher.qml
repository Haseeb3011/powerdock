// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PlasmaComponents
import io.github.haseeb3011.powerdock

import "Categories.js" as Categories

// Every app in a grid over the whole screen, a page at a time, with the dock
// left in view.
Item {
    id: view

    required property var launcher

    // The whole screen.
    readonly property var blurItems: [view]
    readonly property bool searching: search.text !== ""

    // Every app, as pages of a grid under a row of categories or as a box per category.
    readonly property bool byCategory: DockSettings.allAppsView === 1
    readonly property var groups: Categories.groups(AppLauncher.apps, i18nc("@title apps of no other category", "Other"), [])
    // The category the pages are narrowed to, or "".
    property string category: ""
    onGroupsChanged: if (category !== "" && !groups.some(group => group.name === category)) category = ""
    onCategoryChanged: {
        currentIndex = -1;
        pages.currentIndex = 0;
    }
    // Not read through the groups while all are shown: the pages would be built over again.
    readonly property var apps: category === "" ? AppLauncher.apps : Categories.within(AppLauncher.apps, groups, category)
    readonly property real gridTop: byCategory ? search.y + search.height + Kirigami.Units.gridUnit * 2
                                               : categoryBar.y + categoryBar.height + Kirigami.Units.gridUnit
    // A category is open in its popup: it has the keyboard then.
    readonly property bool folderOpen: boxes.item?.popupVisible ?? false

    // At once, as the launcher goes.
    function closeFolder() {
        boxes.item?.close();
    }
    readonly property real gridSpace: height - gridTop - launcher.bottomOffset - Kirigami.Units.gridUnit * 3
    // Like macOS's Launchpad: a page of 7 by 5 (5 by 7 on an upright screen)
    // spread over the screen, with icons that grow with it. Small screens get
    // fewer.
    readonly property bool upright: height > width
    // Centred, and clear of a dock on a side edge.
    readonly property real spreadWidth: Math.min(width * 0.86, width - 2 * (launcher.besideDock ? launcher.dockSpace : 0))
    readonly property real leastCell: Kirigami.Units.gridUnit * 7
    readonly property int columns: Math.max(1, Math.min(upright ? 5 : 7, Math.floor(spreadWidth / leastCell)))
    readonly property int rows: Math.max(1, Math.min(upright ? 7 : 5, Math.floor(gridSpace / leastCell)))
    // Room under the icon for two lines of its name.
    readonly property real labelSpace: Kirigami.Units.gridUnit * 3.6
    readonly property int iconSize: Math.max(48, Math.min(128, Math.floor((gridSpace / rows - labelSpace) / 8) * 8))
    // Whole pixels, so that text stays sharp.
    readonly property int tileWidth: Math.floor(Math.min(spreadWidth / columns, Math.max(Kirigami.Units.gridUnit * 8, iconSize * 1.6)))
    readonly property int tileHeight: Math.ceil(iconSize + labelSpace)
    readonly property int columnGap: columns < 2 ? 0 : Math.max(0, Math.floor((spreadWidth - columns * tileWidth) / (columns - 1)))
    readonly property int rowGap: rows < 2 ? 0 : Math.max(0, Math.floor((gridSpace - rows * tileHeight) / (rows - 1)))
    // Zero until the view has a size: one app to a page is not a layout.
    readonly property int perPage: width > 0 && gridSpace > 0 ? columns * rows : 0
    readonly property var pageList: {
        const list = [];
        for (let i = 0; perPage > 0 && i < apps.length; i += perPage) {
            list.push(apps.slice(i, i + perPage));
        }
        return list;
    }

    // The app chosen with the keyboard or under the pointer.
    property int currentIndex: -1

    // The grid appearing under a resting pointer must not take the selection.
    readonly property PointerWatch pointer: PointerWatch {}

    function reset() {
        search.text = "";
        category = "";
        boxes.item?.reset();
        settle.stop();
        currentIndex = -1;
        pages.currentIndex = 0;
        pages.positionViewAtBeginning();
    }

    function focusSearch() {
        search.take();
    }

    function turnPage(by) {
        settle.stop();
        pages.currentIndex = Math.max(0, Math.min(pages.count - 1, pages.currentIndex + by));
    }

    // Moves the keyboard's choice. Left and right from the edge of a page lead to
    // the page beside it, on the same row; with one page only, to the next line.
    function step(dx, dy) {
        let next = currentIndex + dx + dy * columns;
        if (currentIndex < 0) {
            next = pages.currentIndex * perPage;
        } else if (dx !== 0 && pages.count > 1) {
            const cell = currentIndex % perPage;
            if (cell % columns === (dx > 0 ? columns - 1 : 0)) {
                const page = Math.floor(currentIndex / perPage) + dx;
                if (page < 0 || page >= pages.count) {
                    return;
                }
                const lastRow = Math.floor((Math.min(perPage, apps.length - page * perPage) - 1) / columns);
                next = page * perPage + Math.min(Math.floor(cell / columns), lastRow) * columns + (dx > 0 ? 0 : columns - 1);
            }
        }
        currentIndex = Math.max(0, Math.min(apps.length - 1, next));
        settle.stop();
        pages.currentIndex = Math.floor(currentIndex / perPage);
    }

    // One page per notch, or per swipe on a touchpad.
    function wheelTurn(wheel) {
        const delta = Math.abs(wheel.angleDelta.x) > Math.abs(wheel.angleDelta.y) ? wheel.angleDelta.x : wheel.angleDelta.y;
        if (!wheelPause.running && delta !== 0 && !searching) {
            turnPage(delta < 0 ? 1 : -1);
            wheelPause.start();
        }
    }

    // The Plasma Style's popup surface, over the whole screen: the style says
    // how much shows through.
    KSvg.FrameSvgItem {
        anchors.fill: parent
        imagePath: "dialogs/background"
        enabledBorders: KSvg.FrameSvg.NoBorder
        opacity: view.launcher.shown
    }

    // A click on the empty background closes the launcher. A drag there, above or
    // below the pages, turns them and closes nothing.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        property point from
        onPressed: mouse => from = Qt.point(mouse.x, mouse.y)
        onClicked: mouse => {
            const dx = mouse.x - from.x;
            const dy = mouse.y - from.y;
            if (Math.max(Math.abs(dx), Math.abs(dy)) > Application.styleHints.startDragDistance) {
                if (mouse.button === Qt.LeftButton && !view.searching && Math.abs(dx) > Math.abs(dy)) {
                    view.turnPage(dx < 0 ? 1 : -1);
                }
            } else if (mouse.button === Qt.RightButton) {
                view.launcher.showBackgroundMenu(this, Qt.point(mouse.x, mouse.y));
            } else {
                view.launcher.close();
            }
        }
        onWheel: wheel => view.wheelTurn(wheel)
    }
    Timer {
        id: wheelPause
        interval: 250
    }

    // Zooms into place as it fades in, and a little way back out as it goes.
    Item {
        anchors.fill: parent
        // Drawn once and then scaled, while it moves (BUG-052).
        layer.enabled: view.launcher.shown < 1
        layer.smooth: true
        opacity: view.launcher.shown
        scale: 1 + (view.launcher.opened ? 0.14 : 0.08) * (1 - view.launcher.shown)

        SearchField {
            id: search
            width: Math.min(Kirigami.Units.gridUnit * 24, view.width - Kirigami.Units.gridUnit * 4)
            height: implicitHeight
            anchors.horizontalCenter: parent.horizontalCenter
            y: Kirigami.Units.gridUnit * 3
            onTextChanged: view.launcher.searchFor(text)
            onNavigate: (columns, rows) => {
                if (view.searching) {
                    results.step(rows || columns);
                    return;
                }
                if (view.byCategory) {
                    boxes.item?.navigate(columns, rows);
                    return;
                }
                view.step(columns, rows);
            }
            onAccepted: {
                if (view.searching) {
                    results.activate();
                } else if (view.byCategory) {
                    boxes.item?.activate();
                } else if (view.apps[view.currentIndex]) {
                    view.launcher.launch(view.apps[view.currentIndex].id);
                }
            }
            onEscaped: {
                if (view.searching) {
                    text = "";
                } else if (!boxes.item?.back()) {
                    view.launcher.close();
                }
            }
        }

        ViewButton {
            visible: !view.searching
            anchors.left: search.right
            anchors.leftMargin: Kirigami.Units.gridUnit
            anchors.verticalCenter: search.verticalCenter
            launcher: view.launcher
        }

        CategoryBar {
            id: categoryBar
            visible: !view.searching && !view.byCategory
            // The full width, its chips centred by the padding, and endless until the screen's width
            // is known: narrow, even for a moment, the chips stand one to a line, the grid starts
            // lower and its pages are built twice.
            width: view.width > 0 ? view.width - Kirigami.Units.gridUnit * 4 : 100000
            leftPadding: Math.max(0, Math.floor((width - lineWidth) / 2))
            x: Kirigami.Units.gridUnit * 2
            y: search.y + search.height + Kirigami.Units.gridUnit
            names: view.groups.map(group => group.name)
            current: view.category
            onPicked: name => {
                view.category = name;
                view.focusSearch();
            }
        }

        // Made when first shown.
        Loader {
            id: boxes
            property bool made: false
            onVisibleChanged: if (view.byCategory) made = true
            visible: !view.searching && view.byCategory
            active: made || view.byCategory
            y: view.gridTop
            width: view.width
            height: view.gridSpace + Kirigami.Units.gridUnit * 2
            sourceComponent: CategoryGrid {
                apps: AppLauncher.apps
                columns: view.upright ? 3 : 5
                cardSize: Math.min(Math.floor((height - Kirigami.Units.gridUnit * 5) / 2),
                                   Math.floor(view.width / (view.upright ? 4.5 : 7)))
                iconSize: Math.min(Kirigami.Units.iconSizes.huge, Math.floor(cardSize / 3))
                overlay: view
                onLaunched: appId => view.launcher.launch(appId)
                onMenuRequested: (appId, item, position) => view.launcher.showMenu(appId, null, item, position)
                onTyped: text => {
                    search.text += text;
                    view.focusSearch();
                }
            }
        }

        PowerButtons {
            id: power
            anchors.right: parent.right
            anchors.rightMargin: Kirigami.Units.gridUnit
            y: Kirigami.Units.gridUnit
            namesBelow: true
            onChosen: view.launcher.close()
        }
        ProfileButton {
            visible: power.grouped
            anchors.right: power.left
            anchors.rightMargin: Kirigami.Units.smallSpacing
            y: power.y
            onClicked: {
                view.launcher.close();
                AppLauncher.accountSettings();
            }
        }

        SearchResults {
            id: results
            visible: view.searching
            anchors.horizontalCenter: parent.horizontalCenter
            y: view.gridTop
            width: Math.min(Kirigami.Units.gridUnit * 32, view.width - Kirigami.Units.gridUnit * 4)
            height: view.gridSpace
            search: view.launcher.search
            onDone: view.launcher.close()
            onMenuRequested: (appId, item, position) => {
                if (appId !== "") {
                    view.launcher.showMenu(appId, null, item, position);
                } else {
                    view.launcher.showBackgroundMenu(item, position);
                }
            }
        }

        ListView {
            id: pages
            visible: !view.searching && !view.byCategory
            y: view.gridTop
            width: view.width
            height: view.gridSpace
            orientation: ListView.Horizontal
            // Turned by dragging, the wheel, the arrow keys and the dots. A drag
            // that starts on an app turns the page and does not start the app.
            interactive: true

            // A drag turns one page: a tenth of the way across is enough, and a
            // quick flick needs less.
            property int dragPage: 0
            property double dragSince: 0
            onDragStarted: {
                settle.stop();
                view.currentIndex = -1;
                dragPage = Math.round((contentX - originX) / width);
                dragSince = Date.now();
            }
            onDragEnded: {
                // Or the tile that ends up under the pointer is taken for one moved onto.
                view.pointer.forget();
                const moved = contentX - originX - dragPage * width;
                const enough = Date.now() - dragSince < 250 ? Kirigami.Units.gridUnit * 2 : width / 10;
                const to = dragPage + (Math.abs(moved) > enough ? Math.sign(moved) : 0);
                // After Qt has begun its own glide, to replace it.
                Qt.callLater(settleOn, Math.max(0, Math.min(count - 1, to)));
            }
            // Qt's glide takes the same time whatever Plasma's animation speed is.
            function settleOn(page) {
                cancelFlick();
                settle.to = originX + page * width;
                settle.restart();
            }
            NumberAnimation {
                id: settle
                target: pages
                property: "contentX"
                duration: 250 * Kirigami.Units.longDuration / 200
                easing.type: Easing.OutCubic
            }
            snapMode: ListView.SnapOneItem
            highlightRangeMode: ListView.StrictlyEnforceRange
            highlightMoveDuration: Kirigami.Units.longDuration
            // Past the first and last page it gives a little and springs back.
            boundsBehavior: Flickable.DragOverBounds
            clip: true
            model: view.byCategory ? [] : view.pageList
            // Turned by the wheel or a dot, the choice left behind is dropped:
            // Enter must not start an app that is out of sight (BUG-057).
            onCurrentIndexChanged: {
                if (view.currentIndex >= 0 && Math.floor(view.currentIndex / view.perPage) !== currentIndex) {
                    view.currentIndex = -1;
                }
            }

            delegate: Item {
                id: page
                required property var modelData
                required property int index

                width: pages.width
                height: pages.height

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton) {
                            view.launcher.showBackgroundMenu(this, Qt.point(mouse.x, mouse.y));
                        } else {
                            view.launcher.close();
                        }
                    }
                    // Here, or the pages would take the wheel for themselves.
                    onWheel: wheel => view.wheelTurn(wheel)
                }

                Grid {
                    anchors.horizontalCenter: parent.horizontalCenter
                    columns: view.columns
                    columnSpacing: view.columnGap
                    rowSpacing: view.rowGap

                    Repeater {
                        model: page.modelData
                        delegate: AppTile {
                            id: tile
                            required property var modelData
                            required property int index
                            readonly property int appIndex: page.index * view.perPage + index
                        // They arrive from the top left to the bottom right.
                        readonly property real arrived: view.launcher.arrival(Math.floor(index / view.columns) * 2 + index % view.columns,
                                                                             (view.rows - 1) * 2 + view.columns)

                            width: view.tileWidth
                            height: view.tileHeight
                            iconSize: view.iconSize
                            icon: modelData.icon
                            text: modelData.name
                            labelFont: Kirigami.Theme.defaultFont
                            highlighted: view.currentIndex === appIndex
                        opacity: arrived
                        transform: Translate {
                            y: 18 * (1 - tile.arrived)
                        }

                            MouseArea {
                                id: area
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onPositionChanged: mouse => {
                                    // Nothing is chosen while the pages are dragged.
                                    if (view.pointer.moved(this, mouse.x, mouse.y) && !pages.dragging) {
                                        view.currentIndex = tile.appIndex;
                                    }
                                }
                                onExited: if (view.currentIndex === tile.appIndex) view.currentIndex = -1
                                onClicked: mouse => {
                                    if (mouse.button === Qt.RightButton) {
                                        view.launcher.showMenu(tile.modelData.id, null, area, Qt.point(mouse.x, mouse.y));
                                    } else {
                                        view.launcher.launch(tile.modelData.id);
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        PlasmaComponents.PageIndicator {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: pages.bottom
            anchors.topMargin: Kirigami.Units.largeSpacing
            visible: !view.searching && !view.byCategory && pages.count > 1
            interactive: true
            count: pages.count
            currentIndex: pages.currentIndex
            onCurrentIndexChanged: pages.currentIndex = currentIndex
        }
    }
}
