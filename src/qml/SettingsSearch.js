// SPDX-License-Identifier: GPL-2.0-or-later
.pragma library

// The settings window's search (ADR-101): every word typed has to be somewhere in
// what a setting is called, the other words for it, or where it stands.

function matches(query, texts) {
    const words = query.toLowerCase().split(/\s+/).filter(word => word !== "");
    const all = texts.join(" ").toLowerCase();
    return words.length > 0 && words.every(word => all.includes(word));
}
