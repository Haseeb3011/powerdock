// SPDX-License-Identifier: GPL-2.0-or-later
.pragma library

// How the favorites are arranged. Which apps are favorites is KDE's list; this
// only adds order and folders. A layout is a list whose entries are a favorite's
// key, or a folder: { name, keys }. All functions return a new list.

function isFolder(entry) {
    return entry !== null && typeof entry === "object";
}

// The stored text; anything unreadable is an empty layout.
function parse(text) {
    try {
        const value = JSON.parse(text);
        return Array.isArray(value) ? value : [];
    } catch (error) {
        return [];
    }
}

function _copy(layout) {
    return layout.map(entry => isFolder(entry)
        ? { name: String(entry.name || ""), keys: (Array.isArray(entry.keys) ? entry.keys : []).slice() }
        : entry);
}

// Drop emptied places; a folder with one app left is just that app.
function _tidy(layout) {
    const result = [];
    for (const entry of layout) {
        if (isFolder(entry)) {
            if (entry.keys.length > 1) {
                result.push(entry);
            } else if (entry.keys.length === 1) {
                result.push(entry.keys[0]);
            }
        } else if (entry !== null) {
            result.push(entry);
        }
    }
    return result;
}

// What to show: the stored layout, without what is no longer a favorite, and
// with new favorites at the end. `keys` are today's favorites, in KDE's order.
function reconcile(layout, keys) {
    const available = new Set(keys);
    const used = new Set();
    const take = key => {
        if (!available.has(key) || used.has(key)) {
            return false;
        }
        used.add(key);
        return true;
    };
    const result = _copy(layout).map(entry => {
        if (isFolder(entry)) {
            entry.keys = entry.keys.filter(take);
            return entry;
        }
        return take(entry) ? entry : null;
    });
    return _tidy(result.concat(keys.filter(take)));
}

// Empties the key's place, keeping every index as it was until _tidy.
function _detach(layout, key) {
    for (let i = 0; i < layout.length; ++i) {
        if (layout[i] === key) {
            layout[i] = null;
        } else if (isFolder(layout[i])) {
            layout[i].keys = layout[i].keys.filter(other => other !== key);
        }
    }
}

// Move a whole entry (app or folder) before the one now at `to`.
function moveEntry(layout, from, to) {
    const result = _copy(layout);
    if (from < 0 || from >= result.length) {
        return result;
    }
    const entry = result[from];
    result[from] = null;
    result.splice(to, 0, entry);
    return _tidy(result);
}

// Put an app, from anywhere, before the entry now at `to`.
function moveKey(layout, key, to) {
    const result = _copy(layout);
    _detach(result, key);
    result.splice(to, 0, key);
    return _tidy(result);
}

// Drop an app, from anywhere, on the entry at `onto`: into that folder, or a new
// folder of the two.
function dropOn(layout, key, onto) {
    const result = _copy(layout);
    const target = result[onto];
    if (target === undefined || target === key || (isFolder(target) && target.keys.includes(key))) {
        return result;
    }
    _detach(result, key);
    if (isFolder(target)) {
        result[onto].keys.push(key);
    } else {
        result[onto] = { name: "", keys: [target, key] };
    }
    return _tidy(result);
}

// Reorder inside a folder: put `key` before the app now at `to`.
function moveInside(layout, folder, key, to) {
    const result = _copy(layout);
    if (!isFolder(result[folder])) {
        return result;
    }
    const keys = result[folder].keys;
    const from = keys.indexOf(key);
    if (from < 0) {
        return result;
    }
    keys[from] = null;
    keys.splice(to, 0, key);
    result[folder].keys = keys.filter(other => other !== null);
    return result;
}

function rename(layout, folder, name) {
    const result = _copy(layout);
    if (isFolder(result[folder])) {
        result[folder].name = name;
    }
    return result;
}

// Put a folder's apps back where the folder was.
function ungroup(layout, folder) {
    const result = _copy(layout);
    if (isFolder(result[folder])) {
        result.splice(folder, 1, ...result[folder].keys);
    }
    return result;
}
