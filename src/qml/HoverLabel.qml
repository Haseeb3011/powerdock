// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import io.github.haseeb3011.powerdock

// The app name shown above the hovered icon, drawn with the Plasma Style's tooltip frame.
KSvg.FrameSvgItem {
    id: label

    property alias text: textItem.text

    imagePath: "widgets/tooltip"

    // Never smaller than the frame's corners need: a style with round ones
    // would draw them over each other, as a dark line across the label.
    implicitWidth: Math.max(minimumDrawingWidth,
                            Math.ceil(textItem.implicitWidth) + margins.left + margins.right + Kirigami.Units.smallSpacing * 2)
    implicitHeight: Math.max(minimumDrawingHeight, Math.ceil(textItem.implicitHeight) + margins.top + margins.bottom)
    width: implicitWidth
    height: implicitHeight

    Text {
        id: textItem
        anchors.centerIn: parent
        color: DockTheme.tooltipTextColor
        font: Kirigami.Theme.defaultFont
        renderType: Text.NativeRendering
    }
}
