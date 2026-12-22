// SPDX-License-Identifier: GPL-2.0-or-later

#include "soundmatch.h"

#include <QMap>
#include <QTest>

using namespace Qt::StringLiterals;

class SoundMatchTest : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void matches_data()
    {
        QTest::addColumn<QString>("app");
        QTest::addColumn<int>("appPid");
        QTest::addColumn<int>("streamPid");
        QTest::addColumn<QString>("binary");
        QTest::addColumn<QString>("name");
        QTest::addColumn<QString>("portal");
        QTest::addColumn<bool>("expected");

        QTest::newRow("same process") << u"mpv"_s << 10 << 10 << u"mpv"_s << u"mpv"_s << u""_s << true;
        QTest::newRow("browser helper") << u"brave-browser"_s << 100 << 120 << u"brave"_s << u"Brave"_s << u""_s << true;
        QTest::newRow("electron helper, window process") << u"discord"_s << 200 << 210 << u"electron"_s << u"Chromium"_s << u""_s << true;
        QTest::newRow("electron helper, other app") << u"slack"_s << 999 << 210 << u"electron"_s << u"Chromium"_s << u""_s << false;
        QTest::newRow("player started from a terminal is not the terminal's") << u"org.kde.konsole"_s << 300 << 320 << u"mpv"_s << u"mpv"_s << u""_s << false;
        QTest::newRow("that player, by its name") << u"mpv"_s << 0 << 320 << u"mpv"_s << u"mpv"_s << u""_s << true;
        QTest::newRow("tray app without a window") << u"spotify-launcher"_s << 0 << 400 << u"spotify"_s << u"spotify"_s << u""_s << true;
        QTest::newRow("reverse domain id") << u"org.mozilla.firefox"_s << 0 << 500 << u"firefox"_s << u"Firefox"_s << u""_s << true;
        QTest::newRow("sandboxed, its own") << u"com.spotify.Client"_s << 7 << 2 << u"spotify"_s << u"Spotify"_s << u"com.spotify.Client"_s << true;
        QTest::newRow("sandboxed, not ours") << u"spotify"_s << 0 << 2 << u"spotify"_s << u"Spotify"_s << u"com.spotify.Client"_s << false;
        QTest::newRow("Chromium as a name says nothing") << u"chromium"_s << 0 << 600 << u"brave"_s << u"Chromium"_s << u""_s << false;
        QTest::newRow("Chromium itself") << u"chromium"_s << 0 << 600 << u"chromium"_s << u"Chromium"_s << u""_s << true;
        QTest::newRow("python says nothing") << u"python"_s << 0 << 700 << u"python"_s << u"python"_s << u""_s << false;
        QTest::newRow("another app") << u"org.kde.dolphin"_s << 800 << 10 << u"mpv"_s << u"mpv"_s << u""_s << false;
        QTest::newRow("no app id") << u""_s << 10 << 10 << u"mpv"_s << u"mpv"_s << u""_s << false;
    }

    void matches()
    {
        QFETCH(QString, app);
        QFETCH(int, appPid);
        QFETCH(int, streamPid);
        QFETCH(QString, binary);
        QFETCH(QString, name);
        QFETCH(QString, portal);
        QFETCH(bool, expected);

        const QMap<int, SoundMatch::Process> table{
            {10, {1, u"mpv"_s}},
            // brave > zygote (brave) > audio (brave)
            {100, {1, u"brave"_s}}, {110, {100, u"brave"_s}}, {120, {110, u"brave"_s}},
            {200, {1, u"electron"_s}}, {210, {200, u"electron"_s}},
            // konsole > fish > mpv
            {300, {1, u"konsole"_s}}, {310, {300, u"fish"_s}}, {320, {310, u"mpv"_s}},
        };
        const auto process = [&table](int pid) {
            return table.value(pid);
        };
        QCOMPARE(SoundMatch::matches(app, appPid, streamPid, binary, name, portal, process), expected);
    }
};

QTEST_MAIN(SoundMatchTest)
#include "tst_soundmatch.moc"
