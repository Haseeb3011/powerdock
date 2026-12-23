// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.iconthemes as KIconThemes
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

import "ScreenValues.js" as ScreenValues

// Dock settings: pages in a sidebar, and a search through all of them (ADR-101). Every
// setting is one SettingRow, written once; a page and a search only decide which rows
// are seen. Every change applies (and is saved) immediately.
Kirigami.ApplicationWindow {
    id: settingsWindow

    title: i18nc("@title:window", "Dock Settings")
    width: Kirigami.Units.gridUnit * 43
    height: Kirigami.Units.gridUnit * 29
    minimumWidth: Kirigami.Units.gridUnit * 40
    minimumHeight: Kirigami.Units.gridUnit * 20

    // A normal top-level window, not a child of the dock's layer surface.
    transientParent: null

    pageStack.globalToolBar.style: Kirigami.ApplicationHeaderStyle.None

    property string currentPage: "general"
    readonly property string query: searchField.text.trim()
    readonly property bool severalScreens: Screens.list.length > 1

    readonly property var pages: [
        { id: "general", text: i18nc("@title settings page", "General"), icon: "configure" },
        { id: "dock", text: i18nc("@title settings page", "Dock"), icon: "preferences-desktop-display" },
        { id: "look", text: i18nc("@title settings page", "Look"), icon: "preferences-desktop-theme-global" },
        { id: "apps", text: i18nc("@title settings page", "Apps"), icon: "preferences-system-windows" },
        { id: "launcher", text: i18nc("@title settings page", "Launcher"), icon: "view-app-grid-symbolic" }
    ].concat(severalScreens ? [{ id: "screens", text: i18nc("@title settings page", "Screens"), icon: "video-display" }] : [])

    onSeveralScreensChanged: {
        if (!severalScreens && currentPage === "screens") {
            currentPage = "general";
        }
    }
    onCurrentPageChanged: scrollTo(0)
    onQueryChanged: scrollTo(0)

    function pageTitle(id) {
        return pages.find(page => page.id === id)?.text ?? "";
    }

    function save() {
        DockSettings.save();
    }

    function scrollTo(y) {
        const view = scroll.contentItem;
        view.contentY = Math.max(0, Math.min(y, view.contentHeight - view.height));
    }

    // Whether the dock hides on any screen: the settings about hiding then count.
    readonly property bool anyHides: DockSettings.hideMode !== 0 || Screens.names.some(name => {
        const own = ScreenValues.value(DockSettings.screenHideModes, name);
        return own !== "" && own !== "AlwaysVisible";
    })

    // When the dock hides, in the order offered: HideMode in powerdocksettings.kcfg.
    readonly property var hideModes: [
        { value: 2, name: "DodgeWindows", text: i18nc("@item:inlistbox hide the dock", "When a window covers it") },
        { value: 3, name: "DodgeActiveWindow", text: i18nc("@item:inlistbox hide the dock", "When the active window covers it") },
        { value: 1, name: "AutoHide", text: i18nc("@item:inlistbox hide the dock", "Until the pointer is at the edge") },
        { value: 0, name: "AlwaysVisible", text: i18nc("@item:inlistbox hide the dock", "Never") }
    ]

    component SwitchRow: SettingRow {
        id: switchRow
        property bool checked
        signal toggled(bool on)

        QQC2.Switch {
            Accessible.name: switchRow.title
            checked: switchRow.checked
            onToggled: switchRow.toggled(checked)
        }
    }

    // A slider with its value written beside it. It steps by itself: given a stepSize,
    // Plasma's slider draws a tick for every step.
    component SliderRow: SettingRow {
        id: sliderRow
        property alias from: slider.from
        property alias to: slider.to
        property real stepSize: 1
        property real value
        property string valueText
        signal moved(real value)

        // The step nearest to a value; two decimals, so that 1.8 stays 1.8.
        function stepped(value) {
            const near = from + Math.round((value - from) / stepSize) * stepSize;
            return Number(Math.max(from, Math.min(to, near)).toFixed(2));
        }

        function choose(value) {
            const wanted = stepped(value);
            if (wanted !== stepped(sliderRow.value)) {
                moved(wanted);
            }
        }

        QQC2.Slider {
            id: slider
            Accessible.name: sliderRow.title
            Layout.preferredWidth: Kirigami.Units.gridUnit * 11
            value: sliderRow.value
            onMoved: sliderRow.choose(value)
            // Let go of between two steps, it settles on the one that was chosen.
            onPressedChanged: {
                if (!pressed) {
                    value = Qt.binding(() => sliderRow.value);
                }
            }

            Keys.priority: Keys.BeforeItem
            Keys.onPressed: event => {
                const step = sliderRow.stepSize * (mirrored ? -1 : 1);
                switch (event.key) {
                case Qt.Key_Left: sliderRow.choose(sliderRow.value - step); break;
                case Qt.Key_Right: sliderRow.choose(sliderRow.value + step); break;
                case Qt.Key_Down: sliderRow.choose(sliderRow.value - sliderRow.stepSize); break;
                case Qt.Key_Up: sliderRow.choose(sliderRow.value + sliderRow.stepSize); break;
                case Qt.Key_Home: sliderRow.choose(from); break;
                case Qt.Key_End: sliderRow.choose(to); break;
                default: return;
                }
                event.accepted = true;
            }

            // The wheel scrolls the page, it doesn't change what it passes over (BUG-095, 110).
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                onWheel: wheel => sliderRow.group.view.scrollBy(-wheel.angleDelta.y)
            }
        }
        QQC2.Label {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 3.5
            horizontalAlignment: Text.AlignRight
            text: sliderRow.valueText
        }
    }

    // A few choices side by side, all in sight.
    component ButtonsRow: SettingRow {
        id: buttonsRow
        property var choices: []
        property int current
        signal chosen(int index)

        Repeater {
            model: buttonsRow.choices
            delegate: QQC2.Button {
                required property string modelData
                required property int index
                text: modelData
                checkable: true
                autoExclusive: true
                checked: index === buttonsRow.current
                onClicked: buttonsRow.chosen(index)
            }
        }
    }

    component ListRow: SettingRow {
        id: listRow
        property var choices: []
        property int current
        signal chosen(int index)

        QQC2.ComboBox {
            id: box
            Accessible.name: listRow.title
            wheelEnabled: false // the page scrolls; a value under the pointer stays
            Layout.preferredWidth: Kirigami.Units.gridUnit * 15
            model: listRow.choices
            currentIndex: listRow.current
            // A new list starts at the top again.
            onModelChanged: currentIndex = Qt.binding(() => listRow.current)
            onActivated: index => listRow.chosen(index)
        }
    }

    component DelayBox: QQC2.SpinBox {
        wheelEnabled: false // the page scrolls; a value under the pointer stays
        textFromValue: (value, locale) => i18nc("@label time in milliseconds", "%1 ms", value)
        valueFromText: (text, locale) => parseInt(text) || 0
    }

    function scrollBy(distance) {
        scrollTo(scroll.contentItem.contentY + distance);
    }

    // Plasma's own icon picker: theme icons or an image file.
    KIconThemes.IconDialog {
        id: iconDialog

        // Both signals: picking the same name again only accepts.
        function apply() {
            if (iconName !== "") {
                DockSettings.launcherIcon = iconName;
                settingsWindow.save();
            }
        }
        onIconNameChanged: apply()
        onAccepted: apply()
    }

    Kirigami.PromptDialog {
        id: resetDialog
        title: i18nc("@title:window", "Reset to Defaults")
        subtitle: i18nc("@info", "Every setting goes back to its default. The pinned apps stay.")
        standardButtons: Kirigami.Dialog.Ok | Kirigami.Dialog.Cancel
        onAccepted: DockApp.resetToDefaults()
    }

    pageStack.initialPage: Kirigami.Page {
        padding: 0

        RowLayout {
            anchors.fill: parent
            spacing: 0

            // ---- Sidebar -----------------------------------------------------

            QQC2.Pane {
                Layout.fillHeight: true
                Layout.preferredWidth: Kirigami.Units.gridUnit * 11
                padding: 0
                Kirigami.Theme.colorSet: Kirigami.Theme.View
                Kirigami.Theme.inherit: false
                background: Rectangle {
                    color: Kirigami.Theme.backgroundColor
                }

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    Kirigami.SearchField {
                        id: searchField
                        Layout.fillWidth: true
                        Layout.margins: Kirigami.Units.smallSpacing * 1.5
                        Keys.onEscapePressed: clear()
                    }

                    ListView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        model: settingsWindow.pages
                        delegate: QQC2.ItemDelegate {
                            required property var modelData
                            width: ListView.view.width
                            text: modelData.text
                            icon.name: modelData.icon
                            highlighted: settingsWindow.query === "" && settingsWindow.currentPage === modelData.id
                            onClicked: {
                                searchField.clear();
                                settingsWindow.currentPage = modelData.id;
                            }
                        }
                    }
                }
            }

            Kirigami.Separator {
                Layout.fillHeight: true
            }

            // ---- The settings ------------------------------------------------

            QQC2.ScrollView {
                id: scroll
                readonly property int margin: Kirigami.Units.largeSpacing * 2

                Layout.fillWidth: true
                Layout.fillHeight: true
                contentWidth: availableWidth
                contentHeight: content.implicitHeight + 2 * margin

                ColumnLayout {
                    id: content
                    x: Math.round((scroll.availableWidth - width) / 2)
                    y: scroll.margin
                    width: Math.min(scroll.availableWidth - 2 * scroll.margin, Kirigami.Units.gridUnit * 40)
                    spacing: Kirigami.Units.largeSpacing

                    readonly property bool nothingFound: settingsWindow.query !== ""
                        && !Array.from(children).some(group => group.firstShown)

                    Kirigami.Heading {
                        Layout.fillWidth: true
                        level: 2
                        elide: Text.ElideRight
                        text: settingsWindow.query === "" ? settingsWindow.pageTitle(settingsWindow.currentPage)
                                                          : i18nc("@title", "Search Results")
                    }

                    Kirigami.PlaceholderMessage {
                        Layout.fillWidth: true
                        Layout.topMargin: Kirigami.Units.gridUnit * 4
                        visible: content.nothingFound
                        icon.name: "search-symbolic"
                        text: i18nc("@info", "No settings found")
                    }

                    // ---- General ---------------------------------------------

                    SettingsGroup {
                        view: settingsWindow
                        page: "general"

                        SwitchRow {
                            title: i18nc("@option:check", "Show PowerDock")
                            note: DockSettings.dockEnabled ? ""
                                : i18nc("@info", "Closing this window quits PowerDock. To turn it on again, open PowerDock from the application menu.")
                            words: i18nc("@info other words for a setting, for the search", "on off enable disable quit")
                            checked: DockSettings.dockEnabled
                            onToggled: on => {
                                DockSettings.dockEnabled = on;
                                settingsWindow.save();
                            }
                        }
                        SwitchRow {
                            title: i18nc("@option:check", "Start at login")
                            words: i18nc("@info other words for a setting, for the search", "autostart log in boot startup")
                            checked: DockApp.startAtLogin
                            onToggled: on => DockApp.startAtLogin = on
                        }
                    }

                    SettingsGroup {
                        view: settingsWindow
                        page: "general"

                        SettingRow {
                            title: i18nc("@info %1 is a number like 0.4.0", "Version %1", DockApp.version)
                            words: i18nc("@info other words for a setting, for the search", "about update website github help")
                            QQC2.Button {
                                icon.name: "internet-services"
                                text: i18nc("@action:button", "Project Page")
                                onClicked: Qt.openUrlExternally("https://github.com/Haseeb3011/powerdock")
                            }
                        }
                        SettingRow {
                            title: i18nc("@label", "Reset every setting")
                            words: i18nc("@info other words for a setting, for the search", "defaults restore")
                            QQC2.Button {
                                icon.name: "edit-reset"
                                text: i18nc("@action:button", "Reset…")
                                onClicked: resetDialog.open()
                            }
                        }
                    }

                    // ---- Dock ------------------------------------------------

                    SettingsGroup {
                        view: settingsWindow
                        page: "dock"
                        title: i18nc("@title:group", "Position")

                        ButtonsRow {
                            // Left, bottom, right, as on the screen; ScreenEdge has the bottom first.
                            readonly property var edges: [1, 0, 2]
                            title: i18nc("@label", "Screen edge")
                            words: i18nc("@info other words for a setting, for the search", "side place vertical")
                            choices: [
                                i18nc("@option:radio screen edge", "Left"),
                                i18nc("@option:radio screen edge", "Bottom"),
                                i18nc("@option:radio screen edge", "Right")
                            ]
                            current: edges.indexOf(DockSettings.screenEdge)
                            onChosen: index => {
                                DockSettings.screenEdge = edges[index];
                                settingsWindow.save();
                            }
                        }
                        ListRow {
                            title: i18nc("@label:listbox", "Hide the dock")
                            words: i18nc("@info other words for a setting, for the search", "visibility autohide auto-hide dodge always visible")
                            choices: settingsWindow.hideModes.map(mode => mode.text)
                            current: settingsWindow.hideModes.findIndex(mode => mode.value === DockSettings.hideMode)
                            onChosen: index => {
                                DockSettings.hideMode = settingsWindow.hideModes[index].value;
                                settingsWindow.save();
                            }
                        }
                        SettingRow {
                            title: i18nc("@label", "Hiding delay")
                            words: i18nc("@info other words for a setting, for the search", "autohide auto-hide show after hide after wait time ms")
                            available: settingsWindow.anyHides

                            QQC2.Label {
                                text: i18nc("@label:spinbox delay before a hidden dock shows", "Show")
                            }
                            DelayBox {
                                Accessible.name: i18nc("@label:spinbox", "Delay before the dock shows")
                                to: 1000
                                stepSize: 20
                                value: DockSettings.showDelay
                                onValueModified: {
                                    DockSettings.showDelay = value;
                                    settingsWindow.save();
                                }
                            }
                            QQC2.Label {
                                Layout.leftMargin: Kirigami.Units.largeSpacing
                                text: i18nc("@label:spinbox delay before the dock hides", "Hide")
                            }
                            DelayBox {
                                Accessible.name: i18nc("@label:spinbox", "Delay before the dock hides")
                                to: 3000
                                stepSize: 100
                                value: DockSettings.hideDelay
                                onValueModified: {
                                    DockSettings.hideDelay = value;
                                    settingsWindow.save();
                                }
                            }
                        }
                    }

                    SettingsGroup {
                        view: settingsWindow
                        page: "dock"
                        title: i18nc("@title:group", "Contents")

                        SettingRow {
                            title: i18nc("@label followed by checkboxes", "Show in the dock")
                            controlSpacing: Kirigami.Units.largeSpacing
                            words: i18nc("@info other words for a setting, for the search", "launcher button recent apps recently used trash bin")

                            QQC2.CheckBox {
                                text: i18nc("@option:check", "Launcher button")
                                checked: DockSettings.showLauncher
                                onToggled: {
                                    DockSettings.showLauncher = checked;
                                    settingsWindow.save();
                                }
                            }
                            QQC2.CheckBox {
                                text: i18nc("@option:check", "Recent apps")
                                checked: DockSettings.showRecentApps
                                onToggled: {
                                    DockSettings.showRecentApps = checked;
                                    if (!checked) {
                                        DockSettings.recentApps = []; // off: nothing is kept
                                    }
                                    settingsWindow.save();
                                }
                            }
                            QQC2.CheckBox {
                                text: i18nc("@option:check", "Trash")
                                checked: DockSettings.showTrash
                                onToggled: {
                                    DockSettings.showTrash = checked;
                                    settingsWindow.save();
                                }
                            }
                        }
                    }

                    // ---- Look ------------------------------------------------

                    SettingsGroup {
                        view: settingsWindow
                        page: "look"
                        title: i18nc("@title:group", "Size")

                        SliderRow {
                            title: i18nc("@label:slider", "Icon size")
                            words: i18nc("@info other words for a setting, for the search", "bigger smaller")
                            from: 24
                            to: 128
                            stepSize: 4
                            value: DockSettings.iconSize
                            valueText: i18nc("@label size in pixels", "%1 px", DockSettings.iconSize)
                            onMoved: value => {
                                DockSettings.iconSize = value;
                                settingsWindow.save();
                            }
                        }
                        // Chosen in pixels, kept as a share of the icon size, so it grows with the icons.
                        SliderRow {
                            title: i18nc("@label:slider", "Space between icons")
                            words: i18nc("@info other words for a setting, for the search", "spacing gap")
                            from: 0
                            to: Math.round(DockSettings.iconSize * 0.75)
                            stepSize: 1
                            value: Math.round(DockSettings.iconSize * DockSettings.iconSpacing / 100)
                            valueText: i18nc("@label size in pixels", "%1 px", Math.round(value))
                            onMoved: value => {
                                DockSettings.iconSpacing = value / DockSettings.iconSize * 100;
                                settingsWindow.save();
                            }
                        }
                        SliderRow {
                            title: i18nc("@label:slider", "Space to the screen edge")
                            words: i18nc("@info other words for a setting, for the search", "distance floating gap margin")
                            from: 0
                            to: 64
                            stepSize: 1
                            value: DockSettings.floatingGap
                            valueText: i18nc("@label size in pixels", "%1 px", DockSettings.floatingGap)
                            onMoved: value => {
                                DockSettings.floatingGap = value;
                                settingsWindow.save();
                            }
                        }
                    }

                    SettingsGroup {
                        view: settingsWindow
                        page: "look"
                        title: i18nc("@title:group", "Zoom")

                        // The left end turns it off (Magnification) and leaves MaxZoom as it was.
                        SliderRow {
                            title: i18nc("@label:slider", "Zoom under the pointer")
                            words: i18nc("@info other words for a setting, for the search", "magnification enlarge largest size off")
                            from: 1
                            to: 3
                            stepSize: 0.1
                            value: DockSettings.magnification ? DockSettings.maxZoom : 1
                            valueText: DockSettings.magnification && DockSettings.maxZoom > 1.01
                                ? i18nc("@label zoom factor", "%1×", DockSettings.maxZoom.toFixed(1))
                                : i18nc("@label no zoom", "Off")
                            onMoved: value => {
                                const on = value > 1.05;
                                DockSettings.magnification = on;
                                if (on) {
                                    DockSettings.maxZoom = value;
                                }
                                settingsWindow.save();
                            }
                        }
                        SliderRow {
                            title: i18nc("@label:slider how many icons beside the pointer grow", "Neighbors that grow too")
                            words: i18nc("@info other words for a setting, for the search", "spread range magnification neighbours")
                            available: DockSettings.magnification
                            from: 1
                            to: 6
                            stepSize: 0.5
                            value: DockSettings.zoomRange
                            valueText: Number(DockSettings.zoomRange).toLocaleString(Qt.locale(), "f", 1)
                            onMoved: value => {
                                DockSettings.zoomRange = value;
                                settingsWindow.save();
                            }
                        }
                    }

                    SettingsGroup {
                        view: settingsWindow
                        page: "look"
                        title: i18nc("@title:group", "Effects")

                        SettingRow {
                            title: i18nc("@label followed by checkboxes", "Bounce")
                            controlSpacing: Kirigami.Units.largeSpacing
                            words: i18nc("@info other words for a setting, for the search", "animation jump opening launch attention urgent")

                            QQC2.CheckBox {
                                text: i18nc("@option:check bounce", "Opening an app")
                                checked: DockSettings.bounceOnLaunch
                                onToggled: {
                                    DockSettings.bounceOnLaunch = checked;
                                    settingsWindow.save();
                                }
                            }
                            QQC2.CheckBox {
                                text: i18nc("@option:check bounce", "Needing attention")
                                checked: DockSettings.bounceOnAttention
                                onToggled: {
                                    DockSettings.bounceOnAttention = checked;
                                    settingsWindow.save();
                                }
                            }
                        }
                        SettingRow {
                            title: i18nc("@label followed by checkboxes", "Minimizing a window")
                            controlSpacing: Kirigami.Units.largeSpacing
                            words: i18nc("@info other words for a setting, for the search", "animation ripple wave icon drop fall minimise")

                            QQC2.CheckBox {
                                text: i18nc("@option:check", "Ripple")
                                checked: DockSettings.rippleWhenMinimized
                                onToggled: {
                                    DockSettings.rippleWhenMinimized = checked;
                                    settingsWindow.save();
                                }
                            }
                            QQC2.CheckBox {
                                text: i18nc("@option:check", "Icon drop while hidden")
                                enabled: settingsWindow.anyHides
                                checked: DockSettings.dropIconWhenMinimized
                                onToggled: {
                                    DockSettings.dropIconWhenMinimized = checked;
                                    settingsWindow.save();
                                }
                            }
                        }
                        SwitchRow {
                            title: i18nc("@option:check", "Dots for open windows")
                            words: i18nc("@info other words for a setting, for the search", "indicators running apps")
                            checked: DockSettings.showIndicators
                            onToggled: on => {
                                DockSettings.showIndicators = on;
                                settingsWindow.save();
                            }
                        }
                    }

                    // ---- Apps ------------------------------------------------

                    SettingsGroup {
                        view: settingsWindow
                        page: "apps"

                        SwitchRow {
                            title: i18nc("@option:check", "Click the active app to minimize it")
                            words: i18nc("@info other words for a setting, for the search", "minimise")
                            checked: DockSettings.minimizeOnClick
                            onToggled: on => {
                                DockSettings.minimizeOnClick = on;
                                settingsWindow.save();
                            }
                        }
                        SwitchRow {
                            title: i18nc("@option:check", "Super+1 to 9 open the first nine apps")
                            words: i18nc("@info other words for a setting, for the search", "keyboard shortcut meta windows key number")
                            checked: DockSettings.appsOnSuperNumber
                            onToggled: on => {
                                DockSettings.appsOnSuperNumber = on;
                                settingsWindow.save();
                            }
                        }
                        SwitchRow {
                            title: i18nc("@option:check", "Recent files in right-click menus")
                            words: i18nc("@info other words for a setting, for the search", "documents history")
                            checked: DockSettings.recentFilesInMenu
                            onToggled: on => {
                                DockSettings.recentFilesInMenu = on;
                                settingsWindow.save();
                            }
                        }
                        SwitchRow {
                            title: i18nc("@option:check", "Only apps on the current desktop")
                            words: i18nc("@info other words for a setting, for the search", "virtual workspace")
                            checked: DockSettings.currentDesktopOnly
                            onToggled: on => {
                                DockSettings.currentDesktopOnly = on;
                                settingsWindow.save();
                            }
                        }
                    }

                    SettingsGroup {
                        view: settingsWindow
                        page: "apps"
                        title: i18nc("@title:group", "Window previews")

                        SwitchRow {
                            title: i18nc("@option:check", "Show when pointing at an app")
                            words: i18nc("@info other words for a setting, for the search", "thumbnails hover pictures")
                            checked: DockSettings.showPreviews
                            onToggled: on => {
                                DockSettings.showPreviews = on;
                                settingsWindow.save();
                            }
                        }
                        SliderRow {
                            title: i18nc("@label:slider delay", "Wait before showing")
                            words: i18nc("@info other words for a setting, for the search", "delay time ms")
                            available: DockSettings.showPreviews
                            from: 0
                            to: 2000
                            stepSize: 50
                            value: DockSettings.previewDelay
                            valueText: i18nc("@label time in milliseconds", "%1 ms", DockSettings.previewDelay)
                            onMoved: value => {
                                DockSettings.previewDelay = value;
                                settingsWindow.save();
                            }
                        }
                        SwitchRow {
                            title: i18nc("@option:check", "Music and sound controls")
                            words: i18nc("@info other words for a setting, for the search", "media player play pause seek mute volume")
                            available: DockSettings.showPreviews
                            checked: DockSettings.showMediaControls
                            onToggled: on => {
                                DockSettings.showMediaControls = on;
                                settingsWindow.save();
                            }
                        }
                    }

                    // ---- Launcher --------------------------------------------

                    SettingsGroup {
                        view: settingsWindow
                        page: "launcher"

                        ButtonsRow {
                            title: i18nc("@label", "Style")
                            words: i18nc("@info other words for a setting, for the search", "compact panel full screen fullscreen")
                            // Same order as LauncherStyle in powerdocksettings.kcfg.
                            choices: [
                                i18nc("@option:radio launcher style", "Compact"),
                                i18nc("@option:radio launcher style", "Full screen")
                            ]
                            current: DockSettings.launcherStyle
                            onChosen: index => {
                                DockSettings.launcherStyle = index;
                                settingsWindow.save();
                            }
                        }
                        SwitchRow {
                            title: i18nc("@option:check", "Open with the Super key")
                            words: i18nc("@info other words for a setting, for the search", "keyboard shortcut meta windows")
                            checked: DockSettings.launcherOnSuperKey
                            onToggled: on => {
                                DockSettings.launcherOnSuperKey = on;
                                settingsWindow.save();
                            }
                        }
                        SettingRow {
                            title: i18nc("@label", "Button icon")
                            words: i18nc("@info other words for a setting, for the search", "logo image picture")
                            available: DockSettings.showLauncher

                            Kirigami.Icon {
                                Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                                Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                                source: DockSettings.launcherIcon || "view-app-grid-symbolic"
                                fallback: "view-grid"
                            }
                            QQC2.Button {
                                text: i18nc("@action:button choose an icon", "Choose…")
                                onClicked: iconDialog.open()
                            }
                            QQC2.Button {
                                visible: DockSettings.launcherIcon !== ""
                                text: i18nc("@action:button restore the default icon", "Reset")
                                onClicked: {
                                    DockSettings.launcherIcon = "";
                                    settingsWindow.save();
                                }
                            }
                        }
                    }

                    SettingsGroup {
                        view: settingsWindow
                        page: "launcher"
                        title: i18nc("@title:group of the launcher", "Bottom bar")

                        ButtonsRow {
                            title: i18nc("@label", "Power buttons")
                            words: i18nc("@info other words for a setting, for the search", "session lock log out restart shut down sleep footer profile")
                            // The menu first; SessionButtons has it second.
                            choices: [
                                i18nc("@option:radio power buttons", "One menu"),
                                i18nc("@option:radio power buttons", "Four buttons")
                            ]
                            current: 1 - DockSettings.sessionButtons
                            onChosen: index => {
                                DockSettings.sessionButtons = 1 - index;
                                settingsWindow.save();
                            }
                        }
                        SettingRow {
                            title: i18nc("@label followed by checkboxes", "Shortcuts")
                            words: i18nc("@info other words for a setting, for the search", "footer folders documents downloads pictures music videos home system settings")
                            available: DockSettings.sessionButtons === 1

                            GridLayout {
                                columns: 4
                                columnSpacing: Kirigami.Units.largeSpacing
                                rowSpacing: 0

                                Repeater {
                                    id: shortcuts
                                    // The order they appear in.
                                    readonly property var all: [
                                        { id: "documents", text: i18nc("@option:check", "Documents") },
                                        { id: "downloads", text: i18nc("@option:check", "Downloads") },
                                        { id: "pictures", text: i18nc("@option:check", "Pictures") },
                                        { id: "music", text: i18nc("@option:check", "Music") },
                                        { id: "videos", text: i18nc("@option:check", "Videos") },
                                        { id: "home", text: i18nc("@option:check home folder", "Home") },
                                        { id: "settings", text: i18nc("@option:check System Settings", "Settings") }
                                    ]
                                    model: all
                                    delegate: QQC2.CheckBox {
                                        required property var modelData
                                        text: modelData.text
                                        checked: DockSettings.footerShortcuts.includes(modelData.id)
                                        onToggled: {
                                            const wanted = DockSettings.footerShortcuts.filter(id => id !== modelData.id);
                                            if (checked) {
                                                wanted.push(modelData.id);
                                            }
                                            DockSettings.footerShortcuts = shortcuts.all.map(entry => entry.id).filter(id => wanted.includes(id));
                                            settingsWindow.save();
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ---- Screens, with two or more ---------------------------

                    Repeater {
                        model: settingsWindow.severalScreens ? Screens.list : []
                        delegate: SettingsGroup {
                            id: screenGroup
                            required property var modelData
                            readonly property string name: modelData.name
                            readonly property bool hasDock: modelData.isMain || !DockSettings.hiddenScreens.includes(name)

                            view: settingsWindow
                            page: "screens"
                            title: modelData.isMain
                                ? i18nc("@title:group %1 connector, %2 screen details", "%1 (%2), main screen", name, modelData.description)
                                : i18nc("@title:group %1 connector, %2 screen details", "%1 (%2)", name, modelData.description)

                            SwitchRow {
                                title: i18nc("@option:check", "Show a dock here")
                                words: i18nc("@info other words for a setting, for the search", "monitor display")
                                applies: !screenGroup.modelData.isMain // which always has one
                                checked: screenGroup.hasDock
                                onToggled: on => {
                                    const others = DockSettings.hiddenScreens.filter(name => name !== screenGroup.name);
                                    DockSettings.hiddenScreens = on ? others : others.concat([screenGroup.name]);
                                    settingsWindow.save();
                                }
                            }
                            ListRow {
                                // 0: as on the Look page.
                                readonly property var sizes: [0, 24, 32, 40, 48, 56, 64, 80, 96, 128]
                                title: i18nc("@label:listbox", "Icon size")
                                words: i18nc("@info other words for a setting, for the search", "monitor display bigger smaller")
                                available: screenGroup.hasDock
                                choices: sizes.map(size => size === 0
                                    ? i18nc("@item:inlistbox %1 size in pixels", "Default (%1 px)", DockSettings.iconSize)
                                    : i18nc("@item:inlistbox size in pixels", "%1 px", size))
                                current: Math.max(0, sizes.indexOf(Number(ScreenValues.value(DockSettings.screenIconSizes, screenGroup.name))))
                                onChosen: index => {
                                    DockSettings.screenIconSizes = ScreenValues.replaced(
                                        DockSettings.screenIconSizes, screenGroup.name, index > 0 ? String(sizes[index]) : "");
                                    settingsWindow.save();
                                }
                            }
                            ListRow {
                                title: i18nc("@label:listbox", "Hide the dock")
                                words: i18nc("@info other words for a setting, for the search", "monitor display visibility autohide auto-hide dodge always visible")
                                available: screenGroup.hasDock
                                choices: [i18nc("@item:inlistbox as on the Dock page", "Default")].concat(settingsWindow.hideModes.map(mode => mode.text))
                                current: 1 + settingsWindow.hideModes.findIndex(
                                    mode => mode.name === ScreenValues.value(DockSettings.screenHideModes, screenGroup.name))
                                onChosen: index => {
                                    DockSettings.screenHideModes = ScreenValues.replaced(
                                        DockSettings.screenHideModes, screenGroup.name, index > 0 ? settingsWindow.hideModes[index - 1].name : "");
                                    settingsWindow.save();
                                }
                            }
                        }
                    }

                    SettingsGroup {
                        view: settingsWindow
                        page: "screens"
                        title: i18nc("@title:group", "All screens")

                        SwitchRow {
                            title: i18nc("@option:check", "Each dock shows only the apps on its screen")
                            words: i18nc("@info other words for a setting, for the search", "monitor display")
                            applies: settingsWindow.severalScreens
                            checked: DockSettings.screenAppsOnly
                            onToggled: on => {
                                DockSettings.screenAppsOnly = on;
                                settingsWindow.save();
                            }
                        }
                    }
                }
            }
        }
    }

    onClosing: {
        // Switched off, there is nothing left to run.
        if (DockSettings.dockEnabled) {
            Qt.callLater(destroy);
            DockApp.trimMemorySoon();
        } else {
            Qt.quit();
        }
    }
}
