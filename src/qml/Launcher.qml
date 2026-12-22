// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

import "FavoriteLayout.js" as FavoriteLayout

// The app launcher: a compact panel or a full-screen grid, as chosen in the
// settings. This window holds what both share.
LauncherWindow {
    id: launcherWindow

    // The edge the dock is on (DockSettings.screenEdge), and the room it takes there.
    property int dockEdge: 0
    property int dockSpace: 0
    readonly property bool besideDock: dockEdge !== 0
    readonly property int bottomOffset: besideDock ? Kirigami.Units.largeSpacing : dockSpace

    readonly property bool fullScreen: DockSettings.launcherStyle === 1
    // Open, as far as the user is concerned: false while it is closing.
    property bool opened: false

    // ---- Animation: it grows from the dock's button, then the icons arrive ----

    // How far the panel is out, 0 to 1.
    property real shown: 0
    // Milliseconds (at normal speed) the icons have had to arrive.
    property real clock: introLength
    readonly property int introLength: 440
    // Plasma's animation speed setting; 0 is "instant".
    readonly property real speed: Kirigami.Units.longDuration / 200
    // Where the dock's launcher button is along its edge, and how to find it:
    // (screen name) => position.
    property real originAlong: -1
    property var buttonPos: null
    onScreenNameChanged: if (opened && buttonPos) originAlong = buttonPos(screenName)
    onShownChanged: scheduleEffectsUpdate()

    // For the `order`th of `count` icons: 0 not there yet, 1 in place. However
    // many there are, the last one lands at the same moment.
    function arrival(order, count) {
        const step = Math.min(18, 160 / Math.max(1, count - 1));
        const t = Math.max(0, Math.min(1, (clock - 80 - order * step) / 200));
        return 1 - Math.pow(1 - t, 3);
    }

    property NumberAnimation grow: NumberAnimation {
        target: launcherWindow
        property: "shown"
        to: 1
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.2, 0.85, 0.2, 1, 1, 1]
    }
    property NumberAnimation arrive: NumberAnimation {
        target: launcherWindow
        property: "clock"
        to: launcherWindow.introLength
    }
    property NumberAnimation shrink: NumberAnimation {
        target: launcherWindow
        property: "shown"
        to: 0
        duration: 160 * launcherWindow.speed
        easing.type: Easing.InCubic
        onFinished: launcherWindow.hideNow()
    }

    // This window covers the screen, so its dock goes a layer above it to stay
    // clickable. (Fullscreen windows still end up behind both: they are only
    // raised while they have the focus.)
    readonly property bool dockOnTop: visible

    title: "PowerDock Launcher"
    blurItems: view.item && shown > 0 ? view.item.blurItems : []

    // KRunner starts a thread for each of its thirty or so runners when its model is
    // made, so it is made with the first letter typed, and goes with the window.
    property SearchModel search: null
    property Component searchComponent: Component {
        SearchModel {}
    }
    function searchFor(text) {
        if (!search) {
            if (text === "") {
                return;
            }
            search = searchComponent.createObject(launcherWindow);
        }
        search.queryString = text;
    }

    // ---- Favorites -----------------------------------------------------------

    readonly property var favoritesByKey: {
        const map = {};
        for (const favorite of Favorites.items) {
            map[favorite.key] = favorite;
        }
        return map;
    }
    // KDE says which; the stored layout says where.
    readonly property var entries: FavoriteLayout.reconcile(FavoriteLayout.parse(DockSettings.favoriteLayout),
                                                            Favorites.items.map(favorite => favorite.key))

    function saveLayout(layout) {
        DockSettings.favoriteLayout = JSON.stringify(layout);
        DockSettings.save();
    }

    function favoriteKeyFor(appId) {
        const found = Favorites.items.find(favorite => favorite.appId === appId);
        return found ? found.key : "";
    }

    // ---- Opening and closing ---------------------------------------------------

    // Set once the window has had focus, so losing it can close the launcher.
    property bool wasActive: false

    function releaseContent() {
        if (opened || visible) {
            return;
        }
        if (search) {
            search.destroy();
            search = null;
        }
        view.active = false;
    }

    function open() {
        shrink.stop();
        view.active = true;
        view.item.reset();
        RecentFiles.refresh();
        if (!visible) {
            shown = 0;
            clock = 0;
        }
        opened = true;
        wasActive = active;
        show();
        requestActivate();
        view.item.focusSearch();
        originAlong = buttonPos ? buttonPos(screenName) : -1;
        if (speed <= 0) {
            shown = 1;
            clock = introLength;
            return;
        }
        grow.duration = 240 * speed * (1 - shown);
        grow.restart();
        arrive.duration = (introLength - clock) * speed;
        arrive.restart();
    }

    function close() {
        if (!opened) {
            return;
        }
        opened = false;
        grow.stop();
        arrive.stop();
        view.item.closeFolder?.();
        if (speed <= 0) {
            hideNow();
        } else {
            shrink.restart();
        }
    }

    // Gone at once, without the animation.
    function hideNow() {
        opened = false;
        grow.stop();
        arrive.stop();
        shrink.stop();
        hide();
        shown = 0;
        searchFor("");
    }

    function launch(appId) {
        close();
        AppLauncher.launch(appId);
    }

    function openFavorite(key) {
        close();
        Favorites.open(key);
    }

    // Taken down from outside (its screen was unplugged): it is not open.
    onVisibleChanged: if (!visible && opened) hideNow()

    onActiveChanged: {
        if (active) {
            wasActive = true;
        } else if (wasActive && opened && !DockMenus.open && !view.item?.folderOpen) {
            close();
        }
    }

    // ---- The right-click menu --------------------------------------------------

    property var menuTarget: null

    // `tile` is set for a tile of the favorites grid: { key, folder, index, grid }.
    function showMenu(appId, tile, item, position) {
        const isFolder = tile !== null && tile.key === "";
        const favoriteKey = tile ? tile.key : favoriteKeyFor(appId);
        const launcherUrl = "applications:" + appId;
        const actions = [];
        const add = (id, text, icon) => actions.push({ id: id, text: text, icon: icon });

        if (isFolder) {
            add("ungroup", i18nc("@action:inmenu", "Ungroup Folder"), "folder-open");
        } else {
            add("open", i18nc("@action:inmenu", "Open"), "system-run");
            actions.push({});
            if (favoriteKey !== "") {
                add("unfavorite", i18nc("@action:inmenu", "Remove from Favorites"), "bookmark-remove");
            } else {
                add("favorite", i18nc("@action:inmenu", "Add to Favorites"), "favorite");
            }
            if (tile && tile.folder >= 0) {
                add("takeout", i18nc("@action:inmenu", "Remove from Folder"), "list-remove");
            }
            if (appId !== "") {
                if (DockSettings.launchers.includes(launcherUrl)) {
                    add("unpin", i18nc("@action:inmenu", "Unpin from Dock"), "window-unpin");
                } else {
                    add("pin", i18nc("@action:inmenu", "Pin to Dock"), "window-pin");
                }
            }
        }
        menuTarget = { appId: appId, tile: tile, favoriteKey: favoriteKey, launcherUrl: launcherUrl };
        DockMenus.showLauncherMenu(appId, actions, item, position);
    }

    // The menu of the "View" button over all apps.
    function showViewMenu(anchor) {
        DockMenus.showActionsMenu([
            { id: "view-list", text: i18nc("@item:inmenu all apps as a list", "List"), checked: DockSettings.allAppsView === 0 },
            { id: "view-categories", text: i18nc("@item:inmenu all apps as boxes", "Categories"), checked: DockSettings.allAppsView === 1 },
        ], anchor, true);
    }

    // Right-click on an empty place: the dock's settings.
    function showBackgroundMenu(item, position) {
        menuTarget = null;
        DockMenus.showLauncherMenu("", [{ id: "dock-settings", text: i18nc("@action:inmenu", "Dock Settings…"), icon: "configure" }], item, position);
    }

    // The Power button's menu: close the launcher, then do it.
    function runSessionAction(id) {
        const actions = {
            sleep: () => AppLauncher.sleep(),
            restart: () => AppLauncher.restart(),
            shutdown: () => AppLauncher.shutDown(),
            lock: () => AppLauncher.lockScreen(),
            logout: () => AppLauncher.logOut(),
        };
        if (!actions[id]) {
            return false;
        }
        close();
        actions[id]();
        return true;
    }

    function runMenuAction(id) {
        if (runSessionAction(id)) {
            return;
        }
        if (id === "dock-settings") {
            close();
            DockMenus.settingsRequested();
            return;
        }
        if (id === "view-list" || id === "view-categories") {
            DockSettings.allAppsView = id === "view-list" ? 0 : 1;
            DockSettings.save();
            return;
        }
        const target = menuTarget;
        if (!target) {
            return;
        }
        switch (id) {
        case "app-action":
            close();
            break;
        case "open":
            if (target.tile) {
                openFavorite(target.tile.key);
            } else {
                launch(target.appId);
            }
            break;
        case "favorite":
            Favorites.add(target.appId);
            break;
        case "unfavorite":
            Favorites.remove(target.favoriteKey);
            break;
        case "takeout": {
            const grid = target.tile.grid;
            grid.apply(FavoriteLayout.moveKey(grid.entries, target.tile.key, target.tile.folder + 1), target.tile.key);
            break;
        }
        case "ungroup": {
            const grid = target.tile.grid;
            grid.openFolder = -1;
            grid.edited(FavoriteLayout.ungroup(grid.entries, target.tile.index));
            break;
        }
        case "pin":
            DockSettings.launchers = DockSettings.launchers.concat([target.launcherUrl]);
            DockSettings.save();
            break;
        case "unpin":
            DockSettings.launchers = DockSettings.launchers.filter(url => url !== target.launcherUrl);
            DockSettings.save();
            break;
        }
    }

    property Connections menuConnections: Connections {
        target: DockMenus
        function onLauncherActionTriggered(id) {
            launcherWindow.runMenuAction(id);
        }
        // Closing the menu gives the keyboard back.
        function onOpenChanged() {
            // An open folder gets the keyboard back by itself.
            if (!DockMenus.open && launcherWindow.opened && !view.item.folderOpen) {
                launcherWindow.requestActivate();
                view.item.focusSearch();
            }
        }
    }

    // A click outside the panel closes the launcher, with any button: what is out
    // there looks like the desktop, so no menu of ours belongs on it (BUG-102).
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: launcherWindow.close()
    }

    // Built when the launcher opens and let go of when it has been shut for a
    // while (releaseContent): the window stays, see Main.qml.
    Loader {
        id: view
        anchors.fill: parent
        active: false
        sourceComponent: launcherWindow.fullScreen ? fullScreenView : compactView

        // Symbolic icons and Plasma's own controls in here take the Plasma
        // Style's colours, which can differ from the application colours.
        Kirigami.Theme.inherit: false
        Kirigami.Theme.textColor: DockTheme.textColor
        Kirigami.Theme.backgroundColor: DockTheme.backgroundColor
        Kirigami.Theme.highlightColor: DockTheme.highlightColor
        Kirigami.Theme.highlightedTextColor: DockTheme.highlightedTextColor
    }

    property Component compactView: Component {
        CompactLauncher {
            launcher: launcherWindow
        }
    }
    property Component fullScreenView: Component {
        FullScreenLauncher {
            launcher: launcherWindow
        }
    }
}
