// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtTest

import "../src/qml/SettingsSearch.js" as SettingsSearch

TestCase {
    name: "SettingsSearch"

    readonly property var hiding: ["Hide the dock", "visibility autohide dodge", "Position", "Dock"]

    function test_part_of_a_word() {
        verify(SettingsSearch.matches("hid", hiding));
        verify(!SettingsSearch.matches("zoom", hiding));
    }

    function test_other_words_and_capitals() {
        verify(SettingsSearch.matches("AutoHide", hiding));
    }

    // In any order, and from the title, the group or the page.
    function test_every_word_has_to_fit() {
        verify(SettingsSearch.matches("dock  hide position", hiding));
        verify(!SettingsSearch.matches("hide zoom", hiding));
    }

    function test_nothing_typed_finds_nothing() {
        verify(!SettingsSearch.matches("  ", hiding));
    }

    // Two texts next to each other don't make a word together.
    function test_texts_stay_apart() {
        verify(!SettingsSearch.matches("dockvisibility", hiding));
    }
}
