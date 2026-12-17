// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.ksvg as KSvg

// A button that is flat until pointed at, drawn as Plasma's tool buttons are.
Item {
    id: button

    readonly property alias hovered: area.containsMouse

    signal clicked

    KSvg.FrameSvgItem {
        anchors.fill: parent
        imagePath: "widgets/button"
        prefix: area.pressed ? "toolbutton-pressed" : "toolbutton-hover"
        visible: area.containsMouse
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: button.clicked()
    }
}
