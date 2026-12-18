// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PlasmaComponents
import io.github.haseeb3011.powerdock

import "FavoriteLayout.js" as FavoriteLayout

// A folder of favorites, opened: a Plasma popup that grows out of its tile. It
// is a window of its own, so that the compositor blurs what is behind it just
// as for Plasma's popups. This item, in the launcher, places it and closes it
// on a click beside it.
Item {
    id: popup

    required property var owner // FavoritesGrid

    readonly property bool wanted: owner.openFolder >= 0 && !!owner.panel && !owner.drag?.left
    readonly property alias popupVisible: window.visible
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
    // This item's own place on the screen, for the window.
    property point base

    // The popup's frame, in this item: around the folder, never out of the panel.
    readonly property real edge: Kirigami.Units.largeSpacing
    readonly property real cardWidth: columns * owner.cellWidth + barSpace + edge * 2
                                      + frame.margins.left + frame.margins.right
    // The tiles leave room under their names, so no padding below them.
    readonly property real cardHeight: nameField.height + shownRows * owner.cellHeight + edge
                                       + frame.margins.top + frame.margins.bottom
    readonly property real cardX: Math.round(Math.max(edge, Math.min(width - cardWidth - edge, anchorPoint.x - cardWidth / 2)))
    readonly property real cardY: Math.round(Math.max(edge, Math.min(height - cardHeight - edge, anchorPoint.y - cardHeight / 2)))

    anchors.fill: parent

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
        base = mapToGlobal(0, 0);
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
        const at = item.mapToGlobal(point.x, point.y);
        const onCard = card.mapFromGlobal(at);
        const slack = Kirigami.Units.gridUnit;
        if (onCard.x < -slack || onCard.y < -slack || onCard.x > card.width + slack || onCard.y > card.height + slack) {
            return -1;
        }
        const inArea = area.mapFromGlobal(at);
        const column = Math.max(0, Math.min(columns - 1, Math.floor(inArea.x / owner.cellWidth)));
        const row = Math.max(0, Math.floor((inArea.y + area.contentY) / owner.cellHeight));
        const after = inArea.x / owner.cellWidth - column >= 0.5 ? 1 : 0;
        return Math.min(count, row * columns + column + after);
    }

    // The keys, when the popup has the keyboard.
    function handleKey(event) {
        switch (event.key) {
        case Qt.Key_Escape:
            owner.openFolder = -1;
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
            activate();
            break;
        default:
            // Anything else typed goes to the search. Not Backspace and the like,
            // whose text is a control character.
            if (event.text.trim() === "" || event.text.charCodeAt(0) < 32 || event.text.charCodeAt(0) === 127 || event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) {
                return;
            }
            owner.typed(event.text);
        }
        event.accepted = true;
    }

    onShownChanged: window.scheduleEffectsUpdate()

    onWantedChanged: {
        if (wanted) {
            take();
            if (shown === 0) {
                currentIndex = -1;
                area.contentY = 0;
                keys.forceActiveFocus();
            }
            place();
        } else if (!owner.drag) {
            owner.nameFieldLeft();
        }
        animation.stop();
        move.from = shown;
        move.to = wanted ? 1 : 0;
        // Plasma's animation speed; "instant" makes both 0.
        move.duration = (wanted ? 200 : 150) * Kirigami.Units.longDuration / 200;
        // It settles out of its tile and speeds back into it, as the launcher does.
        move.easing.type = wanted ? Easing.BezierSpline : Easing.InCubic;
        settle.duration = wanted ? 0 : 50;
        animation.start();
    }

    Connections {
        target: popup.owner
        function onPanelChanged() {
            popup.take();
        }
    }

    SequentialAnimation {
        id: animation

        NumberAnimation {
            id: move
            target: popup
            property: "shown"
            easing.bezierCurve: [0.2, 0.8, 0.2, 1, 1, 1]
        }
        // Closed, the window stays a moment with nothing in it, so that its blur
        // is gone before it is: KWin fades a closed popup out as it last looked,
        // which left a blurred patch over the folder's tile (BUG-053).
        PauseAnimation {
            id: settle
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: popup.wanted
        hoverEnabled: true
        acceptedButtons: Qt.AllButtons
        onClicked: popup.owner.openFolder = -1
        onWheel: {}
    }

    PopupWindow {
        id: window

        transientParent: popup.Window.window
        // Shrinking away, it lets clicks through to the panel: they are meant
        // for what is there, not for an app in the popup on its way out (BUG-054).
        flags: popup.wanted || popup.owner.drag ? Qt.Popup | Qt.FramelessWindowHint
                                                : Qt.Popup | Qt.FramelessWindowHint | Qt.WindowTransparentForInput
        // Stays while something dragged out of it is still held.
        visible: popup.wanted || popup.shown > 0 || animation.running || (popup.owner.drag?.folder ?? -1) >= 0
        // The frame and, around it, room for the style's shadow.
        x: popup.base.x + popup.cardX - shadow.margins.left
        y: popup.base.y + popup.cardY - shadow.margins.top
        width: popup.cardWidth + shadow.margins.left + shadow.margins.right
        height: popup.cardHeight + shadow.margins.top + shadow.margins.bottom
        blurItems: popup.shown > 0 ? [frame] : []

        // The compositor closed it (a click elsewhere): no animation left to run.
        onVisibleChanged: {
            if (!visible && popup.wanted) {
                popup.snap();
                popup.owner.openFolder = -1;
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

            // The shadow's margins take clicks beside the popup too.
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onClicked: popup.owner.openFolder = -1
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

                PlasmaComponents.TextField {
                    id: nameField
                    // Drawn once and then scaled, while the popup grows (BUG-052).
                    layer.enabled: popup.shown < 1
                    layer.smooth: true
                    x: frame.margins.left + popup.edge
                    y: frame.margins.top + popup.edge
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
                    onAccepted: keys.forceActiveFocus()
                    Keys.onEscapePressed: keys.forceActiveFocus()

                    // Plain text until it is being renamed: only then the field's frame.
                    Binding {
                        target: nameField.background
                        property: "opacity"
                        value: nameField.activeFocus ? 1 : 0
                    }
                }

                Flickable {
                    id: area
                    layer.enabled: popup.shown < 1
                    layer.smooth: true
                    x: frame.margins.left + popup.edge
                    y: nameField.y + nameField.height
                    width: popup.columns * popup.owner.cellWidth + popup.barSpace
                    height: popup.shownRows * popup.owner.cellHeight
                    clip: true
                    contentHeight: tiles.implicitHeight
                    boundsBehavior: Flickable.StopAtBounds
                    interactive: contentHeight > height && !popup.owner.drag
                    QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {
                        id: bar
                        leftInset: 0
                        rightInset: 0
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
                                highlighted: popup.owner.drag ? false : popup.currentIndex >= 0 ? popup.currentIndex === index : hovered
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

                // Nothing in a closing popup starts: a press may reach it in the
                // frame before its input is let through (BUG-054). Disabling
                // the tiles instead would grey them as they leave (BUG-064).
                MouseArea {
                    anchors.fill: area
                    visible: !popup.wanted && !popup.owner.drag
                    hoverEnabled: true
                    acceptedButtons: Qt.AllButtons
                    onWheel: {}
                }
            }

            // Something being dragged within the folder.
            Kirigami.Icon {
                readonly property var drag: popup.owner.drag
                readonly property point at: drag ? keys.mapFromGlobal(popup.owner.mapToGlobal(drag.x, drag.y))
                                                 : Qt.point(0, 0)

                visible: !!drag && drag.folder >= 0 && !drag.left
                x: at.x - width / 2
                y: at.y - height / 2
                width: Kirigami.Units.iconSizes.large
                height: width
                source: drag ? popup.owner.favorites[drag.key]?.icon ?? "folder" : ""
                opacity: 0.85
            }
        }
    }
}
