// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.taskmanager as TaskManager
import io.github.haseeb3011.powerdock

import "Magnifier.js" as Magnifier

// The dock on one screen.
DockWindow {
    id: root

    // Main.qml: the launcher and everything else there is only one of.
    required property QtObject app

    // ---- Metrics -----------------------------------------------------------

    readonly property int iconSize: DockSettings.iconSize
    readonly property real maxZoom: DockSettings.magnification ? Math.max(1, DockSettings.maxZoom) : 1
    readonly property int spacing: Math.round(iconSize * DockSettings.iconSpacing / 100)
    readonly property int slotSize: iconSize + spacing
    // The line's own room on top of the icons' spacing: it doesn't widen with it.
    readonly property int separatorSlotSize: Math.max(2, Math.min(spacing, Math.round(iconSize * 0.12))) * 2 + 1
    readonly property int indicatorSpace: Math.max(5, Math.round(iconSize / 8))
    readonly property int floatingGap: DockSettings.floatingGap
    readonly property int bounceHeight: Math.round(iconSize * 0.5)
    readonly property int labelSpace: hoverLabel.implicitHeight + Kirigami.Units.smallSpacing
    // Room above zoomed icons for the label or the window preview card.
    readonly property int popupSpace: DockSettings.showPreviews
                                      ? Math.max(labelSpace, windowPreview.implicitHeight + Kirigami.Units.smallSpacing)
                                      : labelSpace
    // Set to "instant", Kirigami still reports 1 ms, never 0 (BUG-065).
    readonly property bool animationsEnabled: Kirigami.Units.longDuration > 1
    readonly property int revealStrip: 2

    // Bottom of a resting icon, in window coordinates. Icons grow upwards from here.
    readonly property real baselineY: background.y + background.margins.top + iconSize

    height: Math.ceil(floatingGap + background.margins.bottom + indicatorSpace
                      + iconSize * maxZoom + bounceHeight + popupSpace + Kirigami.Units.smallSpacing)

    title: "PowerDock"
    blurItems: [background, hoverLabel, removeLabel, windowPreview]
    inputRect: Qt.rect(hoverZone.x, hoverZone.y, hoverZone.width, hoverZone.height)
    // The open preview card, plus the strip between it and the icons.
    popupRect: previewControl.open ? Qt.rect(windowPreview.x, windowPreview.y, windowPreview.width,
                                             previewBridge.y + previewBridge.height - windowPreview.y)
                                   : Qt.rect(0, 0, 0, 0)

    // ---- Slots: the things laid out along the dock ---------------------------

    // Bumped whenever delegates come and go, so bindings that look at them re-run.
    property int itemsRevision: 0

    // Row after which the pinned/running separator sits, or -1 for none.
    readonly property int separatorAfter: {
        itemsRevision;
        let lastPinned = -1;
        let hasUnpinned = false;
        for (let i = 0; i < tasksRepeater.count; ++i) {
            const it = tasksRepeater.itemAt(i);
            if (!it) {
                continue;
            }
            if (it.isPinned) {
                lastPinned = i;
            } else {
                hasUnpinned = true;
            }
        }
        hasUnpinned = hasUnpinned || recentModel.count > 0;
        return lastPinned >= 0 && hasUnpinned ? lastPinned : -1;
    }

    // The room a departed icon leaves. It closes over time, so the background,
    // the separators and every icon after it move as one (BUG-059).
    property int gapRow: -1
    property real gapWidth: 0
    NumberAnimation {
        id: closeGap
        target: root
        property: "gapWidth"
        to: 0
        duration: Kirigami.Units.longDuration
        easing.type: Easing.OutCubic
    }
    function leaveGap(row, width) {
        if (animationsEnabled && width > 0) {
            closeGap.stop();
            gapRow = row;
            gapWidth += width;
            closeGap.start();
        }
    }
    function fillGap(width) {
        if (gapWidth > 0) {
            closeGap.stop();
            gapWidth = Math.max(0, gapWidth - width);
            if (gapWidth > 0) {
                closeGap.start();
            }
        }
    }
    // The line between pinned and running apps goes with the last running one.
    property int lastSeparatorAfter: -1
    property double separatorGone: 0
    onSeparatorAfterChanged: {
        if (separatorAfter < 0 && lastSeparatorAfter >= 0) {
            leaveGap(lastSeparatorAfter + 1, separatorSlotSize);
            separatorGone = Date.now();
        } else if (separatorAfter >= 0 && lastSeparatorAfter < 0 && Date.now() - separatorGone < 100) {
            fillGap(separatorSlotSize); // it was only a row being swapped
        }
        lastSeparatorAfter = separatorAfter;
    }

    // ---- Recent apps -----------------------------------------------------------

    // Apps that were open and are not pinned. One list for all docks
    // (DockSettings.recentApps, the latest first); a dock shows those it has no icon for.
    readonly property int recentLimit: 3

    ListModel {
        id: recentModel
    }

    function rememberRecent(launcherUrl) {
        const url = String(launcherUrl);
        if (!DockSettings.showRecentApps || !url.startsWith("applications:")) {
            return;
        }
        const list = [url].concat(Array.from(DockSettings.recentApps).filter(u => u !== url)).slice(0, 10);
        if (JSON.stringify(list) !== JSON.stringify(Array.from(DockSettings.recentApps))) {
            DockSettings.recentApps = list;
            DockSettings.save();
        }
    }

    function forgetRecent(url) {
        DockSettings.recentApps = Array.from(DockSettings.recentApps).filter(u => u !== url);
        DockSettings.save();
    }

    // Changes the model only where it differs, so an icon that stays is not made again.
    function syncRecent() {
        const here = new Set(Array.from(DockSettings.launchers).map(launcherBaseName));
        for (let i = 0; i < tasksRepeater.count; ++i) {
            const it = tasksRepeater.itemAt(i);
            if (it && !it.replaced) {
                here.add(launcherBaseName(it.launcherUrl));
                if (it.appId) {
                    here.add(it.appId.endsWith(".desktop") ? it.appId : it.appId + ".desktop");
                }
            }
        }
        for (let i = 0; everywhere.item && i < everywhere.item.apps.count; ++i) {
            const app = everywhere.item.apps.objectAt(i);
            if (app) {
                here.add(launcherBaseName(app.url));
            }
        }
        const wanted = [];
        for (const url of DockSettings.showRecentApps ? Array.from(DockSettings.recentApps) : []) {
            const info = here.has(launcherBaseName(url)) ? {} : DockApp.appInfo(url);
            if (info.storageId && wanted.length < recentLimit) {
                wanted.push({ url: url, storageId: info.storageId, name: info.name, icon: info.icon });
            }
        }
        for (let i = recentModel.count - 1; i >= 0; --i) {
            if (!wanted.some(w => w.url === recentModel.get(i).url)) {
                recentModel.remove(i);
            }
        }
        wanted.forEach((entry, i) => {
            let at = i;
            while (at < recentModel.count && recentModel.get(at).url !== entry.url) {
                ++at;
            }
            if (at >= recentModel.count) {
                recentModel.insert(i, entry);
            } else if (at !== i) {
                pulseLayoutAnimation();
                recentModel.move(at, i, 1);
            }
        });
    }
    onItemsRevisionChanged: Qt.callLater(syncRecent)

    // A dock that shows only its desktop's, screen's or activity's apps has no icon for
    // apps open elsewhere. They are not closed: a second list, of every window, says so.
    Loader {
        id: everywhere
        active: DockSettings.showRecentApps && (DockSettings.currentDesktopOnly || DockSettings.screenAppsOnly
                                                || activityInfo.numberOfRunningActivities > 1)
        onItemChanged: Qt.callLater(root.syncRecent)
        sourceComponent: Item {
            readonly property alias apps: windows
            Instantiator {
                id: windows
                model: TaskManager.TasksModel {
                    groupMode: TaskManager.TasksModel.GroupDisabled
                    filterByVirtualDesktop: false
                    filterByScreen: false
                    filterByActivity: false
                }
                delegate: QtObject {
                    required property var model
                    property string url
                    Component.onCompleted: url = String(model.LauncherUrlWithoutIcon ?? "")
                }
                onObjectAdded: Qt.callLater(root.syncRecent)
                onObjectRemoved: (index, app) => {
                    if (!DockSettings.launchers.some(u => root.launcherBaseName(u) === root.launcherBaseName(app.url))) {
                        root.rememberRecent(app.url); // closed out of this dock's sight
                    }
                    Qt.callLater(root.syncRecent);
                }
            }
        }
    }
    Connections {
        target: DockSettings
        function onRecentAppsChanged() {
            Qt.callLater(root.syncRecent);
        }
        function onShowRecentAppsChanged() {
            Qt.callLater(root.syncRecent);
        }
        function onLaunchersChanged() {
            Qt.callLater(root.syncRecent);
        }
    }
    Connections {
        target: DockMenus
        function onKeepRecentRequested(url) {
            if (DockMenus.window === root) {
                tasksModel.requestAddLauncher(url);
                tasksModel.syncLaunchers();
            }
        }
        function onForgetRecentRequested(url) {
            if (DockMenus.window === root) {
                root.forgetRecent(url);
            }
        }
    }

    // The room a recent app leaves, closing like a task's (above).
    property int recentGapRow: 0
    property real recentGapWidth: 0
    NumberAnimation {
        id: closeRecentGap
        target: root
        property: "recentGapWidth"
        to: 0
        duration: Kirigami.Units.longDuration
        easing.type: Easing.OutCubic
    }
    function leaveRecentGap(row, width) {
        if (animationsEnabled && width > 0) {
            closeRecentGap.stop();
            recentGapRow = row;
            recentGapWidth += width;
            closeRecentGap.start();
        }
    }

    // The task model gives an app a new row when it starts, when its window opens
    // and when it quits. The new icon takes over from the old one (BUG-060).
    property var departed: ({})
    function replaceRow(item, index) {
        const url = String(item.launcherUrl);
        if (!url) {
            return;
        }
        // The new row can come first: the old one is a launcher or a startup.
        for (let i = 0; i < tasksRepeater.count; ++i) {
            const old = tasksRepeater.itemAt(i);
            if (i !== index && old && !old.replaced && String(old.launcherUrl) === url
                    && !old.isRunning && (!old.isStartup || item.isRunning)) {
                old.replaced = true;
                item.takeOver(old);
                return;
            }
        }
        // Or it was a recent app that has been opened.
        for (let i = 0; (item.isStartup || item.isRunning) && i < recentRepeater.count; ++i) {
            const old = recentRepeater.itemAt(i);
            if (old && !old.replaced && old.url === url) {
                old.replaced = true;
                item.takeOver(old);
                return;
            }
        }
        // Or the old one has just gone.
        const gone = departed[url];
        if (gone && Date.now() - gone.at < 100) {
            delete departed[url];
            item.takeOver(gone);
            fillGap(gone.width);
        }
    }

    readonly property var slots: {
        itemsRevision;
        const list = [];
        const gap = gapWidth > 0 ? Math.min(gapRow, tasksRepeater.count) : -1;
        // The line after the pinned apps opens with the first running app.
        let separatorGrow = 0;
        for (let i = separatorAfter + 1; separatorAfter >= 0 && i < tasksRepeater.count; ++i) {
            const it = tasksRepeater.itemAt(i);
            if (it && !it.isPinned) {
                separatorGrow = Math.max(separatorGrow, it.appear);
            }
        }
        for (let i = 0; separatorAfter >= 0 && i < recentRepeater.count; ++i) {
            const it = recentRepeater.itemAt(i);
            if (it) {
                separatorGrow = Math.max(separatorGrow, it.appear);
            }
        }
        const taskSlot = [];
        const recentSlot = [];
        const separatorSlots = [];
        let trashSlot = -1;
        let launcherSlot = -1;
        if (DockSettings.showLauncher) {
            launcherSlot = list.length;
            list.push({ type: "launcher", width: slotSize, zoomable: true });
        }
        for (let i = 0; i < tasksRepeater.count; ++i) {
            const it = tasksRepeater.itemAt(i);
            if (i === gap) {
                list.push({ type: "gap", width: gapWidth, zoomable: false });
            }
            taskSlot.push(list.length);
            list.push({ type: "task", row: i, width: slotSize * (it ? it.appear : 1) * (i === dragRow ? 1 - dragClose : 1), zoomable: true });
            if (i === separatorAfter) {
                separatorSlots.push(list.length);
                list.push({ type: "separator", width: separatorSlotSize * separatorGrow, zoomable: false });
            }
        }
        if (gap === tasksRepeater.count) {
            list.push({ type: "gap", width: gapWidth, zoomable: false });
        }
        const recentGap = recentGapWidth > 0 ? Math.min(recentGapRow, recentRepeater.count) : -1;
        for (let i = 0; i < recentRepeater.count; ++i) {
            const it = recentRepeater.itemAt(i);
            if (i === recentGap) {
                list.push({ type: "gap", width: recentGapWidth, zoomable: false });
            }
            recentSlot.push(list.length);
            list.push({ type: "recent", row: i, width: it && it.replaced ? 0 : slotSize * (it ? it.appear : 1), zoomable: true });
        }
        if (recentGap === recentRepeater.count) {
            list.push({ type: "gap", width: recentGapWidth, zoomable: false });
        }
        if (DockSettings.showTrash) {
            if (list.length > 0) {
                separatorSlots.push(list.length);
                list.push({ type: "separator", width: separatorSlotSize, zoomable: false });
            }
            trashSlot = list.length;
            list.push({ type: "trash", width: slotSize, zoomable: true });
        }
        return { list: list, taskSlot: taskSlot, recentSlot: recentSlot, separatorSlots: separatorSlots, trashSlot: trashSlot, launcherSlot: launcherSlot };
    }

    // ---- Magnification state ----------------------------------------------

    // The Plasma Style's progress bar height, as Plasma's own progress bars take it.
    KSvg.Svg {
        id: barSvg
        imagePath: "widgets/bar_meter_horizontal"
    }
    readonly property real progressBarHeight: Math.max(4, barSvg.hasElement("hint-bar-size") ? barSvg.elementSize("hint-bar-size").height : 0)

    // Pointer position along the dock in rest coordinates (0 = left edge of the first slot).
    property real pointerX: 0
    readonly property bool previewHovered: windowPreview.hovered || bridgeHover.hovered
    // While the pointer is on the preview card the icons stay as they were, zoomed.
    // An icon dragged off the dock lets it rest, though the window still has the pointer.
    readonly property bool pointerInside: !dragOutside && (hoverHandler.hovered || previewHovered
                                                           || dropArea.containsDrag || dragActive)
    property real zoomAmount: pointerInside ? 1 : 0
    // Where the resting row starts: it is centred, so it moves as apps come and go.
    readonly property real contentX: content.x
    Behavior on zoomAmount {
        NumberAnimation {
            duration: Kirigami.Units.longDuration
            easing.type: Easing.OutCubic
        }
    }

    // Render icons at their largest size while zooming so they stay sharp, and
    // at their exact rest size otherwise.
    readonly property bool hiResIcons: pointerInside || zoomAmount > 0 || dragActive

    readonly property var dockLayout: Magnifier.layout(slots.list.map(s => s.width), pointerX,
                                                       DockSettings.zoomRange * slotSize, maxZoom, zoomAmount,
                                                       slots.list.map(s => s.zoomable))

    readonly property int hoveredSlot: pointerInside ? Magnifier.slotAt(dockLayout, pointerX) : -1
    readonly property int hoveredIndex: hoveredSlot >= 0 && slots.list[hoveredSlot].type === "task"
                                        ? slots.list[hoveredSlot].row : -1
    readonly property bool trashHovered: hoveredSlot >= 0 && hoveredSlot === slots.trashSlot
    readonly property Item hoveredItem: {
        itemsRevision; // another item can take the same place
        return hoveredIndex >= 0 ? tasksRepeater.itemAt(hoveredIndex)
             : hoveredSlot >= 0 && slots.list[hoveredSlot].type === "recent" ? recentRepeater.itemAt(slots.list[hoveredSlot].row)
             : trashHovered ? trashLoader.item
             : hoveredSlot >= 0 && hoveredSlot === slots.launcherSlot ? launcherLoader.item : null;
    }

    // Slide items into place when they are reordered (but not while zooming).
    property bool animateLayout: false
    function pulseLayoutAnimation() {
        if (animationsEnabled) {
            animateLayout = true;
            animateLayoutTimer.restart();
        }
    }
    Timer {
        id: animateLayoutTimer
        interval: Kirigami.Units.longDuration + 50
        onTriggered: root.animateLayout = false
    }

    // ---- Visibility: always visible, auto-hide, dodge windows ---------------

    // Values of DockSettings.hideMode (see powerdocksettings.kcfg).
    readonly property int hideModeAlwaysVisible: 0
    readonly property int hideModeAutoHide: 1
    readonly property int hideModeDodgeWindows: 2
    readonly property int hideModeDodgeActive: 3

    // The launcher is on this dock's screen.
    readonly property bool launcherOpen: app.launcherOpen && app.launcherWindow.screenName === screenName

    // Something on screen keeps the dock out (its menu, the launcher).
    property int visibilityLocks: (DockMenus.open && DockMenus.window === root) || launcherOpen ? 1 : 0

    // The launcher leaves the dock in view and in reach, until it is gone.
    overlay: app.launcherWindow !== null && app.launcherWindow.dockOnTop && app.launcherWindow.screenName === screenName

    // Something was opened from the dock: the launcher, on whichever screen, is
    // in its way. A click here does not take the focus from it, so say so.
    function closeLauncher() {
        if (app.launcherOpen) {
            app.launcherWindow.close();
        }
    }

    Connections {
        target: DockMenus
        // An entry of this dock's own menus (the launcher's menus are its own).
        function onActionTriggered() {
            if (DockMenus.window === root) {
                root.closeLauncher();
            }
        }
    }

    // The middle of the launcher button on the screen, or -1 without one.
    function launcherButtonX() {
        const button = launcherLoader.item;
        return button ? button.mapToItem(null, button.width / 2, 0).x : -1;
    }

    // Height of the resting dock and the gap below it.
    readonly property real restHeight: floatingGap + background.height

    property bool windowsOverlap: false
    property bool activeWindowOverlap: false

    readonly property bool pointerWantsShown: hoverHandler.hovered || previewControl.open || dropArea.containsDrag || dragActive

    readonly property bool wantsHidden: {
        if (hoverHandler.hovered || previewControl.open || dropArea.containsDrag || dragActive || visibilityLocks > 0 || attentionReveal) {
            return false;
        }
        switch (DockSettings.hideMode) {
        case hideModeAutoHide:
            return true;
        case hideModeDodgeWindows:
            return windowsOverlap;
        case hideModeDodgeActive:
            return activeWindowOverlap;
        default:
            return false;
        }
    }

    property bool dockHidden: false
    onWantsHiddenChanged: syncVisibility()
    function syncVisibility() {
        if (wantsHidden !== dockHidden) {
            visibilityTimer.restart();
        } else {
            visibilityTimer.stop();
        }
    }
    Timer {
        id: visibilityTimer
        // Show quickly; hide a moment after the pointer leaves. When the windows that
        // were in the way are gone (one was minimised, say) show at once, so the dock
        // is there for the window that is flying into it.
        interval: root.dockHidden ? (root.pointerWantsShown ? DockSettings.showDelay : 0) : DockSettings.hideDelay
        onTriggered: root.dockHidden = root.wantsHidden
    }

    // How far the dock has slid off the screen edge.
    readonly property real hiddenOffset: height - background.y + shadow.margins.top
    property real hideOffset: dockHidden ? hiddenOffset : 0
    Behavior on hideOffset {
        NumberAnimation {
            duration: Kirigami.Units.longDuration
            easing.type: Easing.InOutQuad
        }
    }

    // In "Always visible" mode, maximised windows stop above the dock.
    exclusiveZone: DockSettings.hideMode === hideModeAlwaysVisible ? floatingGap + background.height : 0

    // Briefly show a hidden dock when an app asks for attention.
    property bool attentionReveal: false
    // An icon asks: a window demanding attention, or an app saying it is urgent.
    function revealForAttention() {
        if (DockSettings.bounceOnAttention) {
            attentionReveal = true;
            attentionRevealTimer.restart();
        }
    }
    Timer {
        id: attentionRevealTimer
        interval: 3000
        onTriggered: root.attentionReveal = false
    }

    // Windows on this screen, desktop and activity: used to decide whether to dodge.
    // Only kept while a dodging mode is chosen: the other modes have no use for it.
    readonly property bool dodging: DockSettings.hideMode === hideModeDodgeWindows
                                    || DockSettings.hideMode === hideModeDodgeActive
    onDodgingChanged: overlapTimer.restart()
    readonly property var windowsModel: windowsHolder.object
    Instantiator {
        id: windowsHolder
        active: root.dodging
        delegate: TaskManager.TasksModel {
            groupMode: TaskManager.TasksModel.GroupDisabled
            virtualDesktop: virtualDesktopInfo.currentDesktop
            activity: activityInfo.currentActivity
            screenGeometry: root.screenGeometry
            filterByVirtualDesktop: true
            filterByActivity: true
            filterByScreen: true
            filterMinimized: true

            // A title changing, as a browser's or a player's does all the time, says
            // nothing about where a window is.
            onDataChanged: (topLeft, bottomRight, roles) => {
                const r = TaskManager.AbstractTasksModel;
                if (roles && roles.some(role => role === r.IsMinimized || role === r.IsHidden)) {
                    // A window is going into the dock: the dock must not wait.
                    root.updateOverlap();
                } else if (!roles || roles.length === 0 || roles.some(role => role === r.Geometry || role === r.IsActive
                                                                      || role === r.IsWindow)) {
                    overlapTimer.restart();
                }
            }
            onRowsInserted: overlapTimer.restart()
            onRowsRemoved: root.updateOverlap()
            onModelReset: overlapTimer.restart()
            onLayoutChanged: overlapTimer.restart()
            Component.onCompleted: overlapTimer.restart()
        }
    }

    Timer {
        id: overlapTimer
        interval: 50
        onTriggered: root.updateOverlap()
    }

    // The resting dock, plus the gap below it, in global coordinates.
    function dockRect() {
        const sg = screenGeometry;
        const left = content.x - background.margins.left;
        const top = height - floatingGap - background.height;
        return Qt.rect(sg.x + left, sg.y + sg.height - height + top,
                       dockLayout.restWidth + background.margins.left + background.margins.right,
                       floatingGap + background.height);
    }

    function updateOverlap() {
        if (!windowsModel) {
            windowsOverlap = false;
            activeWindowOverlap = false;
            return;
        }
        const roles = TaskManager.AbstractTasksModel;
        const d = dockRect();
        let any = false;
        let active = false;
        for (let r = 0; r < windowsModel.count; ++r) {
            const idx = windowsModel.makeModelIndex(r);
            if (windowsModel.data(idx, roles.IsMinimized) || windowsModel.data(idx, roles.IsHidden)) {
                continue;
            }
            const g = windowsModel.data(idx, roles.Geometry);
            if (!g || g.width <= 0) {
                continue;
            }
            if (g.x < d.x + d.width && g.x + g.width > d.x && g.y < d.y + d.height && g.y + g.height > d.y) {
                any = true;
                if (windowsModel.data(idx, roles.IsActive)) {
                    active = true;
                }
            }
        }
        windowsOverlap = any;
        activeWindowOverlap = active;
    }

    onScreenGeometryChanged: overlapTimer.restart()
    onSlotsChanged: overlapTimer.restart()

    Component.onCompleted: {
        overlapTimer.restart();
        syncVisibility();
    }

    // ---- The dock reacts when a window lands in it ----

    // One clock for the whole dock: milliseconds since the minimise, -1 for none. Each
    // icon reads it through impactLift(), so nothing exists or runs between waves.
    property real impactClock: -1
    property real impactOrigin: 0
    // The wait before the first reaction (set for each wave, see startImpact), the wait
    // between neighbours and the time one icon takes.
    property real impactLead: 0
    readonly property real impactStep: Kirigami.Units.longDuration * 0.16
    readonly property real impactHump: Kirigami.Units.longDuration * 1.0

    // The icon hit sinks a little; the others rise, less the further they are.
    function impactLift(centre) {
        if (impactClock < 0) {
            return 0;
        }
        const d = Math.abs(centre - impactOrigin) / slotSize;
        const t = (impactClock - impactLead - d * impactStep) / impactHump;
        if (t <= 0 || t >= 1) {
            return 0;
        }
        const s = Math.sin(Math.PI * t);
        return d < 0.5 ? -s * iconSize * 0.14 : s * iconSize * 0.34 * Math.exp(-0.45 * d);
    }

    // Starts the wave from the middle of an icon, for a thing that lands there `landingMs`
    // from now. The hit icon begins to sink a little before that, so that it is at its
    // lowest as the thing lands.
    function startImpact(originX, landingMs) {
        impactOrigin = originX;
        impactLead = Math.max(0, landingMs - impactHump * 0.6);
        const far = Math.max(originX, dockLayout.restWidth - originX);
        const total = impactLead + far / slotSize * impactStep + impactHump;
        impactAnimation.stop();
        impactAnimation.duration = total;
        impactAnimation.to = total;
        impactAnimation.start();
    }

    // KWin's minimise animation as it is now: its own length (a setting of the effect) at
    // the animation speed Plasma is set to. The effects here wait as long as it takes.
    readonly property real speedFactor: Kirigami.Units.longDuration / 200
    function lampMs() {
        return DockApp.minimizeAnimationMs() * speedFactor;
    }

    property real impactNoted: -1
    function noteImpact(item) {
        if (!DockSettings.rippleWhenMinimized || !animationsEnabled || !item) {
            return;
        }
        impactNoted = item.slotX + item.slotWidth / 2;
        // With the dock hidden: does it come back for this window? (Not in auto-hide.)
        impactCheck.restart();
    }

    Timer {
        id: impactCheck
        interval: 25
        onTriggered: {
            if (root.dockHidden || root.impactNoted < 0) {
                return;
            }
            // The dock hears of the minimise a little after the animation has started, and
            // this check adds to that: about 25 ms in all.
            root.startImpact(root.impactNoted, root.lampMs() - 25);
        }
    }

    NumberAnimation {
        id: impactAnimation
        target: root
        property: "impactClock"
        from: 0
        onFinished: root.impactClock = -1
    }

    // ---- An icon drops below the edge when a window is minimised with the dock hidden ----

    // The app whose window was minimised while the dock was out of sight and stays so.
    property var dropApp: null
    property var minimizedItem: null

    function noteMinimized(item) {
        if (!DockSettings.dropIconWhenMinimized || !animationsEnabled || !dockHidden || !item) {
            return;
        }
        minimizedItem = item;
        if (DockSettings.hideMode === hideModeAutoHide) {
            // Nothing can bring the dock back for this window: no check, no wait.
            dropCheck.stop();
            dropCheck.triggered();
        } else {
            dropCheck.restart();
        }
    }

    // A moment later: did the dock come back for it (the window was the only one in the way)?
    Timer {
        id: dropCheck
        // Short: at a fast animation speed the lamp is over in 60 ms, and the icon must
        // not come after it. The overlap is read at once, so a few ms are enough.
        interval: 25
        onTriggered: {
            const item = root.minimizedItem;
            root.minimizedItem = null;
            if (item && root.wantsHidden && root.dockHidden) {
                // Waits for the window as long as it takes (0.3 of a normal animation, more or less
                // as the lamp is longer or shorter than 250 ms).
                const wait = Math.max(0, Kirigami.Units.longDuration * 0.3 + root.lampMs() - 250 * root.speedFactor);
                root.dropApp = { icon: item.icon, x: item.mapToItem(null, item.width / 2, 0).x, wait: wait };
            }
        }
    }

    Connections {
        target: tasksModel
        function onDataChanged(topLeft, bottomRight, roles) {
            if (!DockSettings.rippleWhenMinimized && !(DockSettings.dropIconWhenMinimized && root.dockHidden)) {
                return;
            }
            const r = TaskManager.AbstractTasksModel;
            if (!roles || !roles.some(role => role === r.IsMinimized) || !tasksModel.data(topLeft, r.IsMinimized)) {
                return;
            }
            // Every dock hears of every minimise: only the dock of the window's screen reacts.
            const sg = tasksModel.data(topLeft, r.ScreenGeometry);
            const mine = root.screenGeometry;
            if (sg && sg.width > 0 && (sg.x !== mine.x || sg.y !== mine.y
                                       || sg.width !== mine.width || sg.height !== mine.height)) {
                return;
            }
            // A window of a group is a child row: the icon is the group's.
            const row = topLeft.parent.valid ? topLeft.parent.row : topLeft.row;
            const item = tasksRepeater.itemAt(row);
            root.noteImpact(item);
            if (DockSettings.dropIconWhenMinimized && root.dockHidden) {
                root.noteMinimized(item);
            }
        }
    }

    // Built for the length of the animation only.
    Loader {
        id: dropLoader
        active: root.dropApp !== null
        sourceComponent: Kirigami.Icon {
            id: dropIcon
            readonly property real restY: root.baselineY - root.iconSize / 2
            width: root.iconSize
            height: width
            source: root.dropApp.icon
            roundToIconSize: false
            x: root.dropApp.x - width / 2
            y: restY - height / 2
            opacity: 0
            transformOrigin: Item.Center

            SequentialAnimation {
                running: true
                // It is there before the window gets to this place, waits for it, and falls
                // with it as the lamp closes.
                NumberAnimation { target: dropIcon; property: "opacity"; to: 1; duration: Kirigami.Units.shortDuration / 3 }
                PauseAnimation { duration: Math.round(root.dropApp.wait) }
                ParallelAnimation {
                    NumberAnimation {
                        target: dropIcon; property: "y"
                        to: root.height
                        duration: Kirigami.Units.longDuration
                        easing.type: Easing.InCubic
                    }
                    NumberAnimation {
                        target: dropIcon; property: "scale"
                        to: 0.6
                        duration: Kirigami.Units.longDuration
                    }
                }
                ScriptAction { script: root.dropApp = null }
            }
        }
    }

    // ---- Tasks -------------------------------------------------------------

    TaskManager.VirtualDesktopInfo {
        id: virtualDesktopInfo
    }

    TaskManager.ActivityInfo {
        id: activityInfo
    }

    TaskManager.TasksModel {
        id: tasksModel

        // Same configuration as Plasma's Icons-only Task Manager in manual-sort mode.
        groupMode: TaskManager.TasksModel.GroupApplications
        groupInline: false
        sortMode: TaskManager.TasksModel.SortManual
        separateLaunchers: false
        launchInPlace: true
        hideActivatedLaunchers: true
        taskReorderingEnabled: true

        virtualDesktop: virtualDesktopInfo.currentDesktop
        activity: activityInfo.currentActivity
        filterByVirtualDesktop: DockSettings.currentDesktopOnly
        filterByActivity: true
        screenGeometry: root.screenGeometry
        filterByScreen: DockSettings.screenAppsOnly

        // Pinned apps are shared by all docks. Bound here, so a dock made while
        // apps are running (a screen plugged in) has its pins before its windows.
        launcherList: DockSettings.launchers

        onLauncherListChanged: {
            if (JSON.stringify(launcherList) !== JSON.stringify(DockSettings.launchers)) {
                DockSettings.launchers = launcherList;
                DockSettings.save();
                // Pinning or unpinning here: the other docks take this order.
                Qt.callLater(root.app.shareOrder, root);
            } else {
                // Changed on another dock: the model alone leaves running apps out of place.
                Qt.callLater(root.arrangePins);
            }
        }

        // An added icon grows into its place and a removed one leaves a
        // closing gap; only a reorder needs the icons to slide.
        onRowsMoved: root.pulseLayoutAnimation()
    }

    // Put the pinned icons in the order of the shared list.
    function arrangePins() {
        const roles = TaskManager.AbstractTasksModel;
        const position = row => tasksModel.launcherPosition(tasksModel.data(modelIndex(row), roles.LauncherUrlWithoutIcon));
        for (let target = 0; target < tasksModel.count; ++target) {
            // Of the rows not placed yet, the one that comes first in the list.
            let first = -1;
            let firstPosition = Infinity;
            for (let row = target; row < tasksModel.count; ++row) {
                const p = position(row);
                if (p >= 0 && p < firstPosition) {
                    first = row;
                    firstPosition = p;
                }
            }
            if (first < 0) {
                return;
            }
            if (first !== target) {
                tasksModel.move(first, target);
            }
        }
    }

    // What identifies an app's icon, the same on every dock.
    function appKey(row) {
        const roles = TaskManager.AbstractTasksModel;
        const idx = modelIndex(row);
        return tasksModel.data(idx, roles.AppId) + "|" + tasksModel.data(idx, roles.LauncherUrlWithoutIcon);
    }

    function appOrder() {
        const keys = [];
        for (let row = 0; row < tasksModel.count; ++row) {
            keys.push(appKey(row));
        }
        return keys;
    }

    // Put the icons in another dock's order.
    function takeOrder(keys) {
        let target = 0;
        for (const key of keys) {
            for (let row = target; row < tasksModel.count; ++row) {
                if (appKey(row) === key) {
                    if (row !== target) {
                        tasksModel.move(row, target);
                    }
                    ++target;
                    break;
                }
            }
        }
    }

    function modelIndex(row) {
        return tasksModel.makeModelIndex(row);
    }

    // Super+N: the same as a click on the Nth app (1 to 9), whatever is open.
    function openAppNumber(number) {
        const row = number - 1;
        const item = tasksRepeater.itemAt(row);
        if (!item) {
            return;
        }
        closeLauncher();
        if (activate(row)) {
            item.startLaunching();
        }
    }

    // Click on an icon: launch, focus, cycle or minimise, macOS/Plasma style.
    // Returns true if an app is being launched.
    function activate(row) {
        const idx = modelIndex(row);
        const roles = TaskManager.AbstractTasksModel;

        if (tasksModel.data(idx, roles.IsLauncher)) {
            tasksModel.requestActivate(idx);
            return true;
        }
        if (tasksModel.data(idx, roles.IsStartup)) {
            return false;
        }

        if (!tasksModel.data(idx, roles.IsGroupParent)) {
            if (tasksModel.data(idx, roles.IsActive) && DockSettings.minimizeOnClick) {
                tasksModel.requestToggleMinimized(idx);
            } else {
                tasksModel.requestActivate(idx);
            }
            return false;
        }

        // A group of windows of the same app.
        const children = [];
        const childCount = tasksModel.rowCount(idx);
        for (let c = 0; c < childCount; ++c) {
            const child = tasksModel.makeModelIndex(row, c);
            const last = tasksModel.data(child, roles.LastActivated);
            children.push({
                index: child,
                active: tasksModel.data(child, roles.IsActive),
                minimized: tasksModel.data(child, roles.IsMinimized),
                last: last ? new Date(last).getTime() : 0
            });
        }
        children.sort((a, b) => a.last - b.last); // oldest first

        if (children.some(c => c.active)) {
            // App already in front: cycle to its least recently used window.
            tasksModel.requestActivate(children[0].index);
            return false;
        }

        // Bring all of the app's visible windows forward, most recent on top.
        const visible = children.filter(c => !c.minimized);
        if (visible.length === 0) {
            tasksModel.requestActivate(children[children.length - 1].index);
        } else {
            visible.forEach(c => tasksModel.requestActivate(c.index));
        }
        return false;
    }

    // ---- Dragging icons around and off the dock ------------------------------

    property int dragRow: -1
    property point dragScenePos
    property var dragIcon
    property bool dragWasPinned: false
    property url dragUrl
    readonly property bool dragActive: dragRow >= 0
    // Dragged above the zoomed icons: releasing here removes the app from the dock.
    readonly property bool dragOutside: dragActive && dragScenePos.y < baselineY - iconSize * maxZoom
    // A pinned app dragged off will go when it is let go: its room closes at
    // once, and opens again if it comes back (ADR-076).
    property real dragClose: dragOutside && dragWasPinned ? 1 : 0
    Behavior on dragClose {
        enabled: root.animationsEnabled
        NumberAnimation {
            duration: Kirigami.Units.longDuration
            easing.type: Easing.OutCubic
        }
    }
    // An icon let go inside the dock glides into its place before it shows (ADR-076).
    // The row can be replaced by a new one while the model saves the order, so the
    // icon is found again by its launcher and not kept as an item.
    property string settleUrl: ""
    readonly property bool settling: settleUrl !== ""
    readonly property Item settleItem: {
        itemsRevision;
        for (let i = 0; settling && i < tasksRepeater.count; ++i) {
            const it = tasksRepeater.itemAt(i);
            if (it && String(it.launcherUrl) === settleUrl) {
                return it;
            }
        }
        return null;
    }
    function finishSettle() {
        settleUrl = "";
    }

    // ---- Window previews -----------------------------------------------------

    PreviewController {
        id: previewControl
        active: DockSettings.showPreviews && !root.dragActive && !DockMenus.open && !dropArea.containsDrag && !root.launcherOpen
        target: root.hoveredItem && root.hoveredItem.canPreview === true ? root.hoveredItem : null
        cardHovered: root.previewHovered
        openDelay: DockSettings.previewDelay
    }

    function dismissPreview() {
        previewControl.dismiss();
    }

    // Open the card of the first running app matching `name`, if there is one.
    function showPreview(name) {
        const wanted = name.toLowerCase();
        for (let i = 0; i < tasksRepeater.count; ++i) {
            const it = tasksRepeater.itemAt(i);
            if (it && it.canPreview && (it.title + " " + it.appId).toLowerCase().includes(wanted)) {
                previewControl.pin(it, 12000);
                return true;
            }
        }
        return false;
    }

    // Centre of a task's icon in the resting (unzoomed) row, in content coordinates.
    function restCentre(row) {
        const slot = slots.taskSlot[row];
        if (slot === undefined) {
            return 0;
        }
        let x = 0;
        for (let i = 0; i < slot; ++i) {
            x += slots.list[i].width;
        }
        return x + slots.list[slot].width / 2;
    }

    function beginDrag(row, scenePos) {
        const it = tasksRepeater.itemAt(row);
        if (!it) {
            return;
        }
        dragIcon = it.icon;
        dragWasPinned = it.isPinned;
        dragUrl = it.launcherUrl;
        dragRow = row;
        moveDrag(scenePos);
    }

    function moveDrag(scenePos) {
        if (!dragActive) {
            return;
        }
        dragScenePos = scenePos;
        pointerX = scenePos.x - content.x;
        // Back from outside: the room opens first, then the icon takes its place.
        if (dragOutside || dragClose > 0) {
            return;
        }
        const slot = Magnifier.slotAt(dockLayout, pointerX);
        if (slot < 0 || slots.list[slot].type !== "task") {
            return;
        }
        let target = slots.list[slot].row;
        // Pinned apps stay left of the separator.
        if (dragWasPinned && separatorAfter >= 0) {
            target = Math.min(target, separatorAfter);
        }
        if (target !== dragRow) {
            tasksModel.move(dragRow, target);
            dragRow = target;
        }
    }

    function endDrag(scenePos) {
        if (!dragActive) {
            return;
        }
        dragScenePos = scenePos;
        const row = dragRow;

        if (dragOutside || trashHovered) {
            // Dragged off the dock, or onto the Trash: unpin.
            if (dragWasPinned) {
                tasksModel.requestRemoveLauncher(dragUrl);
                spawnPoof(scenePos, dragIcon);
            }
        } else {
            // A running app dropped among the pinned ones becomes pinned.
            const it = tasksRepeater.itemAt(row);
            if (it && !it.isPinned && separatorAfter >= 0 && row < separatorAfter) {
                tasksModel.requestAddLauncher(it.launcherUrl);
            }
            tasksModel.syncLaunchers();
            // The icon stays under the pointer's ghost until the ghost has landed.
            if (animationsEnabled && it && String(it.launcherUrl) !== "") {
                dragGhost.startSettle(String(it.launcherUrl));
            }
        }
        dragRow = -1;
        Qt.callLater(app.shareOrder, root);
    }

    function cancelDrag() {
        dragRow = -1;
        tasksModel.syncLaunchers();
        Qt.callLater(app.shareOrder, root);
    }

    function spawnPoof(scenePos, icon) {
        if (!animationsEnabled) {
            return;
        }
        const size = iconSize * 1.2;
        poofComponent.createObject(root.contentItem, {
            x: scenePos.x - size / 2,
            y: Math.max(0, scenePos.y - size / 2),
            size: size,
            iconSource: icon
        });
    }

    Component {
        id: poofComponent
        Poof {}
    }

    // ---- Dropping apps and files onto the dock -------------------------------

    function isApplicationUrl(url) {
        const s = url.toString();
        return s.endsWith(".desktop") || s.startsWith("applications:");
    }

    function launcherBaseName(url) {
        return url.toString().replace(/^applications:/, "").split("/").pop();
    }

    function handleDrop(drop) {
        if (!drop.hasUrls) {
            return;
        }
        const urls = drop.urls;
        const apps = urls.filter(isApplicationUrl);
        const slot = Magnifier.slotAt(dockLayout, pointerX);
        const s = slot >= 0 ? slots.list[slot] : null;

        if (s && s.type === "trash") {
            Trash.moveToTrash(urls);
            drop.accept(Qt.MoveAction);
            return;
        }

        if (apps.length > 0) {
            // Pin dropped apps where they were dropped.
            let target = s && s.type === "task" ? s.row
                       : (separatorAfter >= 0 ? separatorAfter + 1 : tasksRepeater.count);
            apps.forEach(u => tasksModel.requestAddLauncher(u));
            Qt.callLater(() => {
                for (const u of apps) {
                    const name = launcherBaseName(u);
                    for (let r = 0; r < tasksRepeater.count; ++r) {
                        const it = tasksRepeater.itemAt(r);
                        if (it && launcherBaseName(it.launcherUrl) === name) {
                            if (r !== target) {
                                tasksModel.move(r, Math.min(target, tasksRepeater.count - 1));
                            }
                            ++target;
                            break;
                        }
                    }
                }
                tasksModel.syncLaunchers();
            });
            drop.accept(Qt.CopyAction);
            return;
        }

        if (s && s.type === "task") {
            // Files dropped on an app open with that app.
            tasksModel.requestOpenUrls(modelIndex(s.row), urls);
            drop.accept(Qt.CopyAction);
        }
    }

    // ---- Visuals -----------------------------------------------------------

    // Everything that slides away when the dock hides.
    Item {
        id: slider
        width: root.width
        height: root.height
        y: root.hideOffset
        onYChanged: root.scheduleEffectsUpdate()

        // Plasma's own panel shadow, drawn from the active Plasma Style.
        KSvg.FrameSvgItem {
            id: shadow
            imagePath: "widgets/panel-background"
            prefix: "shadow"
            anchors {
                fill: background
                topMargin: -shadow.margins.top
                leftMargin: -shadow.margins.left
                rightMargin: -shadow.margins.right
                bottomMargin: -shadow.margins.bottom
            }
        }

        KSvg.FrameSvgItem {
            id: background
            imagePath: "widgets/panel-background"

            x: content.x + root.dockLayout.start - margins.left
            width: (root.dockLayout.end - root.dockLayout.start) + margins.left + margins.right
            height: margins.top + root.iconSize + root.indicatorSpace + margins.bottom
            y: root.height - root.floatingGap - height
        }

        // Right-click on the dock's empty space.
        MouseArea {
            anchors.fill: background
            acceptedButtons: Qt.RightButton
            onClicked: DockMenus.showDockMenu(background)
        }

        // Origin of the rest layout, centred on the screen.
        Item {
            id: content
            x: Math.round((root.width - root.dockLayout.restWidth) / 2)
            y: 0
            width: root.dockLayout.restWidth
            height: root.height

            Loader {
                // Watches the sound streams only while the pointer is on an app whose
                // preview may offer to mute it.
                id: soundLoader
                active: DockSettings.showPreviews && DockSettings.showMediaControls
                        && (previewControl.target !== null || previewControl.current !== null)
                source: "SoundStreams.qml"
            }

            Repeater {
                id: tasksRepeater
                model: tasksModel

                onItemAdded: (index, item) => {
                    if (!item.isPinned) {
                        root.rememberRecent(item.launcherUrl);
                    }
                    root.replaceRow(item, index);
                    root.itemsRevision++;
                }
                onItemRemoved: (index, item) => {
                    if (item === previewControl.current) {
                        previewControl.close();
                    }
                    if (!item.replaced) {
                        const width = root.slotSize * item.appear * (index === root.dragRow ? 1 - root.dragClose : 1);
                        root.departed[String(item.launcherUrl)] = { at: Date.now(), width: width,
                                                                    bounce: item.bounce, launching: item.launching };
                        root.leaveGap(index, width);
                        if (!item.isPinned) {
                            root.rememberRecent(item.launcherUrl); // the latest to close comes first
                            // Now, not later: its recent icon must be there by the next frame.
                            root.syncRecent();
                        }
                    }
                    root.itemsRevision++;
                }

                delegate: DockItem {
                    dock: root
                    tasks: tasksModel
                    readonly property int slot: root.slots.taskSlot[index] ?? -1
                    slotX: root.dockLayout.x[slot] ?? 0
                    slotWidth: root.dockLayout.width[slot] ?? root.slotSize
                    zoom: root.dockLayout.scale[slot] ?? 1
                }
            }

            Repeater {
                id: recentRepeater
                model: recentModel

                onItemAdded: (index, item) => {
                    // Closed where it stands (the last running app): it stays put.
                    const gone = root.departed[item.url];
                    if (gone && Date.now() - gone.at < 100 && index === 0
                            && root.gapRow >= tasksRepeater.count) {
                        delete root.departed[item.url];
                        item.takeOver();
                        root.fillGap(gone.width);
                    }
                    root.itemsRevision++;
                }
                onItemRemoved: (index, item) => {
                    if (!item.replaced) {
                        root.leaveRecentGap(index, root.slotSize * item.appear);
                    }
                    root.itemsRevision++;
                }

                delegate: RecentItem {
                    dock: root
                    readonly property int slot: root.slots.recentSlot[index] ?? -1
                    slotX: root.dockLayout.x[slot] ?? 0
                    slotWidth: root.dockLayout.width[slot] ?? root.slotSize
                    zoom: root.dockLayout.scale[slot] ?? 1
                }
            }

            // Thin lines between pinned apps, other running apps and the Trash.
            Repeater {
                model: root.slots.separatorSlots
                delegate: Rectangle {
                    required property int modelData
                    width: 1
                    height: Math.round(root.iconSize * 0.75)
                    x: Math.round((root.dockLayout.x[modelData] ?? 0) + (root.dockLayout.width[modelData] ?? 0) / 2)
                    y: Math.round(root.baselineY - root.iconSize / 2 - height / 2)
                    color: DockTheme.textColor
                    opacity: 0.35
                }
            }

            Loader {
                id: launcherLoader
                active: DockSettings.showLauncher
                sourceComponent: LauncherButton {
                    dock: root
                    slotX: root.dockLayout.x[root.slots.launcherSlot] ?? 0
                    slotWidth: root.dockLayout.width[root.slots.launcherSlot] ?? root.slotSize
                    zoom: root.dockLayout.scale[root.slots.launcherSlot] ?? 1
                }
            }

            Loader {
                id: trashLoader
                active: DockSettings.showTrash
                sourceComponent: TrashItem {
                    dock: root
                    slotX: root.dockLayout.x[root.slots.trashSlot] ?? 0
                    slotWidth: root.dockLayout.width[root.slots.trashSlot] ?? root.slotSize
                    zoom: root.dockLayout.scale[root.slots.trashSlot] ?? 1
                }
            }
        }

        HoverLabel {
            id: hoverLabel

            // (A new icon is named once it has its place.)
            readonly property Item target: !root.dragActive && root.hoveredItem !== previewControl.current
                                           && (root.hoveredItem?.placed !== false || root.hoveredItem.tookOver)
                                           ? root.hoveredItem : null
            property string lastText

            text: target ? target.title : lastText
            onTextChanged: if (target) lastText = text

            x: target ? Math.round(content.x + target.x + (target.width - width) / 2) : x
            y: target ? Math.round(root.baselineY - root.iconSize * target.zoom - height - Kirigami.Units.smallSpacing) : y
            opacity: target && root.zoomAmount > 0.6 && !target.pressed ? 1 : 0
            // An open card names the app itself; a label would lie across it.
            visible: opacity > 0 && !previewControl.open

            Behavior on opacity {
                NumberAnimation {
                    duration: Kirigami.Units.shortDuration
                }
            }
        }

        // Lets the pointer travel from an icon up to the card.
        Item {
            id: previewBridge
            visible: previewControl.open
            x: windowPreview.x
            y: windowPreview.y + windowPreview.height
            width: windowPreview.width
            height: Math.max(0, root.baselineY - root.iconSize * root.maxZoom - y)

            HoverHandler {
                id: bridgeHover
            }
        }

        WindowPreview {
            id: windowPreview
            tasks: tasksModel
            appItem: previewControl.current
            candidate: previewControl.target
            streams: soundLoader.item
            maximumWidth: root.width - Kirigami.Units.largeSpacing * 2
            // Centred on the icon's resting position, so it doesn't move with the zoom.
            x: {
                if (!shownItem) {
                    return 0;
                }
                const centre = content.x + root.restCentre(shownItem.index);
                return Math.round(Math.max(Kirigami.Units.largeSpacing,
                                           Math.min(root.width - width - Kirigami.Units.largeSpacing, centre - width / 2)));
            }
            y: Math.round(root.baselineY - root.iconSize * root.maxZoom - Kirigami.Units.smallSpacing - height)
            onWindowActivated: previewControl.dismiss()
        }

        // "Remove" hint above an icon dragged off the dock.
        HoverLabel {
            id: removeLabel
            text: i18nc("@info:tooltip shown when dragging an app off the dock", "Remove")
            x: Math.round(dragGhost.x + (dragGhost.width - width) / 2)
            y: Math.max(0, Math.round(dragGhost.y - height - Kirigami.Units.smallSpacing))
            opacity: root.dragOutside && root.dragWasPinned ? 1 : 0
            visible: opacity > 0
        }
    }


    // Pointer-sensitive area: the dock plus, while zoomed, the space the grown
    // icons occupy, plus the gap down to the screen edge (so slamming the
    // pointer into the edge still hits the dock).
    Item {
        id: hoverZone
        x: background.x
        width: background.width
        // When hidden, only a thin strip at the screen edge reveals the dock.
        y: root.dockHidden ? root.height - root.revealStrip
           : root.hiResIcons ? root.baselineY - root.iconSize * root.maxZoom : background.y
        height: root.height - y

        HoverHandler {
            id: hoverHandler
            onPointChanged: {
                if (hovered && !root.dragActive) {
                    root.pointerX = point.scenePosition.x - content.x;
                }
            }
        }

        DropArea {
            id: dropArea
            anchors.fill: parent

            onEntered: drag => {
                drag.accept(Qt.CopyAction);
                root.pointerX = drag.x + hoverZone.x - content.x;
            }
            onPositionChanged: drag => {
                root.pointerX = drag.x + hoverZone.x - content.x;
            }
            onDropped: drop => root.handleDrop(drop)
        }

        // Holding a dragged file over a running app brings that app forward,
        // so the file can be dropped into one of its windows.
        Timer {
            id: springLoadTimer
            interval: 800
            running: dropArea.containsDrag && root.hoveredIndex >= 0
            onTriggered: {
                const it = tasksRepeater.itemAt(root.hoveredIndex);
                if (it && it.isRunning && !it.isActive) {
                    tasksModel.requestActivate(root.modelIndex(root.hoveredIndex));
                }
            }
        }
        Connections {
            target: root
            function onHoveredIndexChanged() {
                if (springLoadTimer.running) {
                    springLoadTimer.restart();
                }
            }
        }
    }

    // The icon following the pointer while it is dragged.
    Kirigami.Icon {
        id: dragGhost
        property real size: root.dragOutside ? root.iconSize : root.iconSize * root.maxZoom
        visible: root.dragActive || root.settleItem !== null
        // Landing: from where it was let go to where the icon stands now (zoom
        // may still be changing, so the target is read live).
        property real settle: 0
        property real fromSize: size
        property real fromCentreY: 0
        readonly property point landing: {
            const it = root.settleItem;
            if (!it) {
                return Qt.point(0, 0);
            }
            it.x; it.zoom; it.appear; content.x; content.y;
            return it.mapToItem(null, it.width / 2, root.baselineY - root.iconSize * it.zoom * it.appear / 2 - it.y);
        }
        readonly property real landingSize: root.settleItem ? root.iconSize * root.settleItem.zoom : size
        function startSettle(url) {
            fromSize = width;
            fromCentreY = Math.max(fromSize / 2, root.dragScenePos.y);
            settle = 0;
            root.settleUrl = url;
            settleAnimation.restart();
        }
        width: root.settling ? fromSize + (landingSize - fromSize) * settle : size
        height: width
        x: (root.settling ? root.dragScenePos.x + (landing.x - root.dragScenePos.x) * settle : root.dragScenePos.x) - width / 2
        y: root.settling ? fromCentreY + (landing.y - fromCentreY) * settle - height / 2
                         : Math.max(0, root.dragScenePos.y - height / 2)
        source: (root.settleItem ? root.settleItem.icon : root.dragIcon) ?? ""
        roundToIconSize: false
        opacity: root.settling ? 0.9 + 0.1 * settle : (root.dragOutside && !root.dragWasPinned ? 0.4 : 0.9)

        NumberAnimation {
            id: settleAnimation
            target: dragGhost
            property: "settle"
            to: 1
            duration: Kirigami.Units.longDuration
            easing.type: Easing.OutCubic
            onFinished: root.finishSettle()
        }

        Behavior on size {
            NumberAnimation {
                duration: Kirigami.Units.shortDuration
            }
        }
    }
}
