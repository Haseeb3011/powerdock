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
    // The Power button's name goes beside it, to its left, where only the
    // panel's own background is behind it (a label over the app list would
    // show the list through it: nothing in the same window can blur it).
    property bool nameBeside: false
    // Open the Power button to its name when pointed at (instead of a label).
    property bool expandOnHover: false

    // One button and a menu, as in Windows 11, instead of four buttons.
    readonly property bool grouped: DockSettings.sessionButtons === 1

    signal chosen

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

    // The Power button's room in the row; it may grow to the left from there.
    Item {
        id: slot
        visible: buttons.grouped
        width: Kirigami.Units.gridUnit * 2.2
        height: width

        FlatButton {
            id: power
            // Open to its name while pointed at; nothing runs but the short slide.
            readonly property bool expanded: buttons.expandOnHover && hovered
            anchors.right: parent.right
            height: parent.height
            width: expanded ? slot.width + Kirigami.Units.largeSpacing + Math.ceil(nameLabel.implicitWidth) : slot.width
            clip: true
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

            Behavior on width {
                NumberAnimation {
                    duration: Kirigami.Units.longDuration
                    easing.type: Easing.OutCubic
                }
            }

            Kirigami.Icon {
                id: powerIcon
                anchors.right: parent.right
                anchors.rightMargin: Math.round((slot.width - width) / 2)
                anchors.verticalCenter: parent.verticalCenter
                width: Kirigami.Units.iconSizes.smallMedium
                height: width
                source: "system-shutdown"
            }
            LauncherLabel {
                id: nameLabel
                anchors.right: powerIcon.left
                anchors.rightMargin: Kirigami.Units.smallSpacing
                anchors.verticalCenter: parent.verticalCenter
                text: i18nc("@action:button", "Power")
                visible: opacity > 0
                opacity: power.expanded ? 1 : 0
                Behavior on opacity {
                    NumberAnimation { duration: Kirigami.Units.longDuration }
                }
            }
            HoverLabel {
                visible: power.hovered && !DockMenus.open && !buttons.expandOnHover
                x: buttons.nameBeside ? -width - Kirigami.Units.smallSpacing : power.width - width
                y: buttons.nameBeside ? Math.round((power.height - height) / 2)
                                      : buttons.namesBelow ? power.height + Kirigami.Units.smallSpacing : -height - Kirigami.Units.smallSpacing
                text: i18nc("@info:tooltip", "Power")
            }
        }
    }
}
