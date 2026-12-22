// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PlasmaComponents
import io.github.haseeb3011.powerdock

// Every app in a grid over the whole screen, a page at a time, with the dock
// left in view.
Item {
    id: view

    required property var launcher

    // The whole screen.
    readonly property var blurItems: [view]
    readonly property bool searching: search.text !== ""

    readonly property var apps: AppLauncher.apps
    readonly property real gridTop: search.y + search.height + Kirigami.Units.gridUnit * 2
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
        currentIndex = -1;
        pages.currentIndex = 0;
        pages.positionViewAtBeginning();
    }

    function focusSearch() {
        search.take();
    }

    function turnPage(by) {
        pages.currentIndex = Math.max(0, Math.min(pages.count - 1, pages.currentIndex + by));
    }

    // The Plasma Style's popup surface, over the whole screen: the style says
    // how much shows through.
    KSvg.FrameSvgItem {
        anchors.fill: parent
        imagePath: "dialogs/background"
        enabledBorders: KSvg.FrameSvg.NoBorder
        opacity: view.launcher.shown
    }

    // A click on the empty background closes the launcher.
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
        onWheel: wheel => {
            // One page per notch, or per swipe on a touchpad.
            const delta = Math.abs(wheel.angleDelta.x) > Math.abs(wheel.angleDelta.y) ? wheel.angleDelta.x : wheel.angleDelta.y;
            if (!wheelPause.running && delta !== 0 && !view.searching) {
                view.turnPage(delta < 0 ? 1 : -1);
                wheelPause.start();
            }
        }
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
                const next = view.currentIndex < 0 ? pages.currentIndex * view.perPage
                                                   : view.currentIndex + columns + rows * view.columns;
                view.currentIndex = Math.max(0, Math.min(view.apps.length - 1, next));
                pages.currentIndex = Math.floor(view.currentIndex / view.perPage);
            }
            onAccepted: {
                if (view.searching) {
                    results.activate();
                } else if (view.apps[view.currentIndex]) {
                    view.launcher.launch(view.apps[view.currentIndex].id);
                }
            }
            onEscaped: {
                if (view.searching) {
                    text = "";
                } else {
                    view.launcher.close();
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
            visible: !view.searching
            y: view.gridTop
            width: view.width
            height: view.gridSpace
            orientation: ListView.Horizontal
            // Turned by the wheel, the arrow keys and the dots.
            interactive: false
            snapMode: ListView.SnapOneItem
            highlightRangeMode: ListView.StrictlyEnforceRange
            highlightMoveDuration: Kirigami.Units.longDuration
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            model: view.pageList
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
                                    if (view.pointer.moved(this, mouse.x, mouse.y)) {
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
            visible: !view.searching && pages.count > 1
            interactive: true
            count: pages.count
            currentIndex: pages.currentIndex
            onCurrentIndexChanged: pages.currentIndex = currentIndex
        }
    }
}
