// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// A heading of a list ("All apps", "A", "Recent"), set like Plasma's own
// section header but without the line after the text. Items put inside it
// sit at the trailing side.
Item {
    id: header

    property string text
    property int level: 5
    property real textOpacity: 0.75
    default property alias contents: row.data

    implicitHeight: row.implicitHeight + row.anchors.topMargin
    implicitWidth: row.implicitWidth

    RowLayout {
        id: row
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            topMargin: Kirigami.Units.largeSpacing + Kirigami.Units.smallSpacing
        }
        spacing: Kirigami.Units.largeSpacing

        Kirigami.Heading {
            Layout.maximumWidth: row.width
            Layout.alignment: Qt.AlignVCenter
            opacity: header.textOpacity
            level: header.level
            type: Kirigami.Heading.Primary
            text: header.text
            elide: Text.ElideRight
            font.weight: Font.Bold
            Accessible.ignored: true
        }

        // Pushes what follows to the trailing side.
        Item {
            Layout.fillWidth: true
        }
    }
}
