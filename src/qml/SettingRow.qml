// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

import "SettingsSearch.js" as SettingsSearch

// One setting in a SettingsGroup: what it is called, and its control at the right.
ColumnLayout {
    id: row

    property string title
    property string note // a smaller line below the title
    property string words // what else people call it, for the search
    // Without effect as things are set now: left out of its page, greyed in a search.
    property bool available: true
    // Not on this computer at all.
    property bool applies: true
    default property alias control: place.data
    property alias controlSpacing: place.spacing

    readonly property var group: parent?.settingsGroup ?? null
    readonly property bool shown: {
        if (!applies || !group) {
            return false;
        }
        const query = group.view.query;
        return query === "" ? available && group.current
                            : SettingsSearch.matches(query, [title, words, group.title, group.pageTitle]);
    }

    visible: shown
    enabled: available
    spacing: 0
    Layout.fillWidth: true

    Kirigami.Separator {
        Layout.fillWidth: true
        visible: row.group !== null && row.group.firstShown !== row
        opacity: 0.5
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.minimumHeight: Kirigami.Units.gridUnit * 2
        Layout.leftMargin: Kirigami.Units.largeSpacing * 1.5
        Layout.rightMargin: Kirigami.Units.largeSpacing * 1.5
        Layout.topMargin: Kirigami.Units.smallSpacing
        Layout.bottomMargin: Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.largeSpacing

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            QQC2.Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: row.title
            }
            QQC2.Label {
                Layout.fillWidth: true
                visible: text !== ""
                wrapMode: Text.Wrap
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                text: row.note
            }
        }
        RowLayout {
            id: place
            spacing: Kirigami.Units.smallSpacing
        }
    }
}
