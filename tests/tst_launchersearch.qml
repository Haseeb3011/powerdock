// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtTest

import "../src/qml/LauncherSearch.js" as LauncherSearch

TestCase {
    name: "LauncherSearch"

    readonly property var apps: [
        { id: "org.kde.dolphin.desktop", name: "Dolphin", genericName: "File Manager", keywords: "files folders" },
        { id: "org.kde.konsole.desktop", name: "Konsole", genericName: "Terminal", keywords: "shell command" },
        { id: "systemsettings.desktop", name: "System Settings", genericName: "", keywords: "preferences" },
        { id: "org.kde.plasma-systemmonitor.desktop", name: "System Monitor", genericName: "", keywords: "processes" },
        { id: "code-oss.desktop", name: "Code - OSS", genericName: "Text Editor", keywords: "vscode" }
    ]

    function names(query) {
        return LauncherSearch.search(apps, query).map(app => app.name);
    }

    function test_emptyQueryKeepsEverythingInOrder() {
        compare(names("").length, apps.length);
        compare(names("   ")[0], "Dolphin");
    }

    function test_nameIsCaseInsensitive() {
        compare(names("DOL"), ["Dolphin"]);
    }

    function test_genericNameAndKeywords() {
        compare(names("terminal"), ["Konsole"]);
        compare(names("vscode"), ["Code - OSS"]);
    }

    function test_nameMatchRanksAboveOtherFields() {
        // "s" starts "System …"; it is only inside other names.
        compare(names("sys")[0], "System Settings");
        compare(names("sys")[1], "System Monitor");
    }

    function test_laterWordInName() {
        compare(names("monitor"), ["System Monitor"]);
    }

    function test_everyWordMustMatch() {
        compare(names("system set"), ["System Settings"]);
        compare(names("system nothing"), []);
    }
}
