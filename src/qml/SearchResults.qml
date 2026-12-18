// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
import io.github.haseeb3011.powerdock

// What the search found, grouped as KRunner groups it.
ListView {
    id: list

    property var search: null // SearchModel: made with the first letter typed

    signal done
    // Right-click on a result: the app's storage id ("" if it is not an app).
    signal menuRequested(string appId, Item item, point position)

    // The id of the app a result starts, from its desktop file ("" for files,
    // settings and the like).
    function appIdOf(result) {
        const url = result.urls?.length > 0 ? result.urls[0].toString() : "";
        return url.endsWith(".desktop") && url.includes("/applications/") ? url.substring(url.lastIndexOf("/") + 1) : "";
    }

    // Until the user picks one, the best result stays selected, however results
    // arrive and reorder.
    property bool picked: false

    function selectBest() {
        if (!picked && count > 0) {
            currentIndex = 0;
        }
    }

    // Rows appearing under a resting pointer must not take the selection.
    readonly property PointerWatch pointer: PointerWatch {}

    function step(rows) {
        picked = true;
        currentIndex = Math.max(0, Math.min(count - 1, currentIndex + rows));
    }

    function activate() {
        if (search && currentIndex >= 0 && currentIndex < count && search.run(search.index(currentIndex, 0))) {
            done();
        }
    }

    // Short of the scroll bar, so that headings and highlights do not cross it.
    readonly property real rowWidth: width - (scrollBar.visible ? scrollBar.width : 0)

    clip: true
    boundsBehavior: Flickable.StopAtBounds
    QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {
        id: scrollBar
        leftInset: 0
        rightInset: 0
    }
    model: search
    // The selection jumps, in position and in size: the list grows it from
    // nothing over ~0.7 s unless told not to.
    highlightMoveDuration: 0
    highlightResizeDuration: 0
    highlight: KSvg.FrameSvgItem {
        imagePath: "widgets/viewitem"
        prefix: "hover"
    }
    // A new search selects the best result again.
    Connections {
        target: list.search
        function onQueryStringChanged() {
            list.picked = false;
            list.selectBest();
        }
        function onRowsInserted() {
            Qt.callLater(list.selectBest);
        }
        function onRowsMoved() {
            Qt.callLater(list.selectBest);
        }
        function onLayoutChanged() {
            Qt.callLater(list.selectBest);
        }
        function onModelReset() {
            Qt.callLater(list.selectBest);
        }
    }

    section.property: "category"
    section.delegate: PlasmaExtras.ListSectionHeader {
        required property string section
        width: list.rowWidth
        text: section
        // The search field keeps the keyboard.
        focusPolicy: Qt.NoFocus
    }

    delegate: Item {
        id: row
        required property int index
        required property var model

        width: list.rowWidth
        height: Kirigami.Units.gridUnit * 2.4

        Kirigami.Icon {
            id: resultIcon
            x: Kirigami.Units.largeSpacing
            anchors.verticalCenter: parent.verticalCenter
            width: Kirigami.Units.iconSizes.medium
            height: width
            source: row.model.decoration
        }
        Column {
            anchors {
                left: resultIcon.right
                right: parent.right
                margins: Kirigami.Units.largeSpacing
                verticalCenter: parent.verticalCenter
            }
            LauncherLabel {
                width: parent.width
                text: row.model.display ?? ""
                maximumLineCount: 1
            }
            LauncherLabel {
                width: parent.width
                visible: text !== ""
                text: row.model.subtext ?? ""
                maximumLineCount: 1
                opacity: 0.6
                font: Kirigami.Theme.smallFont
            }
        }
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPositionChanged: mouse => {
                if (list.pointer.moved(this, mouse.x, mouse.y)) {
                    list.picked = true;
                    list.currentIndex = row.index;
                }
            }
            onClicked: mouse => {
                list.currentIndex = row.index;
                if (mouse.button === Qt.RightButton) {
                    list.picked = true;
                    list.menuRequested(list.appIdOf(row.model), this, Qt.point(mouse.x, mouse.y));
                } else {
                    list.activate();
                }
            }
        }
    }

    LauncherLabel {
        anchors.centerIn: parent
        visible: list.count === 0 && !(list.search?.querying ?? false)
        text: i18nc("@info", "Nothing found")
        opacity: 0.6
    }
}
