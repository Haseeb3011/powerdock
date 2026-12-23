// SPDX-License-Identifier: GPL-2.0-or-later

#include <QDir>
#include <QProcess>
#include <QSignalSpy>
#include <QStandardPaths>
#include <QTcpServer>
#include <QTcpSocket>
#include <QTest>

#include "updater.h"

using namespace Qt::StringLiterals;

class TestUpdater : public QObject
{
    Q_OBJECT

private:
    // Answers every request the way GitHub would, with this status and body.
    void serve(QTcpServer &server, const QByteArray &status, const QByteArray &body)
    {
        QVERIFY(server.listen(QHostAddress::LocalHost));
        connect(&server, &QTcpServer::newConnection, &server, [&server, status, body] {
            QTcpSocket *socket = server.nextPendingConnection();
            connect(socket, &QTcpSocket::readyRead, socket, [socket, status, body] {
                socket->readAll();
                socket->write("HTTP/1.1 " + status + "\r\nContent-Length: " + QByteArray::number(body.size()) + "\r\nConnection: close\r\n\r\n" + body);
                socket->disconnectFromHost();
            });
        });
        const QByteArray url = "http://127.0.0.1:" + QByteArray::number(server.serverPort()) + "/latest";
        qputenv("POWERDOCK_UPDATE_API", url);
    }

    void record(const QByteArray &text)
    {
        QVERIFY(QDir().mkpath(Updater::stateDir()));
        QFile file(Updater::stateDir() + u"/update"_s);
        QVERIFY(file.open(QIODevice::WriteOnly));
        file.write(text);
    }

private Q_SLOTS:
    void initTestCase()
    {
        // No bus: the tests must not put notifications on anyone's screen.
        qputenv("DBUS_SESSION_BUS_ADDRESS", "unix:path=/nonexistent");
        QStandardPaths::setTestModeEnabled(true);
        QCoreApplication::setApplicationVersion(u"0.4.0"_s);
    }

    void cleanup()
    {
        QFile::remove(Updater::stateDir() + u"/update"_s);
        QFile::remove(Updater::stateDir() + u"/check.ini"_s);
    }

    void versions()
    {
        QVERIFY(Updater::isNewer(u"v0.4.1"_s, u"0.4.0"_s));
        QVERIFY(Updater::isNewer(u"0.10.0"_s, u"0.9.0"_s));
        QVERIFY(!Updater::isNewer(u"0.4.0"_s, u"0.4.0"_s));
        QVERIFY(!Updater::isNewer(u"0.3.0"_s, u"0.4.0"_s));
        QVERIFY(Updater::versionFromTag(u"v1.0; rm -rf ~"_s).isEmpty());
        QVERIFY(Updater::versionFromTag(u"main"_s).isEmpty());
    }

    void check_data()
    {
        QTest::addColumn<QByteArray>("status");
        QTest::addColumn<QByteArray>("body");
        QTest::addColumn<int>("state");
        QTest::newRow("newer") << QByteArray("200 OK") << QByteArray(R"({"tag_name":"v0.4.1"})") << int(Updater::Available);
        QTest::newRow("same") << QByteArray("200 OK") << QByteArray(R"({"tag_name":"v0.4.0"})") << int(Updater::UpToDate);
        QTest::newRow("no tag") << QByteArray("200 OK") << QByteArray("{}") << int(Updater::CheckFailed);
        QTest::newRow("not JSON") << QByteArray("200 OK") << QByteArray("<html>") << int(Updater::CheckFailed);
        QTest::newRow("refused") << QByteArray("403 Forbidden") << QByteArray("{}") << int(Updater::CheckFailed);
    }

    void check()
    {
        QFETCH(QByteArray, status);
        QFETCH(QByteArray, body);
        QFETCH(int, state);
        QTcpServer server;
        serve(server, status, body);
        Updater updater(nullptr);
        updater.check();
        QTRY_VERIFY(updater.state() != Updater::Checking);
        QCOMPARE(int(updater.state()), state);
    }

    void unreachable()
    {
        qputenv("POWERDOCK_UPDATE_API", "http://127.0.0.1:1/latest");
        Updater updater(nullptr);
        updater.check();
        QTRY_COMPARE(updater.state(), Updater::CheckFailed);
    }

    // What update.sh left behind is told only while it still says something.
    void outcomes_data()
    {
        QTest::addColumn<QByteArray>("text");
        QTest::addColumn<int>("state");
        QTest::newRow("updated") << QByteArray("state=done\nversion=0.4.0\n") << int(Updater::Updated);
        QTest::newRow("went back") << QByteArray("state=back\nversion=0.4.0\n") << int(Updater::WentBack);
        QTest::newRow("updated long ago") << QByteArray("state=done\nversion=0.3.0\n") << int(Updater::Idle);
        QTest::newRow("rolled back") << QByteArray("state=rolledback\nversion=0.4.1\n") << int(Updater::RolledBack);
        QTest::newRow("failed") << QByteArray("state=failed\nversion=0.4.1\n") << int(Updater::Failed);
        QTest::newRow("failed, then updated") << QByteArray("state=failed\nversion=0.4.0\n") << int(Updater::Idle);
        QTest::newRow("cut off") << QByteArray("state=running\nversion=0.4.1\npid=999999999\n") << int(Updater::Failed);
        QTest::newRow("running") << QByteArray("state=running\nversion=0.4.1\npid=" + QByteArray::number(QCoreApplication::applicationPid()) + "\n")
                                 << int(Updater::Installing);
    }

    void outcomes()
    {
        QFETCH(QByteArray, text);
        QFETCH(int, state);
        record(text);
        Updater updater(nullptr);
        QCOMPARE(int(updater.state()), state);
    }

    // The window asks again each time it is looked at.
    void refresh()
    {
        record("state=done\nversion=0.4.0\n");
        QTcpServer server;
        serve(server, "200 OK", R"({"tag_name":"v0.4.1"})");
        Updater updater(nullptr);
        updater.check();
        QTRY_COMPARE(updater.state(), Updater::Available);
        updater.refresh();
        QCOMPARE(updater.state(), Updater::Available); // old news
        record("state=failed\nversion=0.4.1\n");
        updater.refresh();
        QCOMPARE(updater.state(), Updater::Failed); // an update run elsewhere meanwhile
    }

    void daily()
    {
        QTcpServer server;
        serve(server, "200 OK", R"({"tag_name":"v0.4.1"})");
        QSignalSpy asked(&server, &QTcpServer::newConnection);
        {
            Updater updater(nullptr);
            updater.checkIfDue(); // not switched on
            updater.setAutomatic(true);
            updater.checkIfDue();
            QTRY_COMPARE(updater.state(), Updater::Available);
        }
        Updater updater(nullptr);
        updater.setAutomatic(true);
        QCOMPARE(updater.state(), Updater::Available); // remembered
        updater.checkIfDue(); // not a day yet
        QVERIFY(updater.findChildren<QProcess *>().isEmpty()); // so nothing was started
        QCOMPARE(asked.count(), 1);
    }

    // Offline, the daily look says nothing and tries again later.
    void dailyUnreachable()
    {
        qputenv("POWERDOCK_UPDATE_API", "http://127.0.0.1:1/latest");
        Updater updater(nullptr);
        QSignalSpy changed(&updater, &Updater::changed);
        updater.setAutomatic(true);
        updater.checkIfDue();
        QTRY_VERIFY(updater.findChildren<QProcess *>().isEmpty()); // asked, and gone
        QCOMPARE(changed.count(), 0);
        QVERIFY(!QFile::exists(Updater::stateDir() + u"/check.ini"_s));
    }
};

// The updater starts its own program to ask, so this one has to answer to that too.
int main(int argc, char **argv)
{
    if (argc == 2 && qstrcmp(argv[1], "--latest-release") == 0) {
        return Updater::printLatestRelease(argc, argv);
    }
    QCoreApplication app(argc, argv);
    TestUpdater test;
    return QTest::qExec(&test, argc, argv);
}

#include "tst_updater.moc"
