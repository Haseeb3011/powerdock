// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtTest

import "../src/qml/Magnifier.js" as Magnifier

TestCase {
    name: "Magnifier"

    readonly property var widths: [50, 50, 50, 50, 50]
    readonly property real range: 125
    readonly property real maxZoom: 2

    function test_scaleAt() {
        compare(Magnifier.scaleAt(0, range, maxZoom), maxZoom);
        compare(Magnifier.scaleAt(range, range, maxZoom), 1);
        compare(Magnifier.scaleAt(range * 2, range, maxZoom), 1);
        compare(Magnifier.scaleAt(-30, range, maxZoom), Magnifier.scaleAt(30, range, maxZoom));
        verify(Magnifier.scaleAt(10, range, maxZoom) > Magnifier.scaleAt(40, range, maxZoom));
        compare(Magnifier.scaleAt(0, range, 1), 1);
    }

    function test_restLayout() {
        const l = Magnifier.layout(widths, 100, range, maxZoom, 0);
        compare(l.x, [0, 50, 100, 150, 200]);
        compare(l.scale, [1, 1, 1, 1, 1]);
        compare(l.start, 0);
        compare(l.end, 250);
        compare(l.restWidth, 250);
    }

    function test_pointerPointStaysPut() {
        // Whatever slot the pointer is in, the point under it must not move.
        for (let p = 1; p < 250; p += 7) {
            const l = Magnifier.layout(widths, p, range, maxZoom, 1);
            const k = Magnifier.slotAt(l, p);
            verify(k >= 0, "pointer " + p + " is inside a slot");
            const restK = Math.floor(p / 50);
            compare(k, restK, "pointer " + p + " stays over the same icon");
        }
    }

    function test_centreIconIsLargest() {
        const l = Magnifier.layout(widths, 125, range, maxZoom, 1);
        compare(l.scale[2], maxZoom);
        verify(l.scale[1] < l.scale[2]);
        fuzzyCompare(l.scale[1], l.scale[3], 1e-9);
        verify(l.end - l.start > 250, "row grows while zoomed");
    }

    function test_continuousInPointer() {
        // No jumps in positions as the pointer moves a tiny bit.
        let prev = Magnifier.layout(widths, 0, range, maxZoom, 1);
        for (let p = 0.5; p <= 260; p += 0.5) {
            const l = Magnifier.layout(widths, p, range, maxZoom, 1);
            for (let i = 0; i < widths.length; ++i) {
                verify(Math.abs(l.x[i] - prev.x[i]) < 2, "x[" + i + "] continuous at " + p);
            }
            prev = l;
        }
    }

    function test_amountEasesToRest() {
        const half = Magnifier.layout(widths, 125, range, maxZoom, 0.5);
        fuzzyCompare(half.scale[2], 1.5, 1e-9);
        const none = Magnifier.layout(widths, 125, range, maxZoom, 0);
        compare(none.start, 0);
        compare(none.end, 250);
    }

    function test_zoomableMask() {
        const l = Magnifier.layout(widths, 125, range, maxZoom, 1, [true, true, false, true, true]);
        compare(l.scale[2], 1);
    }

    function test_empty() {
        const l = Magnifier.layout([], 10, range, maxZoom, 1);
        compare(l.x.length, 0);
        compare(l.start, 0);
        compare(l.end, 0);
    }
}
