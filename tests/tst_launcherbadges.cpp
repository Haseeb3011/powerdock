// SPDX-License-Identifier: GPL-2.0-or-later

#include "launcherbadges.h"

#include <QTest>

using namespace Qt::StringLiterals;

class LauncherBadgesTest : public QObject
{
    Q_OBJECT

    const QString app = u"application://org.kde.dolphin"_s;

    static void send(LauncherBadges &badges, const QString &uri, const QVariantMap &properties, const QString &sender)
    {
        const auto message = QDBusMessage::createMethodCall(sender, u"/a"_s, u"a.b"_s, u"c"_s);
        QMetaObject::invokeMethod(&badges, "onUpdate", Qt::DirectConnection, Q_ARG(QString, uri), Q_ARG(QVariantMap, properties),
                                  Q_ARG(QDBusMessage, message));
    }

    static QVariantMap entry(const LauncherBadges &badges)
    {
        return badges.entry(QUrl(u"applications:org.kde.dolphin.desktop"_s), QString());
    }

    // As Plasma's job server sends it.
    static QVariantMap job(int jobs, double progress)
    {
        return {{u"count"_s, jobs},
                {u"count-visible"_s, jobs > 0},
                {u"progress"_s, progress},
                {u"progress-visible"_s, jobs > 0},
                {u"proxied-for"_s, u"kuiserver"_s}};
    }

private Q_SLOTS:
    void jobsShowTheirNumberAndProgress()
    {
        LauncherBadges badges;
        send(badges, app, job(1, 0.4), u"org.example.plasma"_s);
        QCOMPARE(entry(badges).value(u"progressVisible"_s).toBool(), true);
        QCOMPARE(entry(badges).value(u"progress"_s).toDouble(), 0.4);
        QCOMPARE(entry(badges).value(u"count"_s).toInt(), 1);
        QCOMPARE(entry(badges).value(u"countVisible"_s).toBool(), true);

        send(badges, app, job(2, 0.4), u"org.example.plasma"_s);
        QCOMPARE(entry(badges).value(u"count"_s).toInt(), 2);

        send(badges, app, job(0, 0), u"org.example.plasma"_s);
        QVERIFY(entry(badges).isEmpty());
    }

    void theAppsOwnCountComesBack()
    {
        LauncherBadges badges;
        send(badges, app, {{u"count"_s, 7}, {u"count-visible"_s, true}}, u"org.example.app"_s);
        send(badges, app, job(2, 0.5), u"org.example.plasma"_s);
        QCOMPARE(entry(badges).value(u"count"_s).toInt(), 2);
        QCOMPARE(entry(badges).value(u"progressVisible"_s).toBool(), true);

        send(badges, app, job(0, 0), u"org.example.plasma"_s);
        QCOMPARE(entry(badges).value(u"count"_s).toInt(), 7);
        QCOMPARE(entry(badges).value(u"countVisible"_s).toBool(), true);
        QCOMPARE(entry(badges).value(u"progressVisible"_s).toBool(), false);
    }

    void eachSenderTakesWhatItSaid()
    {
        LauncherBadges badges;
        send(badges, app, {{u"count"_s, 3}, {u"count-visible"_s, true}}, u"org.example.app"_s);
        send(badges, app, job(1, 0.2), u"org.example.plasma"_s);

        QMetaObject::invokeMethod(&badges, "onServiceUnregistered", Qt::DirectConnection, Q_ARG(QString, u"org.example.app"_s));
        QCOMPARE(entry(badges).value(u"count"_s).toInt(), 1);
        QCOMPARE(entry(badges).value(u"progressVisible"_s).toBool(), true);

        QMetaObject::invokeMethod(&badges, "onServiceUnregistered", Qt::DirectConnection, Q_ARG(QString, u"org.example.plasma"_s));
        QVERIFY(entry(badges).isEmpty());
    }
};

QTEST_GUILESS_MAIN(LauncherBadgesTest)
#include "tst_launcherbadges.moc"
