// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick

// Whether the mouse has really moved. A list scrolling or appearing under a
// resting pointer reports hovering too, and must not take the keyboard's
// selection. Each list of the launcher has one (BUG-040, 047, 050).
QtObject {
    property point last: Qt.point(-1, -1)

    // For a position inside `item`, as a MouseArea gives it.
    function moved(item, x, y) {
        const at = item.mapToGlobal(x, y);
        const first = last.x < 0;
        // Under a still pointer, what slides past reports places that differ
        // by rounding.
        const real = !first && Math.hypot(at.x - last.x, at.y - last.y) > 1;
        if (first || real) {
            last = at;
        }
        return real;
    }

    function forget() {
        last = Qt.point(-1, -1);
    }
}
