// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import io.github.haseeb3011.powerdock

import "LauncherSearch.js" as LauncherSearch

// A basic app launcher: search, a grid of applications and session buttons,
// on the Plasma Style's popup frame.
LauncherWindow {
    id: launcher

    // Space between the card and the bottom of the screen (the dock's height).
    property int bottomOffset: 0

    title: "PowerDock Launcher"
    blurItems: [card]

    readonly property var results: LauncherSearch.search(AppLauncher.apps, input.text)
    onResultsChanged: grid.currentIndex = 0

    // Set once the window has had focus, so losing it can close the launcher.
    property bool wasActive: false

    function open() {
        input.text = "";
        grid.currentIndex = 0;
        grid.positionViewAtBeginning();
        wasActive = false;
        show();
        requestActivate();
        input.forceActiveFocus();
    }

    function close() {
        hide();
    }

    function launchCurrent() {
        const app = results[grid.currentIndex];
        if (app) {
            close();
            AppLauncher.launch(app.id);
        }
    }

    onActiveChanged: {
        if (active) {
            wasActive = true;
        } else if (wasActive) {
            close();
        }
    }

    // A click anywhere outside the card closes the launcher.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: launcher.close()
    }

    KSvg.FrameSvgItem {
        anchors {
            fill: card
            topMargin: -margins.top
            leftMargin: -margins.left
            rightMargin: -margins.right
            bottomMargin: -margins.bottom
        }
        imagePath: "dialogs/background"
        prefix: "shadow"
    }

    KSvg.FrameSvgItem {
        id: card
        imagePath: "dialogs/background"
        width: Math.min(Kirigami.Units.gridUnit * 34, launcher.width - Kirigami.Units.gridUnit * 2)
        height: Math.min(Kirigami.Units.gridUnit * 30, launcher.height - launcher.bottomOffset - Kirigami.Units.gridUnit * 2)
        x: Math.round((launcher.width - width) / 2)
        y: launcher.height - launcher.bottomOffset - height

        // Swallow clicks on the card's empty areas.
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        Item {
            id: content
            anchors {
                fill: parent
                leftMargin: card.margins.left + Kirigami.Units.largeSpacing
                rightMargin: card.margins.right + Kirigami.Units.largeSpacing
                topMargin: card.margins.top + Kirigami.Units.largeSpacing
                bottomMargin: card.margins.bottom + Kirigami.Units.largeSpacing
            }

            KSvg.FrameSvgItem {
                id: searchField
                width: parent.width
                height: Kirigami.Units.gridUnit * 2.2
                imagePath: "widgets/lineedit"
                prefix: "base"

                Kirigami.Icon {
                    id: searchIcon
                    x: Kirigami.Units.largeSpacing
                    anchors.verticalCenter: parent.verticalCenter
                    width: Kirigami.Units.iconSizes.small
                    height: width
                    source: "search"
                }

                TextInput {
                    id: input
                    anchors {
                        left: searchIcon.right
                        right: parent.right
                        leftMargin: Kirigami.Units.largeSpacing
                        rightMargin: Kirigami.Units.largeSpacing
                        verticalCenter: parent.verticalCenter
                    }
                    clip: true
                    color: DockTheme.textColor
                    selectionColor: DockTheme.highlightColor
                    selectedTextColor: DockTheme.highlightedTextColor
                    font: Kirigami.Theme.defaultFont
                    renderType: Text.NativeRendering

                    Keys.onEscapePressed: {
                        if (text !== "") {
                            text = "";
                        } else {
                            launcher.close();
                        }
                    }
                    Keys.onReturnPressed: launcher.launchCurrent()
                    Keys.onEnterPressed: launcher.launchCurrent()
                    Keys.onDownPressed: grid.moveCurrentIndexDown()
                    Keys.onUpPressed: grid.moveCurrentIndexUp()
                    Keys.onTabPressed: grid.moveCurrentIndexRight()
                    Keys.onBacktabPressed: grid.moveCurrentIndexLeft()
                    // Left and Right move the text cursor while there is text.
                    Keys.onLeftPressed: event => {
                        if (text === "") {
                            grid.moveCurrentIndexLeft();
                        } else {
                            event.accepted = false;
                        }
                    }
                    Keys.onRightPressed: event => {
                        if (text === "") {
                            grid.moveCurrentIndexRight();
                        } else {
                            event.accepted = false;
                        }
                    }

                    Text {
                        visible: input.text === ""
                        anchors.fill: parent
                        text: i18nc("@info:placeholder", "Search applications…")
                        color: DockTheme.textColor
                        opacity: 0.55
                        font: input.font
                        renderType: Text.NativeRendering
                    }
                }
            }

            GridView {
                id: grid
                anchors {
                    top: searchField.bottom
                    bottom: footer.top
                    left: parent.left
                    right: parent.right
                    topMargin: Kirigami.Units.largeSpacing
                    bottomMargin: Kirigami.Units.largeSpacing
                }
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                readonly property int columns: 5
                cellWidth: Math.floor(width / columns)
                cellHeight: Kirigami.Units.gridUnit * 6
                model: launcher.results
                highlightMoveDuration: 0
                highlight: KSvg.FrameSvgItem {
                    imagePath: "widgets/viewitem"
                    prefix: "hover"
                }

                delegate: Item {
                    id: cell
                    required property var modelData
                    required property int index

                    width: grid.cellWidth
                    height: grid.cellHeight

                    Kirigami.Icon {
                        id: appIcon
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: Kirigami.Units.largeSpacing
                        width: Kirigami.Units.iconSizes.large
                        height: width
                        source: cell.modelData.icon
                    }
                    Text {
                        anchors {
                            top: appIcon.bottom
                            left: parent.left
                            right: parent.right
                            margins: Kirigami.Units.smallSpacing
                        }
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        text: cell.modelData.name
                        color: DockTheme.textColor
                        font: Kirigami.Theme.smallFont
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        // Not on enter: the grid appearing under a resting pointer
                        // must not steal the keyboard selection.
                        onPositionChanged: grid.currentIndex = cell.index
                        onClicked: {
                            grid.currentIndex = cell.index;
                            launcher.launchCurrent();
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: grid
                visible: launcher.results.length === 0
                text: i18nc("@info", "No applications found")
                color: DockTheme.textColor
                opacity: 0.6
                font: Kirigami.Theme.defaultFont
                renderType: Text.NativeRendering
            }

            Row {
                id: footer
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                spacing: Kirigami.Units.smallSpacing

                Repeater {
                    model: [
                        { icon: "system-lock-screen", text: i18nc("@action:button", "Lock"), run: () => AppLauncher.lockScreen() },
                        { icon: "system-log-out", text: i18nc("@action:button", "Log Out"), run: () => AppLauncher.logOut() },
                        { icon: "system-reboot", text: i18nc("@action:button", "Restart"), run: () => AppLauncher.restart() },
                        { icon: "system-shutdown", text: i18nc("@action:button", "Shut Down"), run: () => AppLauncher.shutDown() }
                    ]
                    delegate: Item {
                        id: action
                        required property var modelData
                        width: actionRow.implicitWidth + Kirigami.Units.largeSpacing * 2
                        height: Kirigami.Units.gridUnit * 2

                        KSvg.FrameSvgItem {
                            anchors.fill: parent
                            imagePath: "widgets/viewitem"
                            prefix: "hover"
                            visible: actionArea.containsMouse
                        }
                        Row {
                            id: actionRow
                            anchors.centerIn: parent
                            spacing: Kirigami.Units.smallSpacing
                            Kirigami.Icon {
                                width: Kirigami.Units.iconSizes.smallMedium
                                height: width
                                source: action.modelData.icon
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: action.modelData.text
                                color: DockTheme.textColor
                                font: Kirigami.Theme.defaultFont
                                renderType: Text.NativeRendering
                            }
                        }
                        MouseArea {
                            id: actionArea
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                launcher.close();
                                action.modelData.run();
                            }
                        }
                    }
                }
            }
        }
    }
}
