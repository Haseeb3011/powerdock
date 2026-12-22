// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// The sizes of the window preview card. The dock's surface is made with room for the
// card, so they are known before there is one (WindowPreview.qml brings the video
// library with it and is loaded when the pointer first rests on an app with windows).
QtObject {
    id: sizes

    // The margins of the card's frame, the Plasma Style's tooltip.
    required property var margins

    readonly property int gap: Kirigami.Units.smallSpacing
    readonly property int thumbHeight: Kirigami.Units.gridUnit * 7
    readonly property int naturalThumbWidth: Kirigami.Units.gridUnit * 11
    readonly property int minimumThumbWidth: Kirigami.Units.gridUnit * 6
    readonly property int headerHeight: Math.ceil(fontMetrics.height)
    readonly property int titleHeight: Math.max(Kirigami.Units.iconSizes.smallMedium, headerHeight)
    readonly property int cellHeight: titleHeight + thumbHeight + gap * 3
    // The width of the card with its windows one under the other.
    readonly property real columnWidth: naturalThumbWidth + gap * 2 + margins.left + margins.right

    // The music row (ADR-077): reserved by the dock window whenever the setting is on,
    // shown only for an app that has a player.
    readonly property bool mediaOn: DockSettings.showMediaControls
    readonly property int mediaButtonSize: Kirigami.Units.iconSizes.smallMedium + gap * 3
    readonly property int seekRowHeight: Math.max(Kirigami.Units.gridUnit, Kirigami.Units.iconSizes.small)
    // The seek bar's part of the music row, there only for a player that can seek.
    readonly property int seekSpace: mediaOn ? gap + seekRowHeight : 0
    readonly property int mediaRowHeight: mediaOn ? seekSpace + gap + Math.max(titleHeight, mediaButtonSize) : 0

    // The card's height around a list of windows `listHeight` high, and with one row of them.
    function heightWith(listHeight) {
        return margins.top + headerHeight + gap + listHeight + mediaRowHeight + margins.bottom;
    }
    readonly property real rowHeight: heightWith(cellHeight)

    readonly property FontMetrics fontMetrics: FontMetrics {
        font: Kirigami.Theme.defaultFont
    }
}
