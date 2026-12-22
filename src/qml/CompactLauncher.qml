// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PlasmaComponents
import io.github.haseeb3011.powerdock

import "Categories.js" as Categories

// The compact panel above the dock, or beside one on a side edge: search, favorites with folders, recent
// files, the session buttons, and a list of every app.
Item {
    id: view

    required property var launcher

    readonly property var blurItems: [card]
    readonly property bool searching: search.text !== ""
    property bool allApps: false
    // A popup is up (a folder, or a category): it has the keyboard then.
    readonly property bool folderOpen: tiles.popupVisible || (boxes.item?.popupVisible ?? false)

    // All apps as boxes per category, or as a list under a row of categories.
    readonly property bool byCategory: DockSettings.allAppsView === 1
    readonly property var groups: allApps && !byCategory ? Categories.groups(AppLauncher.apps, i18nc("@title apps of no other category", "Other"), []) : []
    // The category the list is narrowed to, or "".
    property string category: ""
    onGroupsChanged: if (category !== "" && !groups.some(group => group.name === category)) category = ""
    onCategoryChanged: appList.item?.reset()

    // At once, as the launcher goes.
    function closeFolder() {
        tiles.close();
        boxes.item?.close();
    }

    function reset() {
        search.text = "";
        allApps = false;
        category = "";
        boxes.item?.reset();
        tiles.reset();
        appList.item?.reset();
        favoritesArea.contentY = 0;
    }

    function focusSearch() {
        search.take();
    }

    function showAllApps(show) {
        allApps = show;
        category = "";
        boxes.item?.reset();
        appList.item?.reset();
        focusSearch();
    }

    // Escape steps back one level before it closes the launcher.
    function back() {
        if (searching) {
            search.text = "";
        } else if (tiles.openFolder >= 0 && !allApps) {
            tiles.openFolder = -1;
        } else if (allApps && boxes.item?.back()) {
            return;
        } else if (allApps) {
            showAllApps(false);
        } else {
            launcher.close();
        }
    }

    // Grows out of the dock's launcher button, and shrinks back into it.
    Item {
        id: panel

        width: Math.min(Kirigami.Units.gridUnit * 36,
                        view.width - (view.launcher.besideDock ? view.launcher.dockSpace : 0) - Kirigami.Units.gridUnit * 2)
        height: Math.min(Kirigami.Units.gridUnit * 33, view.height - view.launcher.bottomOffset - Kirigami.Units.gridUnit * 2)
        // Above a bottom dock in the middle; beside a side dock, near its button.
        x: !view.launcher.besideDock ? Math.round((view.width - width) / 2)
           : view.launcher.dockEdge === 2 ? view.width - view.launcher.dockSpace - width : view.launcher.dockSpace
        y: {
            if (!view.launcher.besideDock) {
                return view.height - view.launcher.bottomOffset - height;
            }
            const near = view.launcher.originAlong < 0 ? (view.height - height) / 2
                                                       : view.launcher.originAlong - Kirigami.Units.gridUnit * 3;
            return Math.round(Math.max(Kirigami.Units.gridUnit, Math.min(view.height - height - Kirigami.Units.gridUnit, near)));
        }
        onXChanged: view.launcher.scheduleEffectsUpdate()
        onYChanged: view.launcher.scheduleEffectsUpdate()
        opacity: Math.min(1, view.launcher.shown * 2.2)
        transform: Scale {
            readonly property real along: view.launcher.originAlong
            origin.x: view.launcher.besideDock
                      ? (view.launcher.dockEdge === 2 ? panel.width + Kirigami.Units.largeSpacing : -Kirigami.Units.largeSpacing)
                      : along < 0 ? panel.width / 2 : along - panel.x
            origin.y: !view.launcher.besideDock ? panel.height + Kirigami.Units.largeSpacing
                      : along < 0 ? panel.height / 2 : along - panel.y
            xScale: 0.35 + 0.65 * view.launcher.shown
            yScale: xScale
        }

        KSvg.FrameSvgItem {
            anchors {
                fill: card
                topMargin: -margins.top
                leftMargin: -margins.left
                rightMargin: -margins.right
                bottomMargin: -margins.bottom
            }
            imagePath: "dialogs/background"
            prefix: "shadow"
        }

        KSvg.FrameSvgItem {
            id: card
            anchors.fill: parent
            imagePath: "dialogs/background"

            // Swallow clicks on the card's empty areas. Its outer rim is beyond the
            // open folder's own catcher, and closes the folder all the same.
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        view.launcher.showBackgroundMenu(this, Qt.point(mouse.x, mouse.y));
                    } else if (tiles.openFolder >= 0) {
                        tiles.openFolder = -1;
                    } else {
                        view.focusSearch();
                    }
                }
            }

            Item {
                id: content
                // While the panel grows or shrinks, it is drawn once and then
                // scaled: text drawn at every size breaks up (BUG-052).
                layer.enabled: view.launcher.shown < 1
                layer.smooth: true
                anchors {
                    fill: parent
                    leftMargin: card.margins.left + Kirigami.Units.largeSpacing
                    rightMargin: card.margins.right + Kirigami.Units.largeSpacing
                    topMargin: card.margins.top + Kirigami.Units.largeSpacing
                    bottomMargin: card.margins.bottom + Kirigami.Units.largeSpacing
                }

                SearchField {
                    id: search
                    width: parent.width
                    height: implicitHeight
                    onTextChanged: {
                        view.launcher.searchFor(text);
                        if (text !== "") {
                            tiles.openFolder = -1;
                        }
                    }
                    onNavigate: (columns, rows) => {
                        if (view.searching) {
                            results.step(rows || columns);
                        } else if (view.allApps && view.byCategory) {
                            boxes.item?.navigate(columns, rows);
                        } else if (view.allApps && rows === 0) {
                            categoryBar.step(columns);
                        } else if (view.allApps) {
                            appList.item?.step(rows);
                            appList.item?.positionViewAtIndex(appList.item.currentIndex, ListView.Contain);
                        } else {
                            tiles.navigate(columns, rows);
                            favoritesArea.showCurrent();
                        }
                    }
                    onAccepted: {
                        if (view.searching) {
                            results.activate();
                        } else if (view.allApps && view.byCategory) {
                            boxes.item?.activate();
                        } else if (view.allApps) {
                            appList.item?.activate();
                        } else {
                            tiles.activate();
                        }
                    }
                    onEscaped: view.back()
                }

                SectionHeader {
                    id: header
                    // The page title, a step above the list headings.
                    level: 4
                    textOpacity: 1
                    anchors.top: search.bottom
                    width: parent.width
                    height: visible ? implicitHeight : 0
                    visible: !view.searching
                    text: view.allApps ? i18nc("@title", "All apps") : i18nc("@title", "Favorites")

                    ViewButton {
                        visible: view.allApps
                        launcher: view.launcher
                    }
                    FlatButton {
                        Layout.preferredWidth: toggleLabel.implicitWidth + Kirigami.Units.largeSpacing * 2
                        Layout.preferredHeight: Kirigami.Units.gridUnit * 1.8
                        onClicked: view.showAllApps(!view.allApps)

                        LauncherLabel {
                            id: toggleLabel
                            anchors.centerIn: parent
                            text: view.allApps ? i18nc("@action:button", "‹ Back") : i18nc("@action:button", "All apps ›")
                        }
                    }
                }

                Item {
                    id: body
                    anchors {
                        top: header.bottom
                        bottom: footer.top
                        left: parent.left
                        right: parent.right
                        topMargin: Kirigami.Units.smallSpacing
                        bottomMargin: Kirigami.Units.largeSpacing
                    }

                    SearchResults {
                        id: results
                        anchors.fill: parent
                        visible: view.searching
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

                    CategoryBar {
                        id: categoryBar
                        width: parent.width
                        visible: !view.searching && view.allApps && !view.byCategory
                        names: view.groups.map(group => group.name)
                        current: view.category
                        onPicked: name => {
                            view.category = name;
                            view.focusSearch();
                        }
                    }

                    // Made when first shown.
                    Loader {
                        id: boxes
                        property bool made: false
                        readonly property bool wanted: view.allApps && view.byCategory
                        onWantedChanged: if (wanted) made = true
                        anchors.fill: parent
                        active: made || wanted
                        visible: !view.searching && wanted
                        sourceComponent: CategoryGrid {
                            apps: AppLauncher.apps
                            columns: 4
                            cardSize: Math.floor((width - barWidth - Kirigami.Units.largeSpacing * 3) / 4)
                            overlay: folderLayer
                            onLaunched: appId => view.launcher.launch(appId)
                            onMenuRequested: (appId, item, position) => view.launcher.showMenu(appId, null, item, position)
                            onTyped: text => {
                                search.text += text;
                                view.focusSearch();
                            }
                        }
                    }

                    // Made when first shown, too: it is most of what there is in here.
                    Loader {
                        id: appList
                        property bool made: false
                        readonly property bool wanted: view.allApps && !view.byCategory
                        onWantedChanged: if (wanted) made = true
                        anchors.fill: parent
                        anchors.topMargin: categoryBar.height + Kirigami.Units.smallSpacing
                        active: made || wanted
                        visible: !view.searching && wanted
                        sourceComponent: AppList {
                            apps: view.category === "" ? AppLauncher.apps : Categories.within(AppLauncher.apps, view.groups, view.category)
                            onLaunched: appId => view.launcher.launch(appId)
                            onMenuRequested: (appId, item, position) => view.launcher.showMenu(appId, null, item, position)
                        }
                    }

                    Item {
                        anchors.fill: parent
                        visible: !view.searching && !view.allApps

                        Flickable {
                            id: favoritesArea

                            function showCurrent() {
                                if (tiles.currentIndex < 0) {
                                    return;
                                }
                                const top = Math.floor(tiles.currentIndex / tiles.columns) * tiles.cellHeight;
                                contentY = Math.max(top + tiles.cellHeight - height, Math.min(contentY, top));
                                returnToBounds();
                            }

                            anchors {
                                top: parent.top
                                left: parent.left
                                right: parent.right
                                bottom: recent.top
                            }
                            clip: true
                            contentHeight: tiles.implicitHeight
                            boundsBehavior: Flickable.StopAtBounds
                            QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {
                                leftInset: 0
                                rightInset: 0
                            }
                            // Dragging a tile must not scroll the view.
                            interactive: contentHeight > height && !tiles.drag

                            FavoritesGrid {
                                id: tiles
                                width: favoritesArea.width
                                height: Math.max(implicitHeight, favoritesArea.height)
                                entries: view.launcher.entries
                                overlay: folderLayer
                                arrival: (order, count) => view.launcher.arrival(order, count)
                                favorites: view.launcher.favoritesByKey
                                onEdited: layout => view.launcher.saveLayout(layout)
                                onActivated: key => view.launcher.openFavorite(key)
                                onNameFieldLeft: view.focusSearch()
                                // Typed while the folder had the keyboard: added to what
                                // is there, as it has it until it has shrunk away (BUG-055).
                                onTyped: text => {
                                    search.text += text;
                                    view.focusSearch();
                                }
                                onMenuRequested: (key, folder, index, item, position) => {
                                    view.launcher.showMenu(tiles.favorites[key]?.appId ?? "",
                                        { key: key, folder: folder, index: index, grid: tiles }, item, position);
                                }
                            }
                        }

                        LauncherLabel {
                            anchors.centerIn: favoritesArea
                            width: favoritesArea.width - Kirigami.Units.gridUnit * 4
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.Wrap
                            visible: view.launcher.entries.length === 0
                            text: i18nc("@info", "No favorites yet. Right-click an app under All apps to add it.")
                            opacity: 0.6
                        }

                        Column {
                            id: recent
                            anchors.bottom: parent.bottom
                            width: parent.width
                            visible: RecentFiles.items.length > 0
                            height: visible ? implicitHeight : 0

                            SectionHeader {
                                width: parent.width
                                text: i18nc("@title", "Recent")
                            }
                            Grid {
                                columns: 2
                                width: parent.width

                                Repeater {
                                    model: RecentFiles.items
                                    delegate: Item {
                                        id: file
                                        required property var modelData
                                        width: Math.floor(recent.width / 2)
                                        height: Kirigami.Units.gridUnit * 2.6

                                        ItemFrame {
                                            anchors.fill: parent
                                            shown: fileArea.containsMouse
                                        }
                                        Kirigami.Icon {
                                            id: fileIcon
                                            x: Kirigami.Units.largeSpacing
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: Kirigami.Units.iconSizes.medium
                                            height: width
                                            source: file.modelData.icon
                                        }
                                        Column {
                                            anchors {
                                                left: fileIcon.right
                                                right: parent.right
                                                margins: Kirigami.Units.largeSpacing
                                                verticalCenter: parent.verticalCenter
                                            }
                                            LauncherLabel {
                                                width: parent.width
                                                text: file.modelData.name
                                                elide: Text.ElideMiddle
                                            }
                                            LauncherLabel {
                                                width: parent.width
                                                text: file.modelData.when
                                                opacity: 0.6
                                                font: Kirigami.Theme.smallFont
                                            }
                                        }
                                        MouseArea {
                                            id: fileArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: {
                                                view.launcher.close();
                                                RecentFiles.open(file.modelData.url);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Item {
                    id: footer
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: power.height

                    Item {
                        id: avatar
                        visible: !power.grouped
                        x: Kirigami.Units.smallSpacing
                        anchors.verticalCenter: parent.verticalCenter
                        width: Kirigami.Units.iconSizes.medium
                        height: width

                        Kirigami.ShadowedImage {
                            anchors.fill: parent
                            visible: AppLauncher.userPicture !== ""
                            source: AppLauncher.userPicture
                            radius: width / 2
                        }
                        Kirigami.Icon {
                            anchors.fill: parent
                            visible: AppLauncher.userPicture === ""
                            source: "user-identity"
                        }
                    }
                    LauncherLabel {
                        visible: !power.grouped
                        anchors {
                            left: avatar.right
                            right: power.left
                            margins: Kirigami.Units.largeSpacing
                            verticalCenter: parent.verticalCenter
                        }
                        text: AppLauncher.userName
                    }
                    // Windows 11 style: the name is a button for the account settings.
                    ProfileButton {
                        visible: power.grouped
                        anchors {
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                        }
                        // Only as wide as the name needs (a long one is cut short
                        // before the Power button), so the highlight hugs it.
                        width: Math.min(implicitWidth, parent.width - power.width - Kirigami.Units.largeSpacing)
                        onClicked: {
                            view.launcher.close();
                            AppLauncher.accountSettings();
                        }
                    }
                    PowerButtons {
                        id: power
                        anchors.right: parent.right
                        nameBeside: grouped
                        onChosen: view.launcher.close()
                    }
                }
            }

            // For an open folder: what closes it and a dragged icon, over the card.
            Item {
                id: folderLayer
                anchors.fill: parent
                anchors.leftMargin: card.margins.left
                anchors.rightMargin: card.margins.right
                anchors.topMargin: card.margins.top
                anchors.bottomMargin: card.margins.bottom
            }
        }
    }
}
