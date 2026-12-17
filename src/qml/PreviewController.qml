// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick

// Decides which app's window preview is open. Timing only, no visuals, so it
// can be unit-tested with stand-in items.
//
//  - rest on an app for openDelay to open its card
//  - with a card open, another app's card replaces it after switchDelay
//    (short, but enough to cross a neighbouring icon on the way to the card)
//  - the card stays while the pointer is on it
//  - leaving both closes it after closeDelay
Item {
    id: controller

    property bool active: true
    // The app under the pointer that has windows to show, or null.
    property Item target: null
    property bool cardHovered: false

    property int openDelay: 400
    property int switchDelay: 150
    property int closeDelay: 300

    // The app whose card is open, or null.
    property Item current: null
    readonly property bool open: current !== null

    property Item pending: null
    // An app the user just clicked: no card until the pointer has left it.
    property Item suppressed: null
    // Held open regardless of the pointer (used by `powerdock --preview`).
    property bool pinned: false

    function update() {
        if (!active) {
            close();
            return;
        }
        if (suppressed && target !== suppressed) {
            suppressed = null;
        }
        if (pinned) {
            return;
        }
        if (cardHovered) {
            timer.stop();
            return;
        }
        const next = target === suppressed ? null : target;
        if (next === current) {
            timer.stop();
            return;
        }
        if (next === null && current === null) {
            timer.stop();
            return;
        }
        pending = next;
        timer.interval = next === null ? closeDelay : (current ? switchDelay : openDelay);
        timer.restart();
    }

    function close() {
        timer.stop();
        pinTimer.stop();
        pinned = false;
        pending = null;
        current = null;
    }

    // Close now and stay closed while the pointer remains on the same app.
    function dismiss() {
        suppressed = target;
        close();
    }

    // Open an app's card without the pointer, for `duration` ms.
    function pin(item, duration) {
        close();
        pinned = true;
        current = item;
        pinTimer.interval = duration;
        pinTimer.restart();
    }

    onActiveChanged: update()
    onTargetChanged: update()
    onCardHoveredChanged: update()

    Timer {
        id: timer
        onTriggered: controller.current = controller.pending
    }

    Timer {
        id: pinTimer
        onTriggered: controller.close()
    }

    // All of the app's windows were closed.
    Connections {
        target: controller.current
        ignoreUnknownSignals: true
        function onCanPreviewChanged() {
            if (controller.current && !controller.current.canPreview) {
                controller.close();
            }
        }
    }
}
