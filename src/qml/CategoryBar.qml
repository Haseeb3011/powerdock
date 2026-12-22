// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import io.github.haseeb3011.powerdock

// The row of categories over "All apps": "All" and one for each, the chosen one marked as the
// Style marks a selected item.
Flow {
    id: bar

    property var names: []
    // "" for all.
    property string current: ""
    signal picked(string name)

    // How wide it would be on one line.
    readonly property real lineWidth: {
        let width = 0;
        for (let i = 0; i < chips.count; ++i) {
            width += (chips.itemAt(i)?.width ?? 0) + (i > 0 ? spacing : 0);
        }
        return width;
    }

    // To the next or previous one, from the keyboard.
    function step(by) {
        const all = [""].concat(names);
        picked(all[Math.max(0, Math.min(all.length - 1, all.indexOf(current) + by))]);
    }

    spacing: Kirigami.Units.smallSpacing

    Repeater {
        id: chips
        model: [""].concat(bar.names)
        delegate: Item {
            id: chip
            required property string modelData

            width: label.implicitWidth + Kirigami.Units.largeSpacing * 2
            height: Kirigami.Units.gridUnit * 1.6

            KSvg.FrameSvgItem {
                anchors.fill: parent
                imagePath: "widgets/viewitem"
                prefix: bar.current === chip.modelData ? "selected" : "hover"
                visible: bar.current === chip.modelData || area.containsMouse
            }
            LauncherLabel {
                id: label
                anchors.centerIn: parent
                text: chip.modelData === "" ? i18nc("@action:button every category", "All") : chip.modelData
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                onClicked: bar.picked(chip.modelData)
            }
        }
    }
}
