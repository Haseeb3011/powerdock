// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.iconthemes as KIconThemes
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// Dock settings. Every change applies (and is saved) immediately.
Kirigami.ApplicationWindow {
    id: settingsWindow

    title: i18nc("@title:window", "Dock Settings")
    width: Kirigami.Units.gridUnit * 32
    height: Kirigami.Units.gridUnit * 38
    minimumWidth: Kirigami.Units.gridUnit * 26
    minimumHeight: Kirigami.Units.gridUnit * 24

    // A normal top-level window, not a child of the dock's layer surface.
    transientParent: null

    pageStack.globalToolBar.style: Kirigami.ApplicationHeaderStyle.None

    function save() {
        DockSettings.save();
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

    pageStack.initialPage: Kirigami.ScrollablePage {
        title: settingsWindow.title

        Kirigami.FormLayout {
            // ---- On / off --------------------------------------------------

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

            // ---- Displays --------------------------------------------------

            Item {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: i18nc("@title:group", "Displays")
            }

            Repeater {
                model: Screens.list
                delegate: QQC2.CheckBox {
                    required property var modelData
                    required property int index
                    Kirigami.FormData.label: index === 0 ? i18nc("@label:checkbox", "Show the dock on:") : ""
                    text: modelData.isMain
                          ? i18nc("@option:check %1 connector, %2 screen details", "%1 (%2), main screen", modelData.name, modelData.description)
                          : i18nc("@option:check %1 connector, %2 screen details", "%1 (%2)", modelData.name, modelData.description)
                    enabled: !modelData.isMain
                    checked: modelData.isMain || !DockSettings.hiddenScreens.includes(modelData.name)
                    onToggled: {
                        const others = DockSettings.hiddenScreens.filter(name => name !== modelData.name);
                        DockSettings.hiddenScreens = checked ? others : others.concat([modelData.name]);
                        settingsWindow.save();
                    }
                }
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: i18nc("@label:checkbox", "Each dock:")
                text: i18nc("@option:check", "Only shows the apps with windows on its screen")
                checked: DockSettings.screenAppsOnly
                onToggled: {
                    DockSettings.screenAppsOnly = checked;
                    settingsWindow.save();
                }
            }

            // ---- Size & magnification ----------------------------------------

            Item {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: i18nc("@title:group", "Size and Magnification")
            }

            RowLayout {
                Kirigami.FormData.label: i18nc("@label:slider", "Icon size:")
                QQC2.Slider {
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                    from: 24
                    to: 128
                    stepSize: 4
                    value: DockSettings.iconSize
                    onMoved: {
                        DockSettings.iconSize = value;
                        settingsWindow.save();
                    }
                }
                QQC2.Label {
                    text: i18nc("@label size in pixels", "%1 px", DockSettings.iconSize)
                }
            }

            // Chosen in pixels, kept as a share of the icon size, so it grows with the icons.
            RowLayout {
                Kirigami.FormData.label: i18nc("@label:slider", "Icon spacing:")
                QQC2.Slider {
                    id: spacingSlider
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                    from: 0
                    to: Math.round(DockSettings.iconSize * 0.75)
                    stepSize: 1
                    value: Math.round(DockSettings.iconSize * DockSettings.iconSpacing / 100)
                    onMoved: {
                        DockSettings.iconSpacing = value / DockSettings.iconSize * 100;
                        settingsWindow.save();
                    }
                }
                QQC2.Label {
                    text: i18nc("@label size in pixels", "%1 px", Math.round(spacingSlider.value))
                }
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: i18nc("@label:checkbox", "Magnification:")
                text: i18nc("@option:check", "Enlarge icons under the pointer")
                checked: DockSettings.magnification
                onToggled: {
                    DockSettings.magnification = checked;
                    settingsWindow.save();
                }
            }

            RowLayout {
                Kirigami.FormData.label: i18nc("@label:slider", "Largest size:")
                enabled: DockSettings.magnification
                QQC2.Slider {
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                    from: 1.2
                    to: 3.0
                    stepSize: 0.1
                    value: DockSettings.maxZoom
                    onMoved: {
                        DockSettings.maxZoom = value;
                        settingsWindow.save();
                    }
                }
                QQC2.Label {
                    text: i18nc("@label zoom factor", "%1×", DockSettings.maxZoom.toFixed(1))
                }
            }

            RowLayout {
                Kirigami.FormData.label: i18nc("@label:slider", "Spread:")
                enabled: DockSettings.magnification
                QQC2.Slider {
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                    from: 1
                    to: 6
                    stepSize: 0.5
                    value: DockSettings.zoomRange
                    onMoved: {
                        DockSettings.zoomRange = value;
                        settingsWindow.save();
                    }
                }
                QQC2.Label {
                    text: i18nc("@label how many neighbouring icons grow", "%1 icons",
                                Number(DockSettings.zoomRange).toLocaleString(Qt.locale(), "f", 1))
                }
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18nc("@label:spinbox", "Distance from edge:")
                from: 0
                to: 64
                value: DockSettings.floatingGap
                textFromValue: (value, locale) => i18nc("@label size in pixels", "%1 px", value)
                onValueModified: {
                    DockSettings.floatingGap = value;
                    settingsWindow.save();
                }
            }

            // ---- Behaviour -------------------------------------------------

            Item {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: i18nc("@title:group", "Behavior")
            }

            QQC2.ComboBox {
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

            QQC2.CheckBox {
                Kirigami.FormData.label: i18nc("@label:checkbox", "Clicking an app:")
                text: i18nc("@option:check", "Minimizes it when it is already active")
                checked: DockSettings.minimizeOnClick
                onToggled: {
                    DockSettings.minimizeOnClick = checked;
                    settingsWindow.save();
                }
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: i18nc("@label:checkbox", "Running apps:")
                text: i18nc("@option:check", "Only show apps on the current desktop")
                checked: DockSettings.currentDesktopOnly
                onToggled: {
                    DockSettings.currentDesktopOnly = checked;
                    settingsWindow.save();
                }
            }

            QQC2.CheckBox {
                text: i18nc("@option:check", "Show Trash")
                checked: DockSettings.showTrash
                onToggled: {
                    DockSettings.showTrash = checked;
                    settingsWindow.save();
                }
            }

            QQC2.CheckBox {
                text: i18nc("@option:check", "Start PowerDock when I log in")
                checked: DockApp.startAtLogin
                onToggled: DockApp.startAtLogin = checked
            }

            // ---- App launcher ----------------------------------------------

            Item {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: i18nc("@title:group", "App Launcher")
            }

            QQC2.ComboBox {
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

            QQC2.ComboBox {
                Kirigami.FormData.label: i18nc("@label:listbox", "Session buttons:")
                // Same order as SessionButtons in powerdocksettings.kcfg.
                model: [
                    i18nc("@item:inlistbox", "Lock, log out, restart, shut down"),
                    i18nc("@item:inlistbox", "Profile and power menu"),
                ]
                currentIndex: DockSettings.sessionButtons
                onActivated: index => {
                    DockSettings.sessionButtons = index;
                    settingsWindow.save();
                }
            }

            ColumnLayout {
                Kirigami.FormData.label: i18nc("@label", "Beside the Power button:")
                Kirigami.FormData.labelAlignment: Qt.AlignTop
                visible: DockSettings.sessionButtons === 1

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

            QQC2.CheckBox {
                Kirigami.FormData.label: i18nc("@label:checkbox", "Launcher:")
                text: i18nc("@option:check", "Show its button in the dock")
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

            QQC2.CheckBox {
                text: i18nc("@option:check", "Open it with the Super key")
                checked: DockSettings.launcherOnSuperKey
                onToggled: {
                    DockSettings.launcherOnSuperKey = checked;
                    settingsWindow.save();
                }
            }

            // ---- Window previews -------------------------------------------

            Item {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: i18nc("@title:group", "Window Previews")
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: i18nc("@label:checkbox", "Previews:")
                text: i18nc("@option:check", "Show window thumbnails on hover")
                checked: DockSettings.showPreviews
                onToggled: {
                    DockSettings.showPreviews = checked;
                    settingsWindow.save();
                }
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18nc("@label:spinbox", "Delay:")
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

            // ---- Indicators ------------------------------------------------

            Item {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: i18nc("@title:group", "Indicators and Animation")
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: i18nc("@label:checkbox", "Show:")
                text: i18nc("@option:check", "A dot under running apps for each window")
                checked: DockSettings.showIndicators
                onToggled: {
                    DockSettings.showIndicators = checked;
                    settingsWindow.save();
                }
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: i18nc("@label:checkbox", "Bounce:")
                text: i18nc("@option:check", "While an app is opening")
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

            QQC2.Label {
                Layout.maximumWidth: Kirigami.Units.gridUnit * 18
                wrapMode: Text.Wrap
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                text: i18nc("@info", "Animation speed follows Plasma's setting in System Settings.")
            }

            Item {
                Kirigami.FormData.isSection: true
            }

            QQC2.Button {
                icon.name: "edit-reset"
                text: i18nc("@action:button", "Reset to Defaults")
                onClicked: DockApp.resetToDefaults()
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
