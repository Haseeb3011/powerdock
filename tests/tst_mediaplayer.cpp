// SPDX-License-Identifier: GPL-2.0-or-later

#include "mediaplayer.h"

#include <QTest>

using namespace Qt::StringLiterals;

class MediaPlayerTest : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void matches_data()
    {
        QTest::addColumn<QString>("app");
        QTest::addColumn<QString>("entry");
        QTest::addColumn<QString>("bus");
        QTest::addColumn<int>("appPid");
        QTest::addColumn<int>("playerPid");
        QTest::addColumn<bool>("expected");

        const QString p = u"org.mpris.MediaPlayer2."_s;
        QTest::newRow("same entry") << u"spotify"_s << u"spotify"_s << p + u"spotify"_s << 0 << 0 << true;
        QTest::newRow("desktop suffix") << u"spotify.desktop"_s << u"spotify"_s << p + u"spotify"_s << 0 << 0 << true;
        QTest::newRow("launcher") << u"spotify-launcher"_s << u"spotify"_s << p + u"spotify"_s << 0 << 0 << true;
        QTest::newRow("browser bus name") << u"brave-browser"_s << u""_s << p + u"brave.instance502118"_s << 0 << 0 << true;
        QTest::newRow("browser wrong entry") << u"brave-browser"_s << u"code-oss"_s << p + u"brave.instance1"_s << 0 << 0 << true;
        QTest::newRow("firefox") << u"org.mozilla.firefox"_s << u"firefox"_s << p + u"firefox.instance_1_2"_s << 0 << 0 << true;
        QTest::newRow("reverse domain entry") << u"org.kde.dolphin"_s << u"org.kde.dolphin"_s << p + u"dolphin"_s << 0 << 0 << true;
        QTest::newRow("other app") << u"org.kde.dolphin"_s << u"spotify"_s << p + u"spotify"_s << 0 << 0 << false;
        QTest::newRow("other browser") << u"firefox"_s << u""_s << p + u"chromium.instance2"_s << 0 << 0 << false;
        QTest::newRow("prefix is not enough") << u"spotifyd-gui"_s << u"spotify"_s << p + u"spotify"_s << 0 << 0 << false;
        QTest::newRow("brave under another program's name, other process") << u"code-oss"_s << u"code-oss"_s << p + u"brave.instance1"_s << 100 << 200 << false;
        QTest::newRow("brave, same process") << u"brave-browser"_s << u"code-oss"_s << p + u"brave.instance1"_s << 200 << 200 << true;
        QTest::newRow("same process, different names") << u"org.example.app"_s << u"other"_s << p + u"other"_s << 7 << 7 << true;
        QTest::newRow("sandboxed player: the names decide") << u"spotify"_s << u"spotify"_s << p + u"spotify"_s << 7 << 0 << true;
        QTest::newRow("no app") << u""_s << u"spotify"_s << p + u"spotify"_s << 0 << 0 << false;
    }

    void matches()
    {
        QFETCH(QString, app);
        QFETCH(QString, entry);
        QFETCH(QString, bus);
        QFETCH(int, appPid);
        QFETCH(int, playerPid);
        QFETCH(bool, expected);
        QCOMPARE(MediaPlayer::matches(app, entry, bus, appPid, playerPid), expected);
    }

    void timeText()
    {
        QCOMPARE(MediaPlayer::timeText(0), u"0:00"_s);
        QCOMPARE(MediaPlayer::timeText(-5000000), u"0:00"_s);
        QCOMPARE(MediaPlayer::timeText(9999999), u"0:09"_s);
        QCOMPARE(MediaPlayer::timeText(77000000), u"1:17"_s);
        QCOMPARE(MediaPlayer::timeText(3599000000), u"59:59"_s);
        QCOMPARE(MediaPlayer::timeText(3723000000), u"1:02:03"_s);
    }
};

QTEST_GUILESS_MAIN(MediaPlayerTest)
#include "tst_mediaplayer.moc"
