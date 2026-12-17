// SPDX-License-Identifier: GPL-2.0-or-later
// Something behind the dock in the test desktop, so that blur, shadows and
// see-through surfaces can be judged. Bright and dark parts, hard edges.
import QtQuick
import org.kde.layershell as LayerShell

Window {
    visible: true
    LayerShell.Window.layer: LayerShell.Window.LayerBackground
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorBottom
                               | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
    LayerShell.Window.exclusionZone: -1

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#1d3557" }
            GradientStop { position: 0.5; color: "#e9c46a" }
            GradientStop { position: 1; color: "#7b2d8e" }
        }
        Repeater {
            model: 40
            Rectangle {
                required property int index
                x: index * 97
                width: 34
                height: parent.height
                color: index % 2 ? "#f1faee" : "#111111"
                opacity: 0.55
            }
        }
    }
}
