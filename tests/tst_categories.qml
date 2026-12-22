// SPDX-License-Identifier: GPL-2.0-or-later
import QtQuick
import QtTest
import "../src/qml/Categories.js" as Categories

TestCase {
    name: "Categories"

    function app(id, category) {
        return { id: id, name: id, category: category };
    }
    readonly property var apps: [app("a", "Games"), app("b", "Games"), app("c", "Games"), app("d", "Help"),
                                 app("e", ""), app("f", "Art"), app("g", "Art"), app("h", "Art")]
    function names(list) {
        return list.map(x => x.name ?? x.id).join(" ");
    }

    function test_smallAndUncategorisedGoLast() {
        const groups = Categories.groups(apps, "Other", []);
        compare(names(groups), "Art Games Other");
        compare(names(groups[2].apps), "d e");
    }

    function test_mostUsedFirstThenByName() {
        const groups = Categories.groups(apps, "Other", ["c", "zzz", "b"]);
        compare(names(groups[1].apps), "c b a");
    }

    function test_noOtherWhenNotNeeded() {
        compare(names(Categories.groups(apps.slice(0, 3), "Other", [])), "Games");
    }

    function test_within() {
        const groups = Categories.groups(apps, "Other", ["b"]);
        compare(names(Categories.within(apps, groups, "Games")), "a b c");
        compare(names(Categories.within(apps, groups, "Other")), "d e");
        compare(Categories.within(apps, groups, "").length, apps.length);
    }
}
