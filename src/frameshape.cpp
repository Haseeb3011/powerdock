// SPDX-License-Identifier: GPL-2.0-or-later

#include "frameshape.h"

#include <KSvg/FrameSvg>

FrameShape::FrameShape(const QString &imagePath, const QString &prefix, QObject *parent)
    : QObject(parent)
    , m_svg(new KSvg::FrameSvg(this))
{
    m_svg->setImagePath(imagePath);
    m_svg->setElementPrefix(prefix);
    // Another Plasma Style.
    connect(m_svg, &KSvg::Svg::repaintNeeded, this, [this] {
        m_small = QSize();
    });
}

QRegion FrameShape::ask(const QSize &size)
{
    // Our own FrameSvg at the item's exact size, like Plasma's PanelView:
    // FrameSvgItem's mask() lags behind resizes.
    m_svg->resizeFrame(size);
    return m_svg->mask();
}

QRegion FrameShape::stretched(const QRegion &region, const QSize &from, const QSize &to)
{
    const int middleX = from.width() / 2;
    const int middleY = from.height() / 2;
    const int moreX = to.width() - from.width();
    const int moreY = to.height() - from.height();
    QList<QRect> rects;
    rects.reserve(region.rectCount());
    for (const QRect &r : region) {
        // Edges beyond the middle move out, so what crosses it grows. The order
        // and the rows of the rectangles stay as QRegion needs them.
        const int left = r.x() <= middleX ? r.x() : r.x() + moreX;
        const int top = r.y() <= middleY ? r.y() : r.y() + moreY;
        const int right = r.x() + r.width() <= middleX ? r.x() + r.width() : r.x() + r.width() + moreX;
        const int bottom = r.y() + r.height() <= middleY ? r.y() + r.height() : r.y() + r.height() + moreY;
        rects.append(QRect(left, top, right - left, bottom - top));
    }
    QRegion result;
    result.setRects(rects);
    return result;
}

void FrameShape::learn()
{
    // Room for the corners and a stretch of plain edge between them.
    const QSize small(m_svg->minimumDrawingWidth() + 32, m_svg->minimumDrawingHeight() + 32);
    m_outline = ask(small);
    m_plain = !m_outline.isEmpty();
    for (const QSize &more : {QSize(37, 0), QSize(0, 23), QSize(411, 58)}) {
        const QSize larger = small + more;
        m_plain = m_plain && stretched(m_outline, small, larger) == ask(larger);
    }
    m_small = small;
}

QRegion FrameShape::at(const QSizeF &size)
{
    const QSize whole = size.toSize(); // as KSvg rounds it
    if (m_small.isEmpty()) {
        learn();
    }
    if (!m_plain || whole.width() < m_small.width() || whole.height() < m_small.height()) {
        return ask(whole);
    }
    return stretched(m_outline, m_small, whole);
}
