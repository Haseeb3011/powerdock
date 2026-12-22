// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PlasmaComponents
import io.github.haseeb3011.powerdock

// An opened category: a Plasma popup of its own, so that the compositor blurs what is behind it.
// It grows out of its box, as a folder of favorites does (FolderPopup.qml, which explains the
// window flags and the pause at the end).
Item {
    id: popup

    required property var owner // CategoryGrid

    readonly property bool wanted: owner.opened !== ""
    readonly property alias popupVisible: window.visible
    property real shown: 0
    // Kept while it shrinks away.
    property var group: null
    property int currentIndex: -1

    readonly property int count: group?.apps.length ?? 0
    readonly property int columns: Math.max(3, Math.min(5, count))
    readonly property real cellWidth: Math.max(Kirigami.Units.gridUnit * 6, Math.round(owner.iconSize * 1.9))
    readonly property real cellHeight: owner.iconSize + Math.ceil(Kirigami.Units.gridUnit * 3.4)
    readonly property int shownRows: Math.min(3, Math.ceil(count / columns))
    readonly property real barSpace: count > columns * 3 ? bar.width : 0
    property point anchorPoint
    property point base
    // It is made when first wanted, so the window has to wait until it has a size and a place:
    // shown before that, it ends the Wayland connection (BUG-098).
    property bool ready: false

    readonly property real edge: Kirigami.Units.largeSpacing
    readonly property real cardWidth: columns * cellWidth + barSpace + edge * 2 + frame.margins.left + frame.margins.right
    // The tiles leave room under their names, so no padding below them.
    readonly property real cardHeight: title.height + shownRows * cellHeight + edge + frame.margins.top + frame.margins.bottom
    readonly property real cardX: Math.round(Math.max(edge, Math.min(width - cardWidth - edge, anchorPoint.x - cardWidth / 2)))
    readonly property real cardY: Math.round(Math.max(edge, Math.min(height - cardHeight - edge, anchorPoint.y - cardHeight / 2)))

    function snap() {
        animation.stop();
        shown = 0;
        currentIndex = -1;
    }

    function navigate(dx, dy) {
        currentIndex = currentIndex < 0 ? 0 : Math.max(0, Math.min(count - 1, currentIndex + dx + dy * columns));
        const top = Math.floor(currentIndex / columns) * cellHeight;
        area.contentY = Math.max(top + cellHeight - area.height, Math.min(area.contentY, top));
    }

    function handleKey(event) {
        switch (event.key) {
        case Qt.Key_Escape:
            owner.opened = "";
            break;
        case Qt.Key_Left:
        case Qt.Key_Backtab:
            navigate(-1, 0);
            break;
        case Qt.Key_Right:
        case Qt.Key_Tab:
            navigate(1, 0);
            break;
        case Qt.Key_Up:
            navigate(0, -1);
            break;
        case Qt.Key_Down:
            navigate(0, 1);
            break;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (group?.apps[currentIndex]) {
                owner.launched(group.apps[currentIndex].id);
            }
            break;
        default:
            // Anything else typed goes to the search.
            if (event.text.trim() === "" || event.text.charCodeAt(0) < 32 || event.text.charCodeAt(0) === 127
                    || event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) {
                return;
            }
            owner.opened = "";
            owner.typed(event.text);
        }
        event.accepted = true;
    }

    onShownChanged: window.scheduleEffectsUpdate()

    function update() {
        if (wanted) {
            group = owner.groups.find(g => g.name === owner.opened) ?? null;
            currentIndex = -1;
            area.contentY = 0;
            const card = owner.openedCard;
            anchorPoint = card ? mapFromItem(card, card.width / 2, owner.cardSize / 2) : Qt.point(width / 2, height / 2);
            base = mapToGlobal(0, 0);
            keys.forceActiveFocus();
        }
        animation.stop();
        move.from = shown;
        move.to = wanted ? 1 : 0;
        move.duration = (wanted ? 200 : 150) * Kirigami.Units.longDuration / 200;
        move.easing.type = wanted ? Easing.BezierSpline : Easing.InCubic;
        settle.duration = wanted ? 0 : 50;
        animation.start();
    }

    onWantedChanged: update()
    Component.onCompleted: {
        if (wanted) {
            update();
        }
        ready = true;
    }

    SequentialAnimation {
        id: animation

        NumberAnimation {
            id: move
            target: popup
            property: "shown"
            easing.bezierCurve: [0.2, 0.8, 0.2, 1, 1, 1]
        }
        PauseAnimation {
            id: settle
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: popup.wanted
        hoverEnabled: true
        acceptedButtons: Qt.AllButtons
        onClicked: popup.owner.opened = ""
        onWheel: {}
    }

    PopupWindow {
        id: window

        transientParent: popup.Window.window
        flags: popup.wanted ? Qt.Popup | Qt.FramelessWindowHint
                            : Qt.Popup | Qt.FramelessWindowHint | Qt.WindowTransparentForInput
        visible: popup.ready && (popup.wanted || popup.shown > 0 || animation.running)
        x: popup.base.x + popup.cardX - shadow.margins.left
        y: popup.base.y + popup.cardY - shadow.margins.top
        width: popup.cardWidth + shadow.margins.left + shadow.margins.right
        height: popup.cardHeight + shadow.margins.top + shadow.margins.bottom
        blurItems: popup.shown > 0 ? [frame] : []

        // The compositor closed it (a click elsewhere).
        onVisibleChanged: {
            if (!visible && popup.wanted) {
                popup.snap();
                popup.owner.opened = "";
            }
        }

        Item {
            id: keys
            anchors.fill: parent
            focus: true
            Keys.onPressed: event => popup.handleKey(event)

            Kirigami.Theme.inherit: false
            Kirigami.Theme.textColor: DockTheme.textColor
            Kirigami.Theme.backgroundColor: DockTheme.backgroundColor
            Kirigami.Theme.highlightColor: DockTheme.highlightColor
            Kirigami.Theme.highlightedTextColor: DockTheme.highlightedTextColor

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onClicked: popup.owner.opened = ""
            }

            Item {
                id: card

                x: shadow.margins.left
                y: shadow.margins.top
                width: popup.cardWidth
                height: popup.cardHeight
                opacity: Math.min(1, popup.shown * 2)
                transform: Scale {
                    origin.x: popup.anchorPoint.x - popup.cardX
                    origin.y: popup.anchorPoint.y - popup.cardY
                    xScale: 0.25 + 0.75 * popup.shown
                    yScale: xScale
                }

                KSvg.FrameSvgItem {
                    id: shadow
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
                    onClicked: keys.forceActiveFocus()
                }

                SectionHeader {
                    id: title
                    x: frame.margins.left + popup.edge * 2
                    y: frame.margins.top
                    width: parent.width - x * 2
                    level: 4
                    textOpacity: 1
                    text: popup.group?.name ?? ""
                }

                Flickable {
                    id: area
                    x: frame.margins.left + popup.edge
                    y: title.y + title.height + popup.edge
                    width: popup.columns * popup.cellWidth + popup.barSpace
                    height: popup.shownRows * popup.cellHeight
                    clip: true
                    contentHeight: tiles.implicitHeight
                    boundsBehavior: Flickable.StopAtBounds
                    QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {
                        id: bar
                        leftInset: 0
                        rightInset: 0
                    }

                    Grid {
                        id: tiles
                        columns: popup.columns

                        Repeater {
                            model: popup.group?.apps ?? []
                            delegate: AppTile {
                                id: tile
                                required property var modelData
                                required property int index

                                width: popup.cellWidth
                                height: popup.cellHeight
                                iconSize: popup.owner.iconSize
                                icon: modelData.icon
                                text: modelData.name
                                highlighted: popup.currentIndex >= 0 ? popup.currentIndex === index : tileArea.containsMouse

                                MouseArea {
                                    id: tileArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    onPositionChanged: popup.currentIndex = -1
                                    onClicked: mouse => {
                                        if (mouse.button === Qt.RightButton) {
                                            popup.owner.menuRequested(tile.modelData.id, tileArea, Qt.point(mouse.x, mouse.y));
                                        } else {
                                            popup.owner.launched(tile.modelData.id);
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
