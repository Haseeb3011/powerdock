// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtTest

import "../src/qml/ScreenValues.js" as ScreenValues

TestCase {
    name: "ScreenValues"

    function test_a_screen_not_listed_has_no_value() {
        compare(ScreenValues.value([], "DP-1"), "");
        compare(ScreenValues.value(["HDMI-A-1=64"], "DP-1"), "");
    }

    function test_value_of_a_listed_screen() {
        compare(ScreenValues.value(["HDMI-A-1=64", "DP-1=AutoHide"], "DP-1"), "AutoHide");
    }

    // "DP-1" must not answer for "DP-10", nor the other way round.
    function test_names_match_whole() {
        compare(ScreenValues.value(["DP-10=32"], "DP-1"), "");
        compare(ScreenValues.replaced(["DP-10=32"], "DP-1", "48"), ["DP-10=32", "DP-1=48"]);
    }

    function test_replaced_keeps_the_other_screens() {
        compare(ScreenValues.replaced(["DP-1=32", "HDMI-A-1=64"], "DP-1", "48"), ["HDMI-A-1=64", "DP-1=48"]);
    }

    function test_empty_takes_the_screen_out() {
        compare(ScreenValues.replaced(["DP-1=32", "HDMI-A-1=64"], "DP-1", ""), ["HDMI-A-1=64"]);
    }
}
