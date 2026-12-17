.pragma library
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Ranking for the app launcher's search. Pure functions, unit-tested.

// How well one typed word matches one app; 0 means not at all.
function wordScore(app, word) {
    const name = (app.name || "").toLowerCase();
    if (name.startsWith(word)) {
        return 100;
    }
    if (name.split(/[\s\-_.()]+/).some(part => part.startsWith(word))) {
        return 80;
    }
    if (name.includes(word)) {
        return 60;
    }
    if ((app.genericName || "").toLowerCase().includes(word)) {
        return 40;
    }
    if ((app.keywords || "").toLowerCase().includes(word)) {
        return 30;
    }
    if ((app.id || "").toLowerCase().includes(word)) {
        return 20;
    }
    return 0;
}

// The apps matching `query`, best first. Every word has to match somewhere.
// An empty query returns every app in the order given.
function search(apps, query) {
    const words = (query || "").toLowerCase().split(/\s+/).filter(w => w.length > 0);
    if (words.length === 0) {
        return apps;
    }
    const matches = [];
    for (let i = 0; i < apps.length; ++i) {
        let total = 0;
        let all = true;
        for (const word of words) {
            const score = wordScore(apps[i], word);
            if (score === 0) {
                all = false;
                break;
            }
            total += score;
        }
        if (all) {
            matches.push({ app: apps[i], score: total, order: i });
        }
    }
    matches.sort((a, b) => b.score - a.score || a.order - b.order);
    return matches.map(m => m.app);
}
