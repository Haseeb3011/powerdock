// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// An icon button of the launcher's footer, named on hover.
Item {
    id: button

    property string icon
    property string text
    // Where the name appears: to the left of the row this button is in (where
    // only the panel's blurred background is behind it: over the app list the
    // list would show through), or under or over the button.
    property bool nameBeside: false
    property bool nameBelow: false

    readonly property alias hovered: frame.hovered

    signal clicked

    width: Kirigami.Units.gridUnit * 2.2
    height: width

    FlatButton {
        id: frame
        anchors.fill: parent
        onClicked: button.clicked()

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Kirigami.Units.iconSizes.smallMedium
            height: width
            source: button.icon
        }
        HoverLabel {
            visible: frame.hovered && !DockMenus.open
            x: button.nameBeside ? -button.x - width - Kirigami.Units.smallSpacing : button.width - width
            y: button.nameBeside ? Math.round((button.height - height) / 2)
                                 : button.nameBelow ? button.height + Kirigami.Units.smallSpacing : -height - Kirigami.Units.smallSpacing
            text: button.text
        }
    }
}
