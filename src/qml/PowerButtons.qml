// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// Lock, Log Out, Restart and Shut Down, named on hover; or, with `grouped`, one
// Power button that opens them as a menu (with Sleep).
Row {
    id: buttons

    // Where the names appear: under the buttons if they are at the top.
    property bool namesBelow: false
    // The footer buttons' names go to the left of the row, where only the panel's
    // blurred background is behind them (a label over the app list would show the
    // list through it: nothing in the same window can blur it).
    property bool nameBeside: false

    // One button and a menu, as in Windows 11, instead of four buttons.
    readonly property bool grouped: DockSettings.sessionButtons === 1

    signal chosen

    readonly property var shortcutInfo: ({
                documents: { icon: "folder-documents-symbolic", text: i18nc("@action:button", "Documents") },
                downloads: { icon: "folder-download-symbolic", text: i18nc("@action:button", "Downloads") },
                pictures: { icon: "folder-pictures-symbolic", text: i18nc("@action:button", "Pictures") },
                music: { icon: "folder-music-symbolic", text: i18nc("@action:button", "Music") },
                videos: { icon: "folder-videos-symbolic", text: i18nc("@action:button", "Videos") },
                home: { icon: "user-home-symbolic", text: i18nc("@action:button", "Home folder") },
                settings: { icon: "preferences-system-symbolic", text: i18nc("@action:button", "System Settings") }
    })

    spacing: Kirigami.Units.smallSpacing

    Repeater {
        model: buttons.grouped ? [] : [
            { icon: "system-lock-screen", text: i18nc("@action:button", "Lock"), run: () => AppLauncher.lockScreen() },
            { icon: "system-log-out", text: i18nc("@action:button", "Log Out"), run: () => AppLauncher.logOut() },
            { icon: "system-reboot", text: i18nc("@action:button", "Restart"), run: () => AppLauncher.restart() },
            { icon: "system-shutdown", text: i18nc("@action:button", "Shut Down"), run: () => AppLauncher.shutDown() }
        ]
        delegate: FlatButton {
            id: action
            required property var modelData
            required property int index

            width: Kirigami.Units.gridUnit * 2.2
            height: width
            onClicked: {
                buttons.chosen();
                modelData.run();
            }

            Kirigami.Icon {
                anchors.centerIn: parent
                width: Kirigami.Units.iconSizes.smallMedium
                height: width
                source: action.modelData.icon
            }
            HoverLabel {
                visible: action.hovered
                // The last name stays inside the row's right edge.
                x: action.index === 3 ? action.width - width : Math.round((action.width - width) / 2)
                y: buttons.namesBelow ? action.height + Kirigami.Units.smallSpacing : -height - Kirigami.Units.smallSpacing
                text: action.modelData.text
            }
        }
    }

    // Folders and Settings, as chosen in the settings (grouped style only).
    Repeater {
        model: buttons.grouped ? DockSettings.footerShortcuts : []
        delegate: FooterButton {
            id: shortcut
            required property string modelData
            readonly property var entry: buttons.shortcutInfo[modelData]
            visible: entry !== undefined
            icon: entry?.icon ?? ""
            text: entry?.text ?? ""
            nameBeside: buttons.nameBeside
            nameBelow: buttons.namesBelow
            onClicked: {
                buttons.chosen();
                if (modelData === "settings") {
                    AppLauncher.launch("systemsettings.desktop");
                } else {
                    AppLauncher.openFolder(modelData);
                }
            }
        }
    }

    FooterButton {
        id: power
        visible: buttons.grouped
        icon: "system-shutdown"
        text: i18nc("@action:button", "Power")
        nameBeside: buttons.nameBeside
        nameBelow: buttons.namesBelow
        onClicked: {
            const actions = [];
            const add = (id, text, icon) => actions.push({ id: id, text: text, icon: icon });
            if (AppLauncher.canSleep()) {
                add("sleep", i18nc("@action:inmenu", "Sleep"), "system-suspend");
            }
            add("restart", i18nc("@action:inmenu", "Restart…"), "system-reboot");
            add("shutdown", i18nc("@action:inmenu", "Shut Down…"), "system-shutdown");
            actions.push({});
            add("lock", i18nc("@action:inmenu", "Lock Screen"), "system-lock-screen");
            add("logout", i18nc("@action:inmenu", "Log Out…"), "system-log-out");
            DockMenus.showActionsMenu(actions, power, buttons.namesBelow);
        }
    }
}
