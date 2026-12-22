// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// "View: List", with a menu of the ways to show all apps.
FlatButton {
    id: button

    required property var launcher

    implicitWidth: row.implicitWidth + Kirigami.Units.largeSpacing * 2
    implicitHeight: Kirigami.Units.gridUnit * 1.8
    onClicked: launcher.showViewMenu(button)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing

        LauncherLabel {
            anchors.verticalCenter: parent.verticalCenter
            text: DockSettings.allAppsView === 1 ? i18nc("@action:button", "View: Categories")
                                                 : i18nc("@action:button", "View: List")
        }
        Kirigami.Icon {
            anchors.verticalCenter: parent.verticalCenter
            width: Kirigami.Units.iconSizes.small
            height: width
            source: "arrow-down-symbolic"
        }
    }
}
