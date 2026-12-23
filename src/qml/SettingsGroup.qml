// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// A framed group of SettingRows on one page of the settings window. It is there while
// one of its rows is: on its page, or among what a search found.
ColumnLayout {
    id: group

    // The settings window: its query, current page and page titles.
    required property var view
    required property string page
    property string title
    default property alias rows: list.data

    readonly property bool current: view.currentPage === page
    readonly property string pageTitle: view.pageTitle(page)
    readonly property var firstShown: Array.from(list.children).find(row => row.shown) ?? null

    visible: firstShown !== null
    spacing: Kirigami.Units.smallSpacing
    Layout.fillWidth: true

    QQC2.Label {
        Layout.fillWidth: true
        Layout.leftMargin: Kirigami.Units.smallSpacing
        Layout.topMargin: Kirigami.Units.smallSpacing
        visible: text !== ""
        elide: Text.ElideRight
        font.bold: true
        // Found by a search, it says where the settings are.
        text: group.view.query === "" ? group.title
            : group.title === "" ? group.pageTitle
            : i18nc("@title:group %1 settings page, %2 group on it", "%1: %2", group.pageTitle, group.title)
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: list.implicitHeight
        radius: Kirigami.Units.cornerRadius
        Kirigami.Theme.colorSet: Kirigami.Theme.View
        Kirigami.Theme.inherit: false
        color: Kirigami.Theme.backgroundColor
        border.color: Kirigami.ColorUtils.linearInterpolation(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.15)

        ColumnLayout {
            id: list
            readonly property var settingsGroup: group // for the rows
            width: parent.width
            spacing: 0
        }
    }
}
