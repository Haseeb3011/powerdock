// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// Lock, Log Out, Restart and Shut Down, named on hover.
Row {
    id: buttons

    // Where the names appear: under the buttons if they are at the top.
    property bool namesBelow: false

    signal chosen

    spacing: Kirigami.Units.smallSpacing

    Repeater {
        model: [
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
}
