// Run by `nest audit`: themed frames drawn smaller than their corners need,
// which some Plasma Styles show as dark lines (BUG-048).
(function () {
    const bad = [];
    let seen = 0;
    function walk(item) {
        if (!item || !item.visible) {
            return;
        }
        if (item.minimumDrawingHeight !== undefined) {
            seen++;
            if (item.height + 0.5 < item.minimumDrawingHeight || item.width + 0.5 < item.minimumDrawingWidth) {
                bad.push(item.imagePath + " " + item.prefix + " " + Math.round(item.width) + "x" + Math.round(item.height)
                         + " needs " + item.minimumDrawingWidth + "x" + item.minimumDrawingHeight);
            }
        }
        for (const child of item.children) {
            walk(child);
        }
    }
    for (const dock of dockList()) {
        walk(dock.contentItem);
    }
    if (launcherWindow && launcherWindow.visible) {
        walk(launcherWindow.contentItem);
    }
    return seen + " frames, " + bad.length + " too small" + (bad.length ? ": " + bad.join("; ") : "");
})()
