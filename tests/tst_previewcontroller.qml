// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtTest

import "../src/qml"

TestCase {
    id: testCase
    name: "PreviewController"

    Component {
        id: appComponent
        Item {
            property bool canPreview: true
        }
    }

    Component {
        id: controllerComponent
        PreviewController {
            openDelay: 80
            switchDelay: 40
            closeDelay: 60
        }
    }

    property var controller
    property var first
    property var second

    function init() {
        controller = createTemporaryObject(controllerComponent, testCase);
        first = createTemporaryObject(appComponent, testCase);
        second = createTemporaryObject(appComponent, testCase);
    }

    function openFirst() {
        controller.target = first;
        tryCompare(controller, "current", first);
    }

    function test_opensOnlyAfterDelay() {
        controller.target = first;
        compare(controller.current, null);
        wait(20);
        compare(controller.current, null);
        tryCompare(controller, "current", first);
    }

    function test_passingOverDoesNotOpen() {
        controller.target = first;
        wait(20);
        controller.target = null;
        wait(150);
        compare(controller.current, null);
    }

    function test_switchesToAnotherApp() {
        openFirst();
        controller.target = second;
        compare(controller.current, first);
        tryCompare(controller, "current", second);
    }

    function test_crossingNeighbourKeepsCard() {
        openFirst();
        controller.target = second;
        wait(10);
        controller.cardHovered = true; // reached the card before the switch
        wait(120);
        compare(controller.current, first);
    }

    function test_staysWhileCardHovered() {
        openFirst();
        controller.cardHovered = true;
        controller.target = null;
        wait(150);
        compare(controller.current, first);
        controller.cardHovered = false;
        tryCompare(controller, "current", null);
    }

    function test_closesAfterLeaving() {
        openFirst();
        controller.target = null;
        compare(controller.current, first);
        tryCompare(controller, "current", null);
    }

    function test_dismissStaysClosedUntilPointerLeaves() {
        openFirst();
        controller.dismiss();
        compare(controller.current, null);
        controller.update();
        wait(150);
        compare(controller.current, null);
        controller.target = null;
        controller.target = first;
        tryCompare(controller, "current", first);
    }

    function test_inactiveClosesAtOnce() {
        openFirst();
        controller.active = false;
        compare(controller.current, null);
    }

    function test_closesWhenAppHasNoWindowsLeft() {
        openFirst();
        first.canPreview = false;
        compare(controller.current, null);
    }

    function test_pinIgnoresPointerThenExpires() {
        controller.pin(first, 150);
        controller.target = second;
        wait(60);
        compare(controller.current, first);
        controller.target = null;
        tryCompare(controller, "current", null);
    }
}
