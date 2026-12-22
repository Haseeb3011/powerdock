// SPDX-License-Identifier: GPL-2.0-or-later
//
// The outline the blur gets must be the one KSvg would give, whatever the size.

#include <QStandardPaths>
#include <QTest>

#include <KSvg/FrameSvg>
#include <KSvg/ImageSet>

#include "frameshape.h"

using namespace Qt::StringLiterals;

class FrameShapeTest : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void stretching()
    {
        // A rounded box, 10 by 8: rows of 6, 10 and 6.
        QRegion box(2, 0, 6, 1);
        box += QRect(0, 1, 10, 6);
        box += QRect(2, 7, 6, 1);
        QRegion larger(2, 0, 26, 1);
        larger += QRect(0, 1, 30, 10);
        larger += QRect(2, 11, 26, 1);
        QCOMPARE(FrameShape::stretched(box, QSize(10, 8), QSize(30, 12)), larger);
        QCOMPARE(FrameShape::stretched(box, QSize(10, 8), QSize(10, 8)), box);
    }

    // Every Plasma Style installed, with the frames that are blurred.
    void sameAsKSvg_data()
    {
        QTest::addColumn<QString>("style");
        QStringList styles;
        for (const QString &dir : QStandardPaths::locateAll(QStandardPaths::GenericDataLocation, u"plasma/desktoptheme"_s, QStandardPaths::LocateDirectory)) {
            styles += QDir(dir).entryList(QDir::Dirs | QDir::NoDotAndDotDot);
        }
        styles.removeDuplicates();
        if (styles.isEmpty()) {
            QSKIP("no Plasma Style installed");
        }
        for (const QString &style : std::as_const(styles)) {
            QTest::newRow(qPrintable(style)) << style;
        }
    }
    void sameAsKSvg()
    {
        QFETCH(QString, style);
        KSvg::ImageSet set;
        set.setBasePath(u"plasma/desktoptheme/"_s);
        set.setImageSetName(style);
        for (const QString &path : {u"widgets/panel-background"_s, u"widgets/tooltip"_s, u"dialogs/background"_s}) {
            FrameShape shape(path, QString());
            shape.findChild<KSvg::FrameSvg *>()->setImageSet(&set);
            KSvg::FrameSvg svg;
            svg.setImageSet(&set);
            svg.setImagePath(path);
            for (const QSizeF size : {QSizeF(20, 12), QSizeF(300.3, 66), QSizeF(301.5, 66.5), QSizeF(812.77, 90), QSizeF(1377, 74.2), QSizeF(648, 594), QSizeF(90, 700)}) {
                svg.resizeFrame(size);
                QCOMPARE(shape.at(size), svg.mask());
            }
        }
    }
};

QTEST_MAIN(FrameShapeTest)
#include "tst_frameshape.moc"
