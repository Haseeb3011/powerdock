// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.pipewire as PipeWire
import org.kde.taskmanager as TaskManager
import io.github.haseeb3011.powerdock

// The card of live window thumbnails above an app, or beside it on a side dock. Built from the same parts as
// Plasma's task manager: the Style's tooltip frame and item highlight, and
// KWin window streams shown through PipeWire.
KSvg.FrameSvgItem {
    id: preview

    required property var tasks       // the TasksModel
    property Item appItem: null       // DockItem whose windows are shown
    // What the card shows: kept after appItem goes, while it fades out.
    property Item shownItem: null
    property real maximumWidth: 800
    // Beside a dock on a side edge: the windows one under the other.
    property bool vertical: false
    property real maximumHeight: 600
    // The app the pointer is on, before its card opens: its player is looked up by then.
    property Item candidate: null
    // Also while the seek bar is held: the pointer may leave the card as it drags.
    readonly property bool hovered: cardHover.hovered || (seekLoader.item?.pressed ?? false)

    imagePath: "widgets/tooltip"

    // Window ids, only reassigned when the set changes, so that a title change
    // doesn't restart every video stream.
    property var windowIds: []
    // Bumped on every model change to re-read titles and states.
    property int revision: 0
    property string hoveredId: ""

    readonly property int gap: Kirigami.Units.smallSpacing
    readonly property int thumbHeight: Kirigami.Units.gridUnit * 7
    readonly property int naturalThumbWidth: Kirigami.Units.gridUnit * 11
    readonly property int minimumThumbWidth: Kirigami.Units.gridUnit * 6
    readonly property int titleHeight: Math.max(Kirigami.Units.iconSizes.smallMedium, Math.ceil(fontMetrics.height))
    readonly property int cellHeight: titleHeight + thumbHeight + gap * 3
    // The width of the card with its windows one under the other.
    readonly property real columnWidth: naturalThumbWidth + gap * 2 + margins.left + margins.right
    readonly property int thumbWidth: {
        if (vertical) {
            return naturalThumbWidth;
        }
        const n = Math.max(1, windowIds.length);
        const fit = Math.floor((maximumWidth - margins.left - margins.right - gap * (n - 1)) / n) - gap * 2;
        return Math.max(minimumThumbWidth, Math.min(naturalThumbWidth, fit));
    }

    // The music row (ADR-077): reserved by the dock window whenever the setting is on,
    // shown only for an app that has a player.
    readonly property bool mediaOn: DockSettings.showMediaControls
    readonly property int mediaButtonSize: Kirigami.Units.iconSizes.smallMedium + gap * 3
    readonly property int seekRowHeight: Math.max(Kirigami.Units.gridUnit, Kirigami.Units.iconSizes.small)
    // The seek bar's part of the music row, there only for a player that can seek.
    readonly property int seekSpace: mediaOn ? gap + seekRowHeight : 0
    readonly property int mediaRowHeight: mediaOn ? seekSpace + gap + Math.max(titleHeight, mediaButtonSize) : 0
    readonly property bool hasMedia: mediaOn && player.available && player.canPlayPause
    readonly property bool hasSeek: hasMedia && player.seekable

    // The app's sound, for the mute button (from Dock's SoundStreams; null without it).
    property var streams: null
    readonly property var sound: {
        if (!mediaOn || !streams || !shownItem) {
            return null;
        }
        streams.revision;
        return streams.stateFor(shownItem.appId, shownItem.appPid);
    }
    // Offered while it plays, while it is muted, and next to a paused player's buttons.
    readonly property bool hasSound: sound !== null && sound.present && (sound.sounding || sound.muted || hasMedia)
    readonly property bool hasRow: hasMedia || hasSound

    // The windows' own height: one row, or as many as there are and fit.
    readonly property real listHeight: {
        if (!vertical) {
            return cellHeight;
        }
        const n = Math.max(1, windowIds.length);
        const room = maximumHeight - margins.top - margins.bottom - Math.ceil(fontMetrics.height) - gap - mediaRowHeight;
        return Math.max(cellHeight, Math.min(n * cellHeight + (n - 1) * gap, room));
    }
    // Below the dock's edge: constant for a given font, theme and setting, and the
    // dock window reserves this height.
    implicitHeight: margins.top + Math.ceil(fontMetrics.height) + gap + listHeight + mediaRowHeight + margins.bottom
    height: implicitHeight - (!hasRow ? mediaRowHeight : hasSeek ? 0 : seekSpace)
    width: vertical ? columnWidth : Math.min(maximumWidth, windowList.contentWidth + margins.left + margins.right)

    visible: shownItem !== null && windowIds.length > 0
    // On its way out it takes no pointer: it is closed already.
    enabled: appItem !== null

    onAppItemChanged: {
        hoveredId = "";
        fade.stop();
        if (appItem) {
            // Swapped for another app's card while up, it stays solid.
            if (!visible) {
                opacity = 0;
            }
            windowIds = [];
            shownItem = appItem;
            refresh();
        }
        fade.to = appItem ? 1 : 0;
        fade.start();
    }
    onHoveredIdChanged: DockApp.highlightWindows(hoveredId ? [hoveredId] : [])
    Component.onDestruction: DockApp.highlightWindows([])

    function windowIndexes() {
        if (!shownItem || shownItem.index < 0 || shownItem.index >= tasks.count) {
            return [];
        }
        const top = tasks.makeModelIndex(shownItem.index);
        if (!tasks.data(top, TaskManager.AbstractTasksModel.IsGroupParent)) {
            return tasks.data(top, TaskManager.AbstractTasksModel.IsWindow) ? [top] : [];
        }
        const list = [];
        for (let c = 0; c < tasks.rowCount(top); ++c) {
            list.push(tasks.makeModelIndex(shownItem.index, c));
        }
        return list;
    }

    function idOf(modelIndex) {
        const ids = tasks.data(modelIndex, TaskManager.AbstractTasksModel.WinIdList);
        return ids && ids.length > 0 ? String(ids[0]) : "";
    }

    function refresh() {
        const ids = windowIndexes().map(idOf).filter(id => id !== "");
        if (JSON.stringify(ids) !== JSON.stringify(windowIds)) {
            windowIds = ids;
        }
        revision++;
    }

    function indexForId(id) {
        return windowIndexes().find(i => idOf(i) === id);
    }

    function activate(id) {
        const index = indexForId(id);
        if (index !== undefined) {
            tasks.requestActivate(index);
        }
    }

    function closeWindow(id) {
        const index = indexForId(id);
        if (index !== undefined) {
            tasks.requestClose(index);
        }
    }

    signal windowActivated()

    Connections {
        target: preview.tasks
        enabled: preview.shownItem !== null
        function onDataChanged() { Qt.callLater(preview.refresh); }
        function onRowsInserted() { Qt.callLater(preview.refresh); }
        function onRowsRemoved() { Qt.callLater(preview.refresh); }
        function onRowsMoved() { Qt.callLater(preview.refresh); }
        function onModelReset() { Qt.callLater(preview.refresh); }
    }

    MediaPlayer {
        id: player
        desktopId: preview.mediaOn ? (preview.shownItem ?? preview.candidate)?.appId ?? "" : ""
        pid: preview.mediaOn ? (preview.shownItem ?? preview.candidate)?.appPid ?? 0 : 0
    }

    FontMetrics {
        id: fontMetrics
        font: Kirigami.Theme.defaultFont
    }

    HoverHandler {
        id: cardHover
    }

    NumberAnimation {
        id: fade
        target: preview
        property: "opacity"
        duration: Kirigami.Units.shortDuration
        onFinished: {
            if (!preview.appItem) {
                preview.shownItem = null;
                preview.windowIds = [];
            }
        }
    }

    Text {
        id: header
        x: preview.margins.left + preview.gap
        y: preview.margins.top
        width: preview.width - x - preview.margins.right
        elide: Text.ElideRight
        text: preview.shownItem ? preview.shownItem.title : ""
        color: DockTheme.tooltipTextColor
        font: Kirigami.Theme.defaultFont
        opacity: 0.7
        renderType: Text.NativeRendering
    }

    ListView {
        id: windowList
        x: preview.margins.left
        y: header.y + Math.ceil(fontMetrics.height) + preview.gap
        width: preview.width - preview.margins.left - preview.margins.right
        height: preview.listHeight
        orientation: preview.vertical ? ListView.Vertical : ListView.Horizontal
        spacing: preview.gap
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        // Keep every thumbnail alive: recreating one restarts its stream.
        cacheBuffer: 100000
        model: preview.windowIds

        WheelHandler {
            // A plain mouse wheel scrolls sideways when there are many windows.
            enabled: !preview.vertical
            onWheel: event => {
                const max = Math.max(0, windowList.contentWidth - windowList.width);
                windowList.contentX = Math.max(0, Math.min(max, windowList.contentX - (event.angleDelta.y || event.angleDelta.x)));
            }
        }

        delegate: Item {
            id: cell
            required property string modelData

            readonly property var info: {
                preview.revision;
                const index = preview.indexForId(modelData);
                if (index === undefined) {
                    return { title: "", active: false, icon: "" };
                }
                return {
                    title: preview.tasks.data(index, Qt.DisplayRole) ?? "",
                    active: preview.tasks.data(index, TaskManager.AbstractTasksModel.IsActive) === true,
                    icon: preview.tasks.data(index, Qt.DecorationRole)
                };
            }

            width: preview.thumbWidth + preview.gap * 2
            height: preview.cellHeight

            HoverHandler {
                id: cellHover
                onHoveredChanged: {
                    if (hovered) {
                        preview.hoveredId = cell.modelData;
                    } else if (preview.hoveredId === cell.modelData) {
                        preview.hoveredId = "";
                    }
                }
            }

            KSvg.FrameSvgItem {
                anchors.fill: parent
                imagePath: "widgets/viewitem"
                prefix: cellHover.hovered ? "hover" : "selected"
                visible: cellHover.hovered || cell.info.active
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                onClicked: mouse => {
                    if (mouse.button === Qt.MiddleButton) {
                        preview.closeWindow(cell.modelData);
                    } else {
                        preview.activate(cell.modelData);
                        preview.windowActivated();
                    }
                }
            }

            Item {
                id: titleRow
                x: preview.gap
                y: preview.gap
                width: preview.thumbWidth
                height: preview.titleHeight

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - (closeButton.visible ? closeButton.width + preview.gap : 0)
                    elide: Text.ElideRight
                    text: cell.info.title
                    color: DockTheme.tooltipTextColor
                    font: Kirigami.Theme.smallFont
                    renderType: Text.NativeRendering
                }

                Kirigami.Icon {
                    id: closeButton
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: Kirigami.Units.iconSizes.small
                    height: width
                    visible: cellHover.hovered
                    source: "window-close"
                    active: closeArea.containsMouse

                    MouseArea {
                        id: closeArea
                        anchors.fill: parent
                        anchors.margins: -preview.gap
                        hoverEnabled: true
                        onClicked: preview.closeWindow(cell.modelData)
                    }
                }
            }

            Item {
                x: preview.gap
                y: titleRow.y + titleRow.height + preview.gap
                width: preview.thumbWidth
                height: preview.thumbHeight

                TaskManager.ScreencastingRequest {
                    id: screencast
                    uuid: cell.modelData
                }

                PipeWire.PipeWireSourceItem {
                    id: stream
                    anchors.fill: parent
                    nodeId: screencast.nodeId
                }

                // Until the first frame arrives, or if no stream is available.
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.iconSizes.huge
                    height: width
                    visible: !stream.ready
                    source: cell.info.icon
                }
            }
        }
    }

    // Brings Plasma's controls with it, so it is there only while a card shows it.
    Loader {
        id: seekLoader
        readonly property bool wanted: preview.hasSeek && preview.visible
        x: preview.margins.left + preview.gap
        y: windowList.y + preview.listHeight + preview.gap
        width: preview.width - preview.margins.left - preview.margins.right - preview.gap * 2
        height: preview.seekRowHeight
        onWantedChanged: {
            if (wanted) {
                setSource("SeekBar.qml", { player: player });
            } else {
                source = "";
            }
        }
    }

    // Previous, play/pause and next, centred under the windows; the app's mute button
    // apart at the right, or centred where there are no player buttons.
    Item {
        id: mediaRow
        visible: preview.hasRow
        x: preview.margins.left
        y: windowList.y + preview.listHeight + preview.gap + (preview.hasSeek ? preview.seekSpace : 0)
        width: preview.width - preview.margins.left - preview.margins.right
        height: preview.mediaRowHeight - preview.seekSpace - preview.gap

        // The Style's own item frame, as on the window thumbnails: solid on play/pause,
        // and under the pointer on the others.
        component MediaButton: Item {
            id: button

            property string icon
            property bool main: false
            signal clicked

            width: preview.mediaButtonSize
            height: width
            opacity: enabled ? 1 : 0.4

            KSvg.FrameSvgItem {
                anchors.fill: parent
                imagePath: "widgets/viewitem"
                prefix: button.main ? "selected" : "hover"
                visible: button.main || (buttonArea.containsMouse && button.enabled)
            }
            Kirigami.Icon {
                anchors.centerIn: parent
                width: Kirigami.Units.iconSizes.smallMedium
                height: width
                source: button.icon
                active: buttonArea.containsMouse && button.enabled
            }
            MouseArea {
                id: buttonArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: button.clicked()
            }
        }

        Row {
            anchors.centerIn: parent
            spacing: preview.gap

            Repeater {
                model: preview.hasMedia ? [
                    { icon: "media-skip-backward", enabled: player.canPrevious, action: "previous" },
                    { icon: player.playing ? "media-playback-pause" : "media-playback-start", enabled: player.canPlayPause, action: "playPause" },
                    { icon: "media-skip-forward", enabled: player.canNext, action: "next" }
                ] : []
                delegate: MediaButton {
                    required property var modelData
                    required property int index

                    icon: modelData.icon
                    main: index === 1
                    enabled: modelData.enabled
                    onClicked: player[modelData.action]()
                }
            }
        }

        // Muting the app is not one of the player's controls, so it keeps its distance,
        // and play/pause stays in the middle.
        MediaButton {
            visible: preview.hasSound
            x: preview.hasMedia ? parent.width - width : Math.round((parent.width - width) / 2)
            anchors.verticalCenter: parent.verticalCenter
            icon: preview.sound !== null && preview.sound.muted ? "audio-volume-muted" : "audio-volume-high"
            onClicked: preview.streams.toggleMute(preview.shownItem.appId, preview.shownItem.appPid)
        }
    }
}
