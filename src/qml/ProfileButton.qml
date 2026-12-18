// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// Your picture and name, as a button that opens the account settings.
FlatButton {
    id: profile

    // Wide enough for the name; the parent may set a width to cut it short.
    implicitWidth: avatar.width + Kirigami.Units.smallSpacing * 3 + Math.ceil(name.implicitWidth) + Kirigami.Units.largeSpacing
    implicitHeight: Kirigami.Units.gridUnit * 2.2
    width: implicitWidth
    height: implicitHeight

    Item {
        id: avatar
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
        id: name
        anchors {
            left: avatar.right
            right: parent.right
            leftMargin: Kirigami.Units.smallSpacing * 2
            rightMargin: Kirigami.Units.smallSpacing
            verticalCenter: parent.verticalCenter
        }
        text: AppLauncher.userName
    }
}
