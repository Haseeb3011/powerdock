// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.ksvg as KSvg

// The Plasma Style's frame around a tile or row that is pointed at or chosen. Lists have
// hundreds of rows and one frame at a time, so each is made when it first shows.
Loader {
    id: frame

    property bool shown: false
    property string prefix: "hover"
    property bool made: false

    onShownChanged: if (shown) made = true
    active: made
    visible: shown
    sourceComponent: KSvg.FrameSvgItem {
        imagePath: "widgets/viewitem"
        prefix: frame.prefix
    }
}
