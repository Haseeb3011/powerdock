.pragma library
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Parabolic ("fisheye") magnification for the dock.
// Pure functions only, so they can be unit-tested without a window.


// Scale of one icon whose rest centre is `distance` px away from the pointer.
// A cos² bell: maxZoom at distance 0, falling smoothly to 1 at `range`.
function scaleAt(distance, range, maxZoom) {
    const d = Math.abs(distance);
    if (range <= 0 || maxZoom <= 1 || d >= range) {
        return 1;
    }
    const c = Math.cos(Math.PI * d / (2 * range));
    return 1 + (maxZoom - 1) * c * c;
}

// Lay out a row of slots along the dock axis.
//
// widths   rest width of each slot (px)
// pointer  pointer position in rest coordinates (0 = start of the first slot)
// range    distance (px) at which magnification fades out
// maxZoom  scale of a slot directly under the pointer
// amount   0..1, used to ease magnification in and out
// zoomable optional array of booleans; false keeps a slot at rest size
//
// Returns { x, width, scale, start, end, restWidth }: per-slot positions and
// sizes in rest coordinates, plus the extent of the whole (zoomed) row.
// The point under the pointer stays under the pointer, so the icon you are
// aiming at never slides away while the row grows around it.
function layout(widths, pointer, range, maxZoom, amount, zoomable) {
    const n = widths.length;
    const x = new Array(n);
    const width = new Array(n);
    const scale = new Array(n);

    const restStart = new Array(n);
    let restWidth = 0;
    for (let i = 0; i < n; ++i) {
        restStart[i] = restWidth;
        restWidth += widths[i];
    }

    const zooming = amount > 0 && maxZoom > 1 && pointer !== undefined && pointer !== null;

    let total = 0;
    for (let i = 0; i < n; ++i) {
        let s = 1;
        if (zooming && (!zoomable || zoomable[i])) {
            const centre = restStart[i] + widths[i] / 2;
            s = 1 + (scaleAt(centre - pointer, range, maxZoom) - 1) * amount;
        }
        scale[i] = s;
        width[i] = widths[i] * s;
        x[i] = total;
        total += width[i];
    }

    let offset = 0;
    if (zooming && n > 0) {
        let zoomedPointer;
        if (pointer <= 0) {
            zoomedPointer = pointer;
        } else if (pointer >= restWidth) {
            zoomedPointer = total + (pointer - restWidth);
        } else {
            let k = 0;
            while (k < n - 1 && restStart[k + 1] <= pointer) {
                ++k;
            }
            const f = (pointer - restStart[k]) / widths[k];
            zoomedPointer = x[k] + f * width[k];
        }
        offset = pointer - zoomedPointer;
        for (let i = 0; i < n; ++i) {
            x[i] += offset;
        }
    }

    return {
        x: x,
        width: width,
        scale: scale,
        start: offset,
        end: offset + total,
        restWidth: restWidth
    };
}

// Index of the slot containing `pos` (in the same coordinates as layout().x), or -1.
function slotAt(result, pos) {
    for (let i = 0; i < result.x.length; ++i) {
        if (pos >= result.x[i] && pos < result.x[i] + result.width[i]) {
            return i;
        }
    }
    return -1;
}
