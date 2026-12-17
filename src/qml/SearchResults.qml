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

    required property var search // SearchModel

    signal done

    // Until the user picks one, the best result stays selected, however results
    // arrive and reorder.
    property bool picked: false

    function selectBest() {
        if (!picked && count > 0) {
            currentIndex = 0;
        }
    }

    // Rows appearing under a resting pointer must not take the selection.
    property point pointerAt: Qt.point(-1, -1)

    function pointerMoved(item, x, y) {
        const at = item.mapToGlobal(x, y);
        const first = pointerAt.x < 0;
        // Under a still pointer, what slides past reports places that differ
        // by rounding.
        const moved = !first && Math.hypot(at.x - pointerAt.x, at.y - pointerAt.y) > 1;
        if (first || moved) {
            pointerAt = at;
        }
        return moved;
    }

    function step(rows) {
        picked = true;
        currentIndex = Math.max(0, Math.min(count - 1, currentIndex + rows));
    }

    function activate() {
        if (currentIndex >= 0 && currentIndex < count && search.run(search.index(currentIndex, 0))) {
            done();
        }
    }

    // Short of the scroll bar, so that headings and highlights do not cross it.
    readonly property real rowWidth: width - (scrollBar.visible ? scrollBar.width : 0)

    clip: true
    boundsBehavior: Flickable.StopAtBounds
    QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {
        id: scrollBar
    }
    model: search
    highlightMoveDuration: 0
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
            onPositionChanged: mouse => {
                if (list.pointerMoved(this, mouse.x, mouse.y)) {
                    list.picked = true;
                    list.currentIndex = row.index;
                }
            }
            onClicked: {
                list.currentIndex = row.index;
                list.activate();
            }
        }
    }

    LauncherLabel {
        anchors.centerIn: parent
        visible: list.count === 0 && !list.search.querying
        text: i18nc("@info", "Nothing found")
        opacity: 0.6
    }
}
