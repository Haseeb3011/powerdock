// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.extras as PlasmaExtras
import io.github.haseeb3011.powerdock

// The launcher's search field: Plasma's own. It keeps the keyboard, so it also
// passes on the keys that move through whatever is shown below it.
Item {
    id: field

    property alias text: input.text

    signal navigate(int columns, int rows)
    signal accepted
    signal escaped

    function take() {
        input.forceActiveFocus();
    }

    implicitHeight: Math.max(input.implicitHeight, Kirigami.Units.gridUnit * 2.2)

    PlasmaExtras.SearchField {
        id: input
        anchors.fill: parent

        color: DockTheme.textColor
        placeholderTextColor: Qt.alpha(DockTheme.textColor, 0.55)
        selectionColor: DockTheme.highlightColor
        selectedTextColor: DockTheme.highlightedTextColor
        placeholderText: i18nc("@info:placeholder", "Search apps and files…")

        Keys.onEscapePressed: field.escaped()
        Keys.onReturnPressed: field.accepted()
        Keys.onEnterPressed: field.accepted()
        Keys.onDownPressed: field.navigate(0, 1)
        Keys.onUpPressed: field.navigate(0, -1)
        Keys.onTabPressed: field.navigate(1, 0)
        Keys.onBacktabPressed: field.navigate(-1, 0)
        // Left and Right move the text cursor while there is text.
        Keys.onLeftPressed: event => {
            if (text === "") {
                field.navigate(-1, 0);
            } else {
                event.accepted = false;
            }
        }
        Keys.onRightPressed: event => {
            if (text === "") {
                field.navigate(1, 0);
            } else {
                event.accepted = false;
            }
        }
    }
}
