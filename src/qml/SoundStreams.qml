// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.plasma.private.volume
import io.github.haseeb3011.powerdock

// The sound streams of the desktop, from Plasma's volume applet (the package plasma-pa).
// In a file of its own, loaded only while a preview may offer to mute an app, so that
// without the package the dock still starts.
Item {
    id: streams

    // Goes up when a stream comes, goes, pauses or is muted: read it where stateFor() is used.
    property int revision: 0

    function matching(appId, appPid) {
        const found = [];
        for (let i = 0; i < watcher.count; ++i) {
            const stream = watcher.objectAt(i);
            if (stream && !stream.pulse.virtualStream
                    && SoundMatch.belongs(appId, appPid, stream.pid, stream.binary, stream.appName, stream.portalId)) {
                found.push(stream);
            }
        }
        return found;
    }

    // What "muted" is judged by: the streams that are playing, or all of them while paused.
    function heard(found) {
        const playing = found.filter(stream => !stream.corked);
        return playing.length > 0 ? playing : found;
    }

    // Whether the app has a stream, is playing, and whether all it plays is muted.
    function stateFor(appId, appPid) {
        const found = matching(appId, appPid);
        return {
            present: found.length > 0,
            sounding: found.some(stream => !stream.corked),
            muted: found.length > 0 && heard(found).every(stream => stream.muted)
        };
    }

    function toggleMute(appId, appPid) {
        const found = matching(appId, appPid);
        const mute = !heard(found).every(stream => stream.muted);
        found.forEach(stream => stream.pulse.muted = mute);
    }

    Instantiator {
        id: watcher
        model: SinkInputModel {}

        delegate: QtObject {
            required property var model
            readonly property var pulse: model.PulseObject
            readonly property var about: Object.assign({}, pulse.client ? pulse.client.properties : {}, pulse.properties)
            readonly property int pid: parseInt(about["application.process.id"]) || 0
            readonly property string binary: about["application.process.binary"] || ""
            readonly property string appName: about["application.name"] || ""
            readonly property string portalId: about["pipewire.access.portal.app_id"] || ""
            readonly property bool corked: pulse.corked
            readonly property bool muted: pulse.muted
            onCorkedChanged: streams.revision++
            onMutedChanged: streams.revision++
            onAboutChanged: streams.revision++
        }
        onObjectAdded: streams.revision++
        onObjectRemoved: streams.revision++
    }
}
