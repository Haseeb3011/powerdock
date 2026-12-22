// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.iconthemes as KIconThemes
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

import "ScreenValues.js" as ScreenValues

// Dock settings, in four pages chosen from a sidebar (ADR-074). Every change
// applies (and is saved) immediately.
Kirigami.ApplicationWindow {
    id: settingsWindow

    title: i18nc("@title:window", "Dock Settings")
    width: Kirigami.Units.gridUnit * 40
    height: Kirigami.Units.gridUnit * 27
    minimumWidth: Kirigami.Units.gridUnit * 32
    minimumHeight: Kirigami.Units.gridUnit * 22

    // A normal top-level window, not a child of the dock's layer surface.
    transientParent: null

    pageStack.globalToolBar.style: Kirigami.ApplicationHeaderStyle.None

    property int currentPage: 0

    function save() {
        DockSettings.save();
    }

    // Whether the dock hides on any screen: the settings about hiding then count.
    readonly property bool anyHides: DockSettings.hideMode !== 0 || Screens.names.some(name => {
        const own = ScreenValues.value(DockSettings.screenHideModes, name);
        return own !== "" && own !== "AlwaysVisible";
    })

    // A slider with its value written beside it. `moved` carries the new value.
    component SliderRow: RowLayout {
        id: sliderRow
        property alias from: slider.from
        property alias to: slider.to
        property alias stepSize: slider.stepSize
        property alias value: slider.value
        property string valueText
        signal moved(real value)

        QQC2.Slider {
            id: slider
            Layout.preferredWidth: Kirigami.Units.gridUnit * 11
            onMoved: sliderRow.moved(value)
        }
        QQC2.Label {
            Layout.minimumWidth: Kirigami.Units.gridUnit * 4
            text: sliderRow.valueText
        }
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

    readonly property var pages: [
        { text: i18nc("@title", "Dock"), icon: "preferences-desktop-display" },
        { text: i18nc("@title", "Size and Zoom"), icon: "zoom-in" },
        { text: i18nc("@title", "Apps"), icon: "preferences-system-windows" },
        { text: i18nc("@title", "App Launcher"), icon: "view-app-grid-symbolic" }
    ]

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

                    ListView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        topMargin: Kirigami.Units.smallSpacing
                        clip: true
                        model: settingsWindow.pages
                        currentIndex: settingsWindow.currentPage
                        delegate: QQC2.ItemDelegate {
                            required property var modelData
                            required property int index
                            width: ListView.view.width
                            text: modelData.text
                            icon.name: modelData.icon
                            highlighted: ListView.isCurrentItem
                            onClicked: settingsWindow.currentPage = index
                        }
                    }

                    Kirigami.Separator {
                        Layout.fillWidth: true
                    }

                    QQC2.ItemDelegate {
                        Layout.fillWidth: true
                        icon.name: "edit-reset"
                        text: i18nc("@action:button", "Defaults")
                        onClicked: resetDialog.open()
                    }
                }
            }

            Kirigami.Separator {
                Layout.fillHeight: true
            }

            // ---- Pages -------------------------------------------------------

            StackLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: settingsWindow.currentPage

                // ---- Dock ------------------------------------------------
                QQC2.ScrollView {
                    contentWidth: availableWidth

                    ColumnLayout {
                        width: parent.width

                        Kirigami.Heading {
                            Layout.margins: Kirigami.Units.largeSpacing * 2
                            Layout.bottomMargin: 0
                            level: 2
                            text: settingsWindow.pages[0].text
                        }

                        Kirigami.FormLayout {
                            Layout.fillWidth: true
                            Layout.margins: Kirigami.Units.largeSpacing * 2

                            QQC2.Switch {
                                Kirigami.FormData.label: i18nc("@label:checkbox", "PowerDock:")
                                text: DockSettings.dockEnabled ? i18nc("@option:check state", "On") : i18nc("@option:check state", "Off")
                                checked: DockSettings.dockEnabled
                                onToggled: {
                                    DockSettings.dockEnabled = checked;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.Label {
                                visible: !DockSettings.dockEnabled
                                Layout.maximumWidth: Kirigami.Units.gridUnit * 18
                                wrapMode: Text.Wrap
                                font: Kirigami.Theme.smallFont
                                opacity: 0.7
                                text: i18nc("@info", "Closing this window quits PowerDock. To turn it on again, open PowerDock from the application menu.")
                            }

                            QQC2.CheckBox {
                                text: i18nc("@option:check", "Start when I log in")
                                checked: DockApp.startAtLogin
                                onToggled: DockApp.startAtLogin = checked
                            }

                            QQC2.CheckBox {
                                Kirigami.FormData.label: i18nc("@label:checkbox", "Keyboard:")
                                text: i18nc("@option:check", "Super+1 to 9 open the first nine apps")
                                checked: DockSettings.appsOnSuperNumber
                                onToggled: {
                                    DockSettings.appsOnSuperNumber = checked;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.CheckBox {
                                Kirigami.FormData.label: i18nc("@label:checkbox", "Minimising:")
                                text: i18nc("@option:check", "The dock ripples when a window lands in it")
                                checked: DockSettings.rippleWhenMinimized
                                onToggled: {
                                    DockSettings.rippleWhenMinimized = checked;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.CheckBox {
                                text: i18nc("@option:check", "An icon drops off the edge when the dock stays hidden")
                                enabled: settingsWindow.anyHides
                                checked: DockSettings.dropIconWhenMinimized
                                onToggled: {
                                    DockSettings.dropIconWhenMinimized = checked;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.ComboBox {
                                wheelEnabled: false // the page scrolls; a value under the pointer stays
                                Kirigami.FormData.label: i18nc("@label:listbox", "Screen edge:")
                                model: [
                                    i18nc("@item:inlistbox", "Bottom"),
                                    i18nc("@item:inlistbox", "Left"),
                                    i18nc("@item:inlistbox", "Right")
                                ]
                                currentIndex: DockSettings.screenEdge
                                onActivated: index => {
                                    DockSettings.screenEdge = index;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.ComboBox {
                                wheelEnabled: false // the page scrolls; a value under the pointer stays
                                Kirigami.FormData.label: i18nc("@label:listbox", "Visibility:")
                                // Same order as HideMode in powerdocksettings.kcfg.
                                model: [
                                    i18nc("@item:inlistbox", "Always visible"),
                                    i18nc("@item:inlistbox", "Auto-hide"),
                                    i18nc("@item:inlistbox", "Dodge windows"),
                                    i18nc("@item:inlistbox", "Dodge the active window"),
                                ]
                                currentIndex: DockSettings.hideMode
                                onActivated: index => {
                                    DockSettings.hideMode = index;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.SpinBox {
                                wheelEnabled: false // the page scrolls; a value under the pointer stays
                                Kirigami.FormData.label: i18nc("@label:spinbox delay before a hidden dock shows", "Show after:")
                                enabled: settingsWindow.anyHides
                                from: 0
                                to: 1000
                                stepSize: 20
                                value: DockSettings.showDelay
                                textFromValue: (value, locale) => i18nc("@label time in milliseconds", "%1 ms", value)
                                valueFromText: (text, locale) => parseInt(text) || 0
                                onValueModified: {
                                    DockSettings.showDelay = value;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.SpinBox {
                                wheelEnabled: false // the page scrolls; a value under the pointer stays
                                Kirigami.FormData.label: i18nc("@label:spinbox delay before the dock hides", "Hide after:")
                                enabled: settingsWindow.anyHides
                                from: 0
                                to: 3000
                                stepSize: 100
                                value: DockSettings.hideDelay
                                textFromValue: (value, locale) => i18nc("@label time in milliseconds", "%1 ms", value)
                                valueFromText: (text, locale) => parseInt(text) || 0
                                onValueModified: {
                                    DockSettings.hideDelay = value;
                                    settingsWindow.save();
                                }
                            }

                            Repeater {
                                model: Screens.list
                                delegate: ColumnLayout {
                                    id: screenRow
                                    required property var modelData
                                    required property int index
                                    Kirigami.FormData.label: index === 0 ? i18nc("@label:checkbox", "Show the dock on:") : ""
                                    Kirigami.FormData.buddyFor: screenCheck

                                    QQC2.CheckBox {
                                        id: screenCheck
                                        text: screenRow.modelData.isMain
                                              ? i18nc("@option:check %1 connector, %2 screen details", "%1 (%2), main screen", screenRow.modelData.name, screenRow.modelData.description)
                                              : i18nc("@option:check %1 connector, %2 screen details", "%1 (%2)", screenRow.modelData.name, screenRow.modelData.description)
                                        enabled: !screenRow.modelData.isMain
                                        checked: screenRow.modelData.isMain || !DockSettings.hiddenScreens.includes(screenRow.modelData.name)
                                        onToggled: {
                                            const others = DockSettings.hiddenScreens.filter(name => name !== screenRow.modelData.name);
                                            DockSettings.hiddenScreens = checked ? others : others.concat([screenRow.modelData.name]);
                                            settingsWindow.save();
                                        }
                                    }

                                    // What this screen's dock does differently. With one
                                    // screen, the settings for all of them say it.
                                    GridLayout {
                                        visible: Screens.list.length > 1 && screenCheck.checked
                                        columns: 2
                                        Layout.leftMargin: Kirigami.Units.gridUnit * 1.5

                                        QQC2.Label {
                                            text: i18nc("@label:listbox", "Icon size:")
                                        }
                                        QQC2.ComboBox {
                                            wheelEnabled: false // the page scrolls; a value under the pointer stays
                                            id: sizeBox
                                            // 0: as on the Size and Zoom page.
                                            readonly property var sizes: [0, 24, 32, 40, 48, 56, 64, 80, 96, 128]
                                            readonly property int chosen: Math.max(0, sizes.indexOf(
                                                Number(ScreenValues.value(DockSettings.screenIconSizes, screenRow.modelData.name))))
                                            model: sizes.map(size => size === 0
                                                ? i18nc("@item:inlistbox %1 size in pixels", "Default (%1 px)", DockSettings.iconSize)
                                                : i18nc("@item:inlistbox size in pixels", "%1 px", size))
                                            currentIndex: chosen
                                            // A new list starts at the top again.
                                            onModelChanged: currentIndex = Qt.binding(() => sizeBox.chosen)
                                            onActivated: index => {
                                                DockSettings.screenIconSizes = ScreenValues.replaced(
                                                    DockSettings.screenIconSizes, screenRow.modelData.name,
                                                    index > 0 ? String(sizes[index]) : "");
                                                settingsWindow.save();
                                            }
                                        }

                                        QQC2.Label {
                                            text: i18nc("@label:listbox", "Visibility:")
                                        }
                                        QQC2.ComboBox {
                                            wheelEnabled: false // the page scrolls; a value under the pointer stays
                                            id: modeBox
                                            // HideMode's names, after "the default".
                                            readonly property var names: ["", "AlwaysVisible", "AutoHide", "DodgeWindows", "DodgeActiveWindow"]
                                            readonly property var texts: [
                                                i18nc("@item:inlistbox", "Always visible"),
                                                i18nc("@item:inlistbox", "Auto-hide"),
                                                i18nc("@item:inlistbox", "Dodge windows"),
                                                i18nc("@item:inlistbox", "Dodge the active window"),
                                            ]
                                            readonly property int chosen: Math.max(0, names.indexOf(
                                                ScreenValues.value(DockSettings.screenHideModes, screenRow.modelData.name)))
                                            model: [i18nc("@item:inlistbox %1 visibility mode", "Default (%1)", texts[DockSettings.hideMode])].concat(texts)
                                            currentIndex: chosen
                                            onModelChanged: currentIndex = Qt.binding(() => modeBox.chosen)
                                            onActivated: index => {
                                                DockSettings.screenHideModes = ScreenValues.replaced(
                                                    DockSettings.screenHideModes, screenRow.modelData.name, names[index]);
                                                settingsWindow.save();
                                            }
                                        }
                                    }
                                }
                            }

                            QQC2.CheckBox {
                                text: i18nc("@option:check", "Each dock shows only the apps on its screen")
                                checked: DockSettings.screenAppsOnly
                                onToggled: {
                                    DockSettings.screenAppsOnly = checked;
                                    settingsWindow.save();
                                }
                            }
                        }
                    }
                }

                // ---- Size and zoom ---------------------------------------
                QQC2.ScrollView {
                    contentWidth: availableWidth

                    ColumnLayout {
                        width: parent.width

                        Kirigami.Heading {
                            Layout.margins: Kirigami.Units.largeSpacing * 2
                            Layout.bottomMargin: 0
                            level: 2
                            text: settingsWindow.pages[1].text
                        }

                        Kirigami.FormLayout {
                            Layout.fillWidth: true
                            Layout.margins: Kirigami.Units.largeSpacing * 2

                            SliderRow {
                                Kirigami.FormData.label: i18nc("@label:slider", "Icon size:")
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
                                Kirigami.FormData.label: i18nc("@label:slider", "Spacing:")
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
                                Kirigami.FormData.label: i18nc("@label:slider", "Distance from edge:")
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

                            QQC2.CheckBox {
                                Kirigami.FormData.label: i18nc("@label:checkbox", "Zoom:")
                                text: i18nc("@option:check", "Enlarge icons under the pointer")
                                checked: DockSettings.magnification
                                onToggled: {
                                    DockSettings.magnification = checked;
                                    settingsWindow.save();
                                }
                            }

                            SliderRow {
                                Kirigami.FormData.label: i18nc("@label:slider", "Largest size:")
                                enabled: DockSettings.magnification
                                from: 1.2
                                to: 3.0
                                stepSize: 0.1
                                value: DockSettings.maxZoom
                                valueText: i18nc("@label zoom factor", "%1×", DockSettings.maxZoom.toFixed(1))
                                onMoved: value => {
                                    DockSettings.maxZoom = value;
                                    settingsWindow.save();
                                }
                            }

                            SliderRow {
                                Kirigami.FormData.label: i18nc("@label:slider", "Spread:")
                                enabled: DockSettings.magnification
                                from: 1
                                to: 6
                                stepSize: 0.5
                                value: DockSettings.zoomRange
                                valueText: i18nc("@label how many neighbouring icons grow", "%1 icons",
                                                 Number(DockSettings.zoomRange).toLocaleString(Qt.locale(), "f", 1))
                                onMoved: value => {
                                    DockSettings.zoomRange = value;
                                    settingsWindow.save();
                                }
                            }
                        }
                    }
                }

                // ---- Apps ------------------------------------------------
                QQC2.ScrollView {
                    contentWidth: availableWidth

                    ColumnLayout {
                        width: parent.width

                        Kirigami.Heading {
                            Layout.margins: Kirigami.Units.largeSpacing * 2
                            Layout.bottomMargin: 0
                            level: 2
                            text: settingsWindow.pages[2].text
                        }

                        Kirigami.FormLayout {
                            Layout.fillWidth: true
                            Layout.margins: Kirigami.Units.largeSpacing * 2

                            QQC2.CheckBox {
                                Kirigami.FormData.label: i18nc("@label:checkbox", "Show:")
                                text: i18nc("@option:check", "A dot for each open window")
                                checked: DockSettings.showIndicators
                                onToggled: {
                                    DockSettings.showIndicators = checked;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.CheckBox {
                                text: i18nc("@option:check", "Only apps on the current desktop")
                                checked: DockSettings.currentDesktopOnly
                                onToggled: {
                                    DockSettings.currentDesktopOnly = checked;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.CheckBox {
                                text: i18nc("@option:check", "Recently used apps")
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

                            QQC2.CheckBox {
                                Kirigami.FormData.label: i18nc("@label:checkbox", "Clicking the active app:")
                                text: i18nc("@option:check", "Minimizes it")
                                checked: DockSettings.minimizeOnClick
                                onToggled: {
                                    DockSettings.minimizeOnClick = checked;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.CheckBox {
                                Kirigami.FormData.label: i18nc("@label:checkbox", "Bounce:")
                                text: i18nc("@option:check", "While an app opens")
                                checked: DockSettings.bounceOnLaunch
                                onToggled: {
                                    DockSettings.bounceOnLaunch = checked;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.CheckBox {
                                text: i18nc("@option:check", "When an app needs attention")
                                checked: DockSettings.bounceOnAttention
                                onToggled: {
                                    DockSettings.bounceOnAttention = checked;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.CheckBox {
                                Kirigami.FormData.label: i18nc("@label:checkbox", "Right-click menu:")
                                text: i18nc("@option:check", "List each app's recent files")
                                checked: DockSettings.recentFilesInMenu
                                onToggled: {
                                    DockSettings.recentFilesInMenu = checked;
                                    settingsWindow.save();
                                }
                            }

                            RowLayout {
                                Kirigami.FormData.label: i18nc("@label:checkbox", "Window previews:")

                                QQC2.CheckBox {
                                    text: i18nc("@option:check followed by a delay", "After")
                                    checked: DockSettings.showPreviews
                                    onToggled: {
                                        DockSettings.showPreviews = checked;
                                        settingsWindow.save();
                                    }
                                }
                                QQC2.SpinBox {
                                    wheelEnabled: false // the page scrolls; a value under the pointer stays
                                    enabled: DockSettings.showPreviews
                                    from: 0
                                    to: 2000
                                    stepSize: 50
                                    value: DockSettings.previewDelay
                                    textFromValue: (value, locale) => i18nc("@label time in milliseconds", "%1 ms", value)
                                    valueFromText: (text, locale) => parseInt(text) || 0
                                    onValueModified: {
                                        DockSettings.previewDelay = value;
                                        settingsWindow.save();
                                    }
                                }
                            }

                            QQC2.CheckBox {
                                text: i18nc("@option:check", "Music controls in the previews of players")
                                enabled: DockSettings.showPreviews
                                checked: DockSettings.showMediaControls
                                onToggled: {
                                    DockSettings.showMediaControls = checked;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.Label {
                                Layout.maximumWidth: Kirigami.Units.gridUnit * 20
                                wrapMode: Text.Wrap
                                font: Kirigami.Theme.smallFont
                                opacity: 0.7
                                text: i18nc("@info", "Animation speed follows Plasma's setting in System Settings.")
                            }
                        }
                    }
                }

                // ---- App launcher ----------------------------------------
                QQC2.ScrollView {
                    contentWidth: availableWidth

                    ColumnLayout {
                        width: parent.width

                        Kirigami.Heading {
                            Layout.margins: Kirigami.Units.largeSpacing * 2
                            Layout.bottomMargin: 0
                            level: 2
                            text: settingsWindow.pages[3].text
                        }

                        Kirigami.FormLayout {
                            Layout.fillWidth: true
                            Layout.margins: Kirigami.Units.largeSpacing * 2

                            QQC2.ComboBox {
                                wheelEnabled: false // the page scrolls; a value under the pointer stays
                                Kirigami.FormData.label: i18nc("@label:listbox", "Style:")
                                // Same order as LauncherStyle in powerdocksettings.kcfg.
                                model: [
                                    i18nc("@item:inlistbox", "Compact panel"),
                                    i18nc("@item:inlistbox", "Full screen"),
                                ]
                                currentIndex: DockSettings.launcherStyle
                                onActivated: index => {
                                    DockSettings.launcherStyle = index;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.CheckBox {
                                Kirigami.FormData.label: i18nc("@label:checkbox", "Open with:")
                                text: i18nc("@option:check", "The Super key")
                                checked: DockSettings.launcherOnSuperKey
                                onToggled: {
                                    DockSettings.launcherOnSuperKey = checked;
                                    settingsWindow.save();
                                }
                            }

                            QQC2.CheckBox {
                                Kirigami.FormData.label: i18nc("@label:checkbox", "Button:")
                                text: i18nc("@option:check", "Show it in the dock")
                                checked: DockSettings.showLauncher
                                onToggled: {
                                    DockSettings.showLauncher = checked;
                                    settingsWindow.save();
                                }
                            }

                            RowLayout {
                                Kirigami.FormData.label: i18nc("@label", "Button icon:")
                                enabled: DockSettings.showLauncher

                                Kirigami.Icon {
                                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                                    Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                                    source: DockSettings.launcherIcon || "view-app-grid-symbolic"
                                    fallback: "view-grid"
                                }
                                QQC2.Button {
                                    icon.name: "document-open"
                                    text: i18nc("@action:button choose an icon", "Choose…")
                                    onClicked: iconDialog.open()
                                }
                                QQC2.Button {
                                    icon.name: "edit-reset"
                                    text: i18nc("@action:button restore the default icon", "Reset")
                                    enabled: DockSettings.launcherIcon !== ""
                                    onClicked: {
                                        DockSettings.launcherIcon = "";
                                        settingsWindow.save();
                                    }
                                }
                            }

                            QQC2.ComboBox {
                                wheelEnabled: false // the page scrolls; a value under the pointer stays
                                Kirigami.FormData.label: i18nc("@label:listbox", "Footer:")
                                // Same order as SessionButtons in powerdocksettings.kcfg.
                                model: [
                                    i18nc("@item:inlistbox", "Lock, log out, restart, shut down"),
                                    i18nc("@item:inlistbox", "Profile and Power menu"),
                                ]
                                currentIndex: DockSettings.sessionButtons
                                onActivated: index => {
                                    DockSettings.sessionButtons = index;
                                    settingsWindow.save();
                                }
                            }

                            GridLayout {
                                Kirigami.FormData.label: i18nc("@label", "Shortcuts:")
                                Kirigami.FormData.labelAlignment: Qt.AlignTop
                                visible: DockSettings.sessionButtons === 1
                                columns: 2
                                columnSpacing: Kirigami.Units.largeSpacing
                                rowSpacing: 0

                                Repeater {
                                    // The order they appear in.
                                    readonly property var all: [
                                        { id: "documents", text: i18nc("@option:check", "Documents") },
                                        { id: "downloads", text: i18nc("@option:check", "Downloads") },
                                        { id: "pictures", text: i18nc("@option:check", "Pictures") },
                                        { id: "music", text: i18nc("@option:check", "Music") },
                                        { id: "videos", text: i18nc("@option:check", "Videos") },
                                        { id: "home", text: i18nc("@option:check", "Home folder") },
                                        { id: "settings", text: i18nc("@option:check", "System Settings") }
                                    ]
                                    id: shortcuts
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
