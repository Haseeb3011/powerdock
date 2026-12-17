// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtTest

import "../src/qml/FavoriteLayout.js" as Layout

TestCase {
    name: "FavoriteLayout"

    function show(layout) {
        return JSON.stringify(layout.map(e => Layout.isFolder(e) ? [e.name, ...e.keys] : e));
    }

    function folder(name, ...keys) {
        return { name: name, keys: keys };
    }

    function test_parse() {
        compare(Layout.parse(""), []);
        compare(Layout.parse("{}"), []);
        compare(Layout.parse("[\"a\"]"), ["a"]);
    }

    function test_no_layout_keeps_kde_order() {
        compare(show(Layout.reconcile([], ["b", "a"])), '["b","a"]');
    }

    function test_layout_order_and_new_favorites_last() {
        compare(show(Layout.reconcile(["c", "a"], ["a", "b", "c"])), '["c","a","b"]');
    }

    function test_removed_favorites_leave() {
        const layout = ["a", folder("Work", "b", "c", "d"), "e"];
        compare(show(Layout.reconcile(layout, ["a", "b", "c"])), '["a",["Work","b","c"]]');
    }

    function test_folder_with_one_app_left_is_that_app() {
        compare(show(Layout.reconcile([folder("Work", "b", "c"), "a"], ["a", "c"])), '["c","a"]');
    }

    function test_duplicates_and_junk() {
        compare(show(Layout.reconcile(["a", "a", 3, null, folder("x", "a", "b", "c")], ["a", "b", "c"])),
                '["a",["x","b","c"]]');
    }

    function test_move_entry() {
        compare(show(Layout.moveEntry(["a", "b", "c"], 0, 3)), '["b","c","a"]');
        compare(show(Layout.moveEntry(["a", "b", "c"], 2, 0)), '["c","a","b"]');
        compare(show(Layout.moveEntry(["a", "b", "c"], 1, 2)), '["a","b","c"]');
    }

    function test_drop_makes_a_folder_in_the_target_place() {
        compare(show(Layout.dropOn(["a", "b", "c"], "a", 2)), '["b",["","c","a"]]');
        compare(show(Layout.dropOn(["a", "b", "c"], "c", 0)), '[["","a","c"],"b"]');
    }

    function test_drop_on_a_folder() {
        compare(show(Layout.dropOn(["a", folder("x", "b", "c")], "a", 1)), '[["x","b","c","a"]]');
    }

    function test_drop_on_itself_changes_nothing() {
        compare(show(Layout.dropOn(["a", "b"], "a", 0)), '["a","b"]');
        compare(show(Layout.dropOn([folder("x", "a", "b")], "a", 0)), '[["x","a","b"]]');
    }

    function test_drag_out_of_a_folder() {
        const layout = [folder("x", "a", "b", "c"), "d"];
        compare(show(Layout.moveKey(layout, "b", 2)), '[["x","a","c"],"d","b"]');
        compare(show(Layout.moveKey(layout, "b", 0)), '["b",["x","a","c"],"d"]');
        // The folder left with one app dissolves where it was.
        compare(show(Layout.moveKey([folder("x", "a", "b"), "d"], "a", 2)), '["b","d","a"]');
    }

    function test_from_one_folder_onto_an_app() {
        compare(show(Layout.dropOn([folder("x", "a", "b"), "d"], "a", 1)), '["b",["","d","a"]]');
    }

    function test_move_inside_a_folder() {
        const layout = [folder("x", "a", "b", "c")];
        compare(show(Layout.moveInside(layout, 0, "c", 0)), '[["x","c","a","b"]]');
        compare(show(Layout.moveInside(layout, 0, "a", 3)), '[["x","b","c","a"]]');
    }

    function test_rename_and_ungroup() {
        const layout = ["a", folder("", "b", "c"), "d"];
        compare(show(Layout.rename(layout, 1, "Games")), '["a",["Games","b","c"],"d"]');
        compare(show(Layout.ungroup(layout, 1)), '["a","b","c","d"]');
    }

    function test_functions_do_not_change_their_input() {
        const layout = ["a", folder("x", "b", "c")];
        Layout.dropOn(layout, "a", 1);
        Layout.moveKey(layout, "b", 0);
        Layout.rename(layout, 1, "y");
        compare(show(layout), '["a",["x","b","c"]]');
    }
}
