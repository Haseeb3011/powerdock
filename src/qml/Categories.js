// SPDX-License-Identifier: GPL-2.0-or-later
.pragma library

// The categories of "All apps": [{ name, apps }], by name. `apps` are as AppLauncher gives them.
// An app in no category, and a category of fewer than three apps, go under `other`, which comes
// last (as in Windows' start menu). Within each, the apps of `used` come first, in its order.
function groups(apps, other, used) {
    const least = 3;
    const named = new Map();
    let rest = [];
    for (const app of apps) {
        if (!app.category || app.category === other) {
            rest.push(app);
        } else if (named.has(app.category)) {
            named.get(app.category).push(app);
        } else {
            named.set(app.category, [app]);
        }
    }
    const result = [];
    for (const name of Array.from(named.keys()).sort((a, b) => a.localeCompare(b))) {
        const list = named.get(name);
        if (list.length < least) {
            rest = rest.concat(list);
        } else {
            result.push({ name: name, apps: list });
        }
    }
    if (rest.length > 0) {
        result.push({ name: other, apps: rest });
    }
    const rank = new Map((used ?? []).map((id, index) => [id, index]));
    const place = app => rank.has(app.id) ? rank.get(app.id) : rank.size;
    for (const group of result) {
        group.apps = group.apps.slice().sort((a, b) => place(a) - place(b) || a.name.localeCompare(b.name));
    }
    return result;
}

// The apps of one category, in the order of `apps`; all of them for "".
function within(apps, all, category) {
    if (category === "") {
        return apps;
    }
    const group = all.find(g => g.name === category);
    const ids = new Set((group?.apps ?? []).map(app => app.id));
    return apps.filter(app => ids.has(app.id));
}
