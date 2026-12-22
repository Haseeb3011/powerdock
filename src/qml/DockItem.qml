// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.taskmanager as TaskManager
import io.github.haseeb3011.powerdock

// One app in the dock: icon, running indicator, bounce, click handling.
DockTile {
    // Not `item`: inside a Loader that is the loader's own.
    id: tile

    required property int index
    required property var model

    required property var tasks     // the TasksModel

    // A new icon has no place until the dock has laid it out: it grows where
    // it belongs, and only then slides with the others (BUG-058).
    slides: placed && appear >= 1

    readonly property string title: model.AppName || model.display || ""
    readonly property bool isLauncher: model.IsLauncher === true
    readonly property bool isRunning: model.IsWindow === true
    readonly property string appId: model.AppId ?? ""
    readonly property int appPid: model.AppPid ?? 0
    readonly property int windowCount: model.IsGroupParent === true ? (model.ChildCount ?? 0) : (isRunning ? 1 : 0)
    readonly property bool canPreview: isRunning && windowCount > 0
    readonly property bool isActive: model.IsActive === true
    readonly property bool isStartup: model.IsStartup === true
    // Badges published over the Unity LauncherEntry D-Bus API.
    readonly property var badge: {
        LauncherBadges.revision;
        return LauncherBadges.entry(launcherUrl, model.AppId ?? "");
    }
    readonly property int badgeCount: badge.countVisible ? badge.count : 0
    readonly property bool progressVisible: badge.progressVisible === true
    readonly property real progressValue: Math.max(0, Math.min(1, badge.progress ?? 0))

    readonly property bool demandsAttention: model.IsDemandingAttention === true || badge.urgent === true
    readonly property bool isPinned: model.IsLauncher === true || model.HasLauncher === true
    readonly property url launcherUrl: model.LauncherUrlWithoutIcon ?? ""
    readonly property var icon: model.decoration
    readonly property alias pressed: mouseArea.pressed
    readonly property bool dragged: dock.dragRow === index || (dock.settling && String(launcherUrl) === dock.settleUrl)

    // 0 -> 1 when the item first appears; the dock opens up a gap for it.
    property real appear: dock.animationsEnabled ? 0 : 1
    NumberAnimation {
        id: grow
        target: tile
        property: "appear"
        to: 1
        duration: Kirigami.Units.longDuration
        easing.type: Easing.OutCubic
    }

    property bool replaced: false // a newer row shows this app now
    property bool placed: false // has had its first place in the dock
    property bool tookOver: false // stands where another row's icon stood
    function settle() {
        placed = true;
    }

    // Carry on where another row for the same app left off: full size, and at
    // the same point of its bounce (BUG-060).
    function takeOver(old) {
        tookOver = true;
        grow.stop();
        appear = 1;
        if (old.launching) {
            startLaunching();
        }
        if (old.bounce > 0) {
            bounce = old.bounce;
            if (launchBounce) {
                launchAnimation.restart();
            } else {
                land.restart();
            }
        }
    }

    // ---- Bounce --------------------------------------------------------------

    readonly property bool animationsEnabled: dock.animationsEnabled
    property bool launching: false
    property real bounce: 0 // 0..1, fraction of dock.bounceHeight

    readonly property bool launchBounce: animationsEnabled && DockSettings.bounceOnLaunch && (launching || isStartup)


    Timer {
        // Give up bouncing if the app never shows a window.
        id: launchTimeout
        interval: 10000
        onTriggered: tile.launching = false
    }

    // Finishes a bounce taken over from a row that has gone.
    NumberAnimation {
        id: land
        target: tile
        property: "bounce"
        to: 0
        duration: Kirigami.Units.longDuration * 1.4
        easing.type: Easing.InQuad
    }

    SequentialAnimation {
        id: launchAnimation
        running: tile.launchBounce
        loops: Animation.Infinite
        alwaysRunToEnd: true

        NumberAnimation {
            target: tile; property: "bounce"; to: 1
            duration: Kirigami.Units.longDuration * 1.4; easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: tile; property: "bounce"; to: 0
            duration: Kirigami.Units.longDuration * 1.4; easing.type: Easing.InQuad
        }
    }

    SequentialAnimation {
        id: attentionAnimation
        loops: 3
        alwaysRunToEnd: true

        NumberAnimation {
            target: tile; property: "bounce"; to: 1
            duration: Kirigami.Units.longDuration * 1.2; easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: tile; property: "bounce"; to: 0
            duration: Kirigami.Units.longDuration * 1.2; easing.type: Easing.InQuad
        }
    }

    function bounceForAttention() {
        if (animationsEnabled && DockSettings.bounceOnAttention && !launchAnimation.running && !attentionAnimation.running) {
            attentionAnimation.start();
        }
    }

    onDemandsAttentionChanged: {
        if (demandsAttention) {
            dock.revealForAttention();
            bounceForAttention();
        }
    }

    Timer {
        // Keep nudging every few seconds until the app gets attention.
        interval: 5000
        repeat: true
        running: tile.demandsAttention
        onTriggered: tile.bounceForAttention()
    }

    // ---- Visuals -------------------------------------------------------------

    Kirigami.Icon {
        id: icon

        // Rendered at the largest zoomed size while zooming, at rest size otherwise.
        readonly property int renderSize: dock.hiResIcons ? dock.zoomedIconSize : dock.iconSize

        width: renderSize
        height: renderSize
        x: tile.iconX(renderSize)
        y: tile.iconY(renderSize)

        source: tile.model.decoration
        roundToIconSize: false
        animated: false
        smooth: true

        transformOrigin: tile.iconOrigin
        scale: tile.side * tile.appear / renderSize
        visible: !tile.dragged
        transform: Translate {
            x: tile.awayX(tile.lift)
            y: tile.awayY(tile.lift)
        }

        opacity: mouseArea.pressed ? 0.7 : 1

        // Unread count, top-right of the icon. Inside the icon, so it zooms with it. Made
        // only while there is one.
        Loader {
            readonly property real size: Math.round(icon.renderSize * 0.36)

            active: tile.badgeCount > 0
            anchors {
                top: parent.top
                right: parent.right
                topMargin: -size * 0.15
                rightMargin: -size * 0.15
            }

            sourceComponent: Rectangle {
                readonly property real size: Math.round(icon.renderSize * 0.36)

                implicitHeight: size
                implicitWidth: Math.max(size, badgeText.implicitWidth + size * 0.5)
                radius: size / 2
                color: DockTheme.negativeTextColor

                Text {
                    id: badgeText
                    anchors.centerIn: parent
                    text: tile.badgeCount > 99 ? "99+" : tile.badgeCount
                    color: "white"
                    font.pixelSize: Math.round(parent.size * 0.62)
                    font.bold: true
                }
            }
        }
    }

    IconAhead {
        like: icon
        size: dock.zoomedIconSize
        idle: !dock.hiResIcons
    }

    // How far the bounce and the ripple have the icon off its place just now.
    readonly property real lift: bounce * dock.bounceHeight + (dock.impactClock < 0 ? 0 : dock.impactLift(slotStart + slotLength / 2))

    // Progress, e.g. a download: the Plasma Style's own bar, as Plasma's progress
    // bars draw it, at the foot of the zoomed icon. Made only while there is one.
    Loader {
        active: tile.progressVisible && !tile.dragged

        sourceComponent: Item {
            // Not scaled with the icon: the style's frames are drawn at their own size.
            x: Math.round(tile.iconX(tile.side) + (tile.side - width) / 2)
            y: Math.round(tile.iconY(tile.side) + tile.side * tile.appear - height - dock.iconSize * 0.06 * tile.zoom)
            width: Math.round(tile.side * tile.appear * 0.8)
            height: dock.progressBarHeight
            transform: Translate {
                x: tile.awayX(tile.lift)
                y: tile.awayY(tile.lift)
            }

            KSvg.FrameSvgItem {
                anchors.fill: parent
                imagePath: "widgets/bar_meter_horizontal"
                prefix: "bar-inactive"
            }
            KSvg.FrameSvgItem {
                id: fill
                imagePath: "widgets/bar_meter_horizontal"
                prefix: "bar-active"
                width: Math.round(parent.width * progressValue) // not `progress`: a Loader has one too
                height: parent.height
                // Like Plasma's: too short to draw its ends, it is not drawn.
                visible: width >= fixedMargins.left + fixedMargins.right
            }
        }
    }

    // Rest-size, rest-position stand-in for the icon. Plasma reads this item's
    // geometry as the target of the Magic Lamp minimise animation. It is put in its
    // place when it is published (publishGeometry): nothing else looks at it.
    Item {
        id: minimizeTarget
        width: dock.iconSize
        height: dock.iconSize
    }

    // One dot per window, at most three, between the icon and the screen edge.
    Loader {
        active: DockSettings.showIndicators && tile.isRunning

        sourceComponent: Grid {
            id: indicator
            readonly property int size: Math.max(4, Math.round(dock.iconSize / 12))
            readonly property real inSpace: (dock.indicatorSpace - size) / 2

            rows: dock.vertical ? 3 : 1
            columns: dock.vertical ? 1 : 3
            spacing: Math.max(2, Math.round(size * 0.6))
            x: !dock.vertical ? Math.round((tile.width - width) / 2)
               : dock.onRight ? tile.side + inSpace : tile.width - tile.side - size - inSpace
            y: dock.vertical ? Math.round((tile.height - height) / 2) : tile.side + inSpace

            Repeater {
                model: Math.min(Math.max(tile.windowCount, 1), 3)
                delegate: Rectangle {
                    width: indicator.size
                    height: indicator.size
                    radius: indicator.size / 2
                    color: tile.isActive ? DockTheme.highlightColor : DockTheme.textColor
                    opacity: tile.isActive ? 1 : 0.75
                }
            }
        }
    }

    // ---- Input ---------------------------------------------------------------

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        preventStealing: true

        property point pressPos
        property bool dragStarted: false

        onPressed: mouse => {
            tile.dock.dismissPreview();
            pressPos = Qt.point(mouse.x, mouse.y);
            dragStarted = false;
        }

        onPositionChanged: mouse => {
            if (!(pressedButtons & Qt.LeftButton)) {
                return;
            }
            const scenePos = mapToItem(null, mouse.x, mouse.y);
            if (!dragStarted) {
                const dx = mouse.x - pressPos.x;
                const dy = mouse.y - pressPos.y;
                if (Math.sqrt(dx * dx + dy * dy) < Qt.styleHints.startDragDistance) {
                    return;
                }
                dragStarted = true;
                tile.dock.beginDrag(tile.index, scenePos);
            }
            tile.dock.moveDrag(scenePos);
        }

        onReleased: mouse => {
            if (dragStarted) {
                tile.dock.endDrag(mapToItem(null, mouse.x, mouse.y));
            }
        }

        onCanceled: {
            if (dragStarted) {
                tile.dock.cancelDrag();
            }
            dragStarted = false;
        }

        onClicked: mouse => {
            if (dragStarted) {
                dragStarted = false;
                return;
            }
            const idx = tile.tasks.makeModelIndex(tile.index);
            if (mouse.button === Qt.RightButton) {
                DockMenus.showTaskMenu(tile.tasks, tile.index, tile);
                return;
            }
            tile.dock.closeLauncher();
            if (mouse.button === Qt.MiddleButton) {
                tile.tasks.requestNewInstance(idx);
                tile.startLaunching();
                return;
            }
            if (tile.dock.activate(tile.index)) {
                tile.startLaunching();
            }
        }
    }

    // Bounce until the app's first window appears. (A new window of an app that
    // is already running shows up as its own startup entry, which bounces itself.)
    function startLaunching() {
        if (!isRunning) {
            launching = true;
            launchTimeout.restart();
        }
    }

    // ---- Magic Lamp target ---------------------------------------------------

    function publishGeometry() {
        if (!isRunning) {
            return;
        }
        // Where a minimised window flies: the icon's place with the dock shown, whatever the
        // dock is doing now (the backend reads this item's own place when it is published,
        // not the rectangle it is given, so a republish while the dock is hidden must not
        // pick up the slide).
        minimizeTarget.x = iconX(dock.iconSize) + (dock.vertical ? (dock.onRight ? -dock.hideOffset : dock.hideOffset) : 0);
        minimizeTarget.y = iconY(dock.iconSize) - (dock.vertical ? 0 : dock.hideOffset);
        const pos = minimizeTarget.mapToGlobal(0, 0);
        tasks.requestPublishDelegateGeometry(tasks.makeModelIndex(index),
                                             Qt.rect(pos.x, pos.y, minimizeTarget.width, minimizeTarget.height),
                                             minimizeTarget);
    }

    Timer {
        id: publishTimer
        interval: 250
        // Never published mid-zoom. When it is, the timer starts again once the
        // zoom has settled (not by polling).
        onTriggered: if (tile.dock.zoomAmount === 0) tile.publishGeometry()
    }

    readonly property bool restingShown: dock.zoomAmount === 0
    onRestingShownChanged: if (restingShown) publishTimer.restart()
    // The row is centred: an icon's place on the screen moves when others come or go.
    readonly property real rowStart: dock.contentStart
    // (While the dock is zoomed every icon moves in every frame: it waits for the end.)
    onRowStartChanged: if (restingShown) publishTimer.restart()
    onSlotStartChanged: if (restingShown) publishTimer.restart()
    onIsRunningChanged: {
        if (isRunning) {
            launching = false;
        }
        publishTimer.restart();
    }
    Component.onCompleted: {
        publishTimer.restart();
        if (appear < 1) {
            grow.start();
        }
        Qt.callLater(tile.settle);
    }
}
