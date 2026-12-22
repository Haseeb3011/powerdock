// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QObject>
#include <QRegion>
#include <QSize>

namespace KSvg
{
class FrameSvg;
}

/*
 * The outline of a Plasma Style frame at any size, for the blur behind it.
 *
 * KSvg paints the whole frame and reads its transparency back for each new size,
 * and while the dock zooms every frame has one. But a frame only grows in its
 * middle: its corners stay as they are. So the outline is asked for once, at a
 * small size, and stretched there. Styles whose middle is not plain (found out by
 * comparing with KSvg at other sizes) are asked each time, as before.
 */
class FrameShape : public QObject
{
    Q_OBJECT

public:
    FrameShape(const QString &imagePath, const QString &prefix, QObject *parent = nullptr);

    QRegion at(const QSizeF &size);

    /// `region`, the outline of a frame `from` big, for one that is `to` big (no smaller).
    static QRegion stretched(const QRegion &region, const QSize &from, const QSize &to);

private:
    QRegion ask(const QSize &size);
    void learn();

    KSvg::FrameSvg *m_svg;
    QSize m_small; // the size asked for; empty until known
    QRegion m_outline;
    bool m_plain = false;
};
