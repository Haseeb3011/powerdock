// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// The application: one dock per chosen screen, and the things there is only one
// of (the app launcher, the settings window and the Super key).
QtObject {
    id: application

    readonly property bool enabled: DockSettings.dockEnabled

    // ---- Docks ---------------------------------------------------------------

    // The main screen always has a dock; the others unless switched off.
    readonly property var dockScreens: enabled
        ? Screens.names.filter(name => name === Screens.mainScreen || !DockSettings.hiddenScreens.includes(name))
        : []
    onDockScreensChanged: syncDocks()

    // Updated row by row, so plugging in a screen leaves the other docks alone.
    property ListModel dockModel: ListModel {}
    function syncDocks() {
        for (let i = dockModel.count - 1; i >= 0; --i) {
            if (!dockScreens.includes(dockModel.get(i).name)) {
                dockModel.remove(i);
            }
        }
        const present = [];
        for (let i = 0; i < dockModel.count; ++i) {
            present.push(dockModel.get(i).name);
        }
        for (const name of dockScreens) {
            if (!present.includes(name)) {
                dockModel.append({ name: name });
            }
        }
    }

    property Instantiator docks: Instantiator {
        model: application.dockModel
        delegate: Dock {
            required property string name
            screenName: name
            app: application
        }
        // A screen was plugged in: its dock takes the order the others have.
        onObjectAdded: (index, dock) => Qt.callLater(application.joinOrder, dock)
    }

    // A dock's edge is fixed when its surface is made: on another edge, the docks
    // are made anew.
    readonly property int screenEdge: DockSettings.screenEdge
    onScreenEdgeChanged: {
        if (dockModel.count === 0) {
            return;
        }
        if (launcherOpen) {
            launcherWindow.close();
        }
        dockModel.clear();
        syncDocks();
    }

    // ---- One order on every dock ----------------------------------------------

    // Only while every dock shows every app. With each showing its own screen's
    // apps the lists differ, and each keeps its own order.
    function shareOrder(source) {
        if (DockSettings.screenAppsOnly || !source) {
            return;
        }
        const keys = source.appOrder();
        for (const dock of dockList()) {
            if (dock !== source) {
                dock.takeOrder(keys);
            }
        }
    }

    function joinOrder(dock) {
        const source = dockList().find(other => other !== dock);
        if (!DockSettings.screenAppsOnly && source) {
            dock.takeOrder(source.appOrder());
        }
    }

    // Back to every app everywhere: the main screen's order wins.
    property Connections orderConnections: Connections {
        target: DockSettings
        function onScreenAppsOnlyChanged() {
            Qt.callLater(application.shareOrder, application.dockList()[0]);
        }
    }

    // The main screen's dock first.
    function dockList() {
        const list = [];
        for (let i = 0; i < docks.count; ++i) {
            const dock = docks.objectAt(i);
            if (dock) {
                list.push(dock);
            }
        }
        list.sort((a, b) => (b.screenName === Screens.mainScreen) - (a.screenName === Screens.mainScreen));
        return list;
    }

    // ---- App launcher ----------------------------------------------------------

    property var launcherWindow: null
    readonly property bool launcherOpen: launcherWindow !== null && launcherWindow.opened

    // The launcher takes some fifty megabytes while it is open. Shut for 20 seconds,
    // it lets go of its contents (view, search, app list: most of that). The window
    // itself stays for five minutes more: making a window is what costs a visible
    // hitch on the next opening (about 100 ms, and the card pops in), making the
    // contents is not. After five minutes the window goes too.
    function releaseLauncher() {
        if (launcherWindow && !launcherWindow.opened && !launcherWindow.visible) {
            launcherWindow.releaseContent();
            AppLauncher.releaseApps();
            DockApp.trimMemorySoon();
        }
    }
    function destroyLauncher() {
        if (launcherWindow && !launcherWindow.opened && !launcherWindow.visible) {
            launcherWindow.destroy();
            launcherWindow = null;
            DockApp.trimMemorySoon();
        }
    }
    property Timer launcherIdle: Timer {
        interval: 20000
        onTriggered: application.releaseLauncher()
    }
    property Timer launcherLongIdle: Timer {
        interval: 300000
        onTriggered: application.destroyLauncher()
    }
    property Connections launcherVisibility: Connections {
        target: application.launcherWindow
        function onVisibleChanged() {
            if (application.launcherWindow.visible) {
                application.launcherIdle.stop();
                application.launcherLongIdle.stop();
            } else {
                application.launcherIdle.restart();
                application.launcherLongIdle.restart();
            }
        }
    }

    // From a dock's button: on that dock's screen. From the Super key or the
    // command line (no dock): on the screen the user is working on.
    function toggleLauncher(dock) {
        if (!enabled) {
            return;
        }
        if (launcherOpen) {
            launcherWindow.close();
            return;
        }
        if (!launcherWindow) {
            launcherWindow = launcherComponent.createObject(null);
        }
        const screen = dock ? dock.screenName : "";
        // Still closing on another screen: a window that is up cannot move.
        if (launcherWindow.visible && launcherWindow.screenName !== screen) {
            launcherWindow.hideNow();
        }
        if (!launcherWindow.visible) {
            launcherWindow.screenName = screen;
        }
        // Opened by the keyboard, KWin picks the screen: keep clear of the
        // largest dock, since screens can have their own sizes.
        const spaces = (dock ? [dock] : dockList()).map(other => other.restThickness + other.edgeOffset);
        launcherWindow.dockEdge = DockSettings.screenEdge;
        launcherWindow.dockSpace = Math.max(0, ...spaces) + Kirigami.Units.largeSpacing;
        launcherWindow.open();
    }

    // Where the launcher grows from: the button on that screen's dock.
    function launcherButtonPos(screen) {
        const list = dockList();
        const dock = list.find(other => other.screenName === screen) ?? list[0];
        return dock ? dock.launcherButtonPos() : -1;
    }

    property Component launcherComponent: Component {
        Launcher {
            buttonPos: screen => application.launcherButtonPos(screen)
        }
    }

    // ---- Settings window ---------------------------------------------------------

    property var settingsWindow: null

    function openSettings() {
        if (!settingsWindow) {
            settingsWindow = settingsComponent.createObject(application);
        }
        settingsWindow.show();
        settingsWindow.raise();
        settingsWindow.requestActivate();
    }

    property Component settingsComponent: Component {
        SettingsWindow {}
    }

    // ---- Command line -------------------------------------------------------------

    // `powerdock --preview <name>`: open an app's card without the pointer.
    function showPreview(name) {
        if (!DockSettings.showPreviews) {
            console.warn("Window previews are turned off in Dock Settings.");
            return;
        }
        if (!dockList().some(dock => dock.showPreview(name))) {
            console.warn("No running app matches", name);
        }
    }

    // ---- Super key and on/off --------------------------------------------------

    readonly property bool wantsSuperKey: enabled && DockSettings.launcherOnSuperKey
    onWantsSuperKeyChanged: AppLauncher.setSuperKeyEnabled(wantsSuperKey)

    // Super+1 to 9: the same as clicking the first nine apps of the main screen's dock.
    readonly property bool wantsAppKeys: enabled && DockSettings.appsOnSuperNumber
    onWantsAppKeysChanged: AppKeys.setEnabled(wantsAppKeys)

    property Connections appKeyConnections: Connections {
        target: AppKeys
        function onPressed(number) {
            const dock = application.dockList()[0];
            if (dock) {
                dock.openAppNumber(number);
            }
        }
    }

    onEnabledChanged: {
        if (!enabled && launcherOpen) {
            launcherWindow.close();
        }
    }

    property Connections menuConnections: Connections {
        target: DockMenus
        function onSettingsRequested() {
            application.openSettings();
        }
    }

    property Connections launcherConnections: Connections {
        target: AppLauncher
        function onToggleRequested() {
            application.toggleLauncher(null);
        }
    }

    // Start-up leaves freed memory behind (parsing, first layouts).
    property Timer startupTrim: Timer {
        interval: 8000
        running: true
        onTriggered: DockApp.trimMemorySoon()
    }

    Component.onCompleted: {
        AppLauncher.setSuperKeyEnabled(wantsSuperKey);
        AppKeys.setEnabled(wantsAppKeys);
        syncDocks();
    }
}
