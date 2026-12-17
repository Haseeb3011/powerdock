// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import io.github.haseeb3011.powerdock

// Text on the launcher, in the Plasma Style's colour.
Text {
    color: DockTheme.textColor
    font: Kirigami.Theme.defaultFont
    renderType: Text.NativeRendering
    textFormat: Text.PlainText
    elide: Text.ElideRight
}
