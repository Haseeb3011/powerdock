// SPDX-License-Identifier: GPL-2.0-or-later
.pragma library

// Settings one screen has for itself, kept as a list of "CONNECTOR=value"
// (ADR-093). A screen that isn't listed follows the setting for all of them.

function value(list, screen) {
    for (const entry of Array.from(list)) {
        const at = entry.indexOf("=");
        if (at >= 0 && entry.slice(0, at) === screen) {
            return entry.slice(at + 1);
        }
    }
    return "";
}

// The list with the screen's value set; "" takes the screen out.
function replaced(list, screen, newValue) {
    const others = Array.from(list).filter(entry => entry.split("=")[0] !== screen);
    return newValue === "" ? others : others.concat([screen + "=" + newValue]);
}
