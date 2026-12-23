// SPDX-License-Identifier: GPL-2.0-or-later

#include "updater.h"

#include <KLocalizedString>
#include <KTerminalLauncherJob>

#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingReply>
#include <QDateTime>
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QProcess>
#include <QQmlEngine>
#include <QRegularExpression>
#include <QSettings>
#include <QStandardPaths>
#include <QUrl>
#include <QVersionNumber>

using namespace Qt::StringLiterals;

namespace
{
QString script()
{
    return QDir::cleanPath(QCoreApplication::applicationDirPath() + u"/../share/powerdock/update.sh"_s);
}

QString readFile(const QString &path)
{
    QFile file(path);
    return file.open(QIODevice::ReadOnly) ? QString::fromUtf8(file.readAll()) : QString();
}

// When it last looked, what it found, and what it has told of.
QString checkFile()
{
    return Updater::stateDir() + u"/check.ini"_s;
}

constexpr qint64 oneDay = 24 * 60 * 60;
}

Updater::Updater(QObject *parent)
    : QObject(parent)
{
    // Runs only while update.sh does.
    m_watch.setInterval(700);
    connect(&m_watch, &QTimer::timeout, this, &Updater::readRecord);
    // A minute after the start, out of the way of the login, then every hour only to see
    // whether a day has passed: a timer does not count the time asleep.
    connect(&m_daily, &QTimer::timeout, this, [this] {
        m_daily.setInterval(60 * 60 * 1000);
        checkIfDue();
    });
    readRecord(); // what became of the last update
}

Updater *Updater::instance()
{
    static auto *updater = new Updater(qApp);
    return updater;
}

Updater *Updater::create(QQmlEngine *, QJSEngine *)
{
    QJSEngine::setObjectOwnership(instance(), QJSEngine::CppOwnership);
    return instance();
}

void Updater::setAutomatic(bool on)
{
    m_automatic = on;
    if (!on) {
        m_daily.stop();
        return;
    }
    m_daily.start(60 * 1000);
    // What the last look found, so that it shows before the next one.
    const QString latest = versionFromTag(QSettings(checkFile(), QSettings::IniFormat).value(u"latest"_s).toString());
    if (m_state == Idle && isNewer(latest, QCoreApplication::applicationVersion())) {
        m_version = latest;
        setState(Available);
    }
}

void Updater::checkIfDue()
{
    if (!m_automatic) {
        return;
    }
    const qint64 since = QDateTime::currentSecsSinceEpoch() - QSettings(checkFile(), QSettings::IniFormat).value(u"checked"_s).toLongLong();
    if (since >= 0 && since < oneDay) {
        return;
    }
    fetch(true);
}

Updater::State Updater::state() const
{
    return m_state;
}

QString Updater::version() const
{
    return m_version;
}

QString Updater::message() const
{
    return m_message;
}

QString Updater::previousVersion() const
{
    const QString kept = QDir::cleanPath(QCoreApplication::applicationDirPath() + u"/../share/powerdock/previous"_s);
    if (!canInstall() || !QFile::exists(kept + u"/bin/powerdock"_s)) {
        return {};
    }
    return versionFromTag(readFile(kept + u"/share/powerdock/version"_s).trimmed());
}

bool Updater::canInstall() const
{
    return QCoreApplication::applicationDirPath() == QDir::homePath() + u"/.local/bin"_s && QFile::exists(script());
}

QString Updater::versionFromTag(const QString &tag)
{
    static const QRegularExpression pattern(u"^v?(\\d+(\\.\\d+){1,3})$"_s);
    const auto match = pattern.match(tag);
    return match.hasMatch() ? match.captured(1) : QString();
}

bool Updater::isNewer(const QString &latest, const QString &current)
{
    const QString a = versionFromTag(latest);
    const QString b = versionFromTag(current);
    return !a.isEmpty() && !b.isEmpty() && QVersionNumber::fromString(a) > QVersionNumber::fromString(b);
}

QString Updater::stateDir()
{
    return QStandardPaths::writableLocation(QStandardPaths::GenericStateLocation) + u"/powerdock"_s;
}

void Updater::setState(State state, const QString &message)
{
    m_state = state;
    m_message = message;
    if (state == Installing) {
        m_watch.start();
    } else {
        m_watch.stop();
    }
    Q_EMIT changed();
}

void Updater::readRecord()
{
    QHash<QString, QString> record;
    m_record = readFile(stateDir() + u"/update"_s);
    const QStringList lines = m_record.split(u'\n', Qt::SkipEmptyParts);
    for (const QString &line : lines) {
        record.insert(line.section(u'=', 0, 0), line.section(u'=', 1));
    }
    const QString state = record.value(u"state"_s);
    if (state.isEmpty()) {
        return;
    }
    const QString version = versionFromTag(record.value(u"version"_s));

    if (state == u"running"_s) {
        m_version = version;
        // Gone without saying how it ended: the computer was shut down, or it was killed.
        if (!QFile::exists(u"/proc/"_s + record.value(u"pid"_s))) {
            setState(Failed);
            return;
        }
        const QStringList log = readFile(stateDir() + u"/update.log"_s).split(u'\n', Qt::SkipEmptyParts);
        setState(Installing, log.isEmpty() ? QString() : log.constLast().trimmed());
        return;
    }
    // An old outcome says nothing once another version runs.
    const bool current = version == QCoreApplication::applicationVersion();
    if ((state == u"done"_s || state == u"back"_s) && current) {
        m_version = version;
        setState(state == u"done"_s ? Updated : WentBack);
    } else if ((state == u"failed"_s || state == u"rolledback"_s) && !current) {
        m_version = version;
        setState(state == u"failed"_s ? Failed : RolledBack);
    }
}

void Updater::refresh()
{
    // Only news: an outcome read before must not undo what a check has found since.
    if (m_state != Checking && readFile(stateDir() + u"/update"_s) != m_record) {
        readRecord();
    }
}

void Updater::check()
{
    if (m_state == Checking || m_state == Installing) {
        return;
    }
    setState(Checking);
    fetch(false);
}

// A process of its own for each look: what an HTTPS request loads (certificates and
// caches, some 6 MB) would otherwise stay in the dock.
int Updater::printLatestRelease(int argc, char **argv)
{
    QCoreApplication app(argc, argv);
    QString url = qEnvironmentVariable("POWERDOCK_UPDATE_API");
    if (url.isEmpty()) {
        url = u"https://api.github.com/repos/Haseeb3011/powerdock/releases/latest"_s;
    }
    QNetworkRequest request{QUrl(url)};
    request.setRawHeader("Accept", "application/vnd.github+json");
    request.setHeader(QNetworkRequest::UserAgentHeader, u"PowerDock"_s);
    request.setTransferTimeout(15000);
    QNetworkAccessManager manager;
    QNetworkReply *reply = manager.get(request);
    connect(reply, &QNetworkReply::finished, &app, &QCoreApplication::quit);
    app.exec();

    if (reply->error() != QNetworkReply::NoError) {
        fputs(qPrintable(reply->errorString()), stderr);
        return 1;
    }
    fputs(qPrintable(QJsonDocument::fromJson(reply->readAll()).object().value(u"tag_name"_s).toString()), stdout);
    return 0;
}

// The daily look says nothing unless it finds something newer.
void Updater::fetch(bool automatic)
{
    auto *helper = new QProcess(this);
    connect(helper, &QProcess::finished, this, [this, helper, automatic](int code, QProcess::ExitStatus status) {
        const bool failed = status != QProcess::NormalExit || code != 0;
        const QString answer = QString::fromUtf8(failed ? helper->readAllStandardError() : helper->readAllStandardOutput()).trimmed();
        helper->deleteLater();
        answered(automatic, failed, answer);
    });
    connect(helper, &QProcess::errorOccurred, this, [this, helper, automatic](QProcess::ProcessError error) {
        if (error == QProcess::FailedToStart) {
            helper->deleteLater();
            answered(automatic, true, helper->errorString());
        }
    });
    helper->start(QCoreApplication::applicationFilePath(), {u"--latest-release"_s});
}

// answer: the tag, or why there is none.
void Updater::answered(bool automatic, bool failed, const QString &answer)
{
    if (failed) {
        if (!automatic) {
            setState(CheckFailed, i18n("Could not reach GitHub: %1", answer.section(u'\n', -1)));
        }
        return;
    }
    const QString version = versionFromTag(answer);
    if (version.isEmpty()) {
        if (!automatic) {
            setState(CheckFailed, i18n("GitHub's answer was not understood."));
        }
        return;
    }
    QDir().mkpath(stateDir());
    QSettings found(checkFile(), QSettings::IniFormat);
    found.setValue(u"checked"_s, QDateTime::currentSecsSinceEpoch());
    found.setValue(u"latest"_s, version);

    const bool newer = isNewer(version, QCoreApplication::applicationVersion());
    // Not over a check or an update that was asked for meanwhile.
    if (automatic && (!newer || m_state == Checking || m_state == Installing)) {
        return;
    }
    m_version = version;
    setState(newer ? Available : UpToDate);
    if (automatic) {
        notify(version);
    }
}

// Once for each version.
void Updater::notify(const QString &version)
{
    if (QSettings(checkFile(), QSettings::IniFormat).value(u"notified"_s).toString() == version) {
        return;
    }
    const QString service = u"org.freedesktop.Notifications"_s;
    const QString path = u"/org/freedesktop/Notifications"_s;
    QDBusConnection bus = QDBusConnection::sessionBus();
    bus.connect(service, path, service, u"ActionInvoked"_s, this, SLOT(notificationClicked(uint, QString)));

    QDBusMessage call = QDBusMessage::createMethodCall(service, path, service, u"Notify"_s);
    call << u"PowerDock"_s << 0u << u"io.github.haseeb3011.powerdock"_s << i18n("PowerDock %1 is available", version)
         << i18n("You can update it in Dock Settings.")
         << QStringList{u"default"_s, QString(), u"show"_s, i18nc("@action:button", "Show")}
         << QVariantMap{{u"desktop-entry"_s, u"io.github.haseeb3011.powerdock"_s}} << -1;
    auto *watcher = new QDBusPendingCallWatcher(bus.asyncCall(call), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher, version] {
        const QDBusPendingReply<uint> reply = *watcher;
        watcher->deleteLater();
        // Nothing there to show it: tried again after the next look.
        if (!reply.isError()) {
            m_notification = reply.value();
            QSettings(checkFile(), QSettings::IniFormat).setValue(u"notified"_s, version);
        }
    });
}

void Updater::notificationClicked(uint id, const QString &action)
{
    Q_UNUSED(action)
    if (id != 0 && id == m_notification) {
        Q_EMIT showRequested();
    }
}

void Updater::install()
{
    if (m_state != Available) {
        return;
    }
    if (canInstall() && !m_version.isEmpty()) {
        run(u"v"_s + m_version);
    }
}

void Updater::goBack()
{
    if (m_state != Installing && !previousVersion().isEmpty()) {
        m_version = previousVersion();
        run(u"--back"_s);
    }
}

void Updater::run(const QString &argument)
{
    // The record of an earlier update must not be taken for this one's.
    QFile::remove(stateDir() + u"/update"_s);
    setState(Installing);
    m_watch.stop(); // until there is something to read

    // In a unit of its own. Started as a child it would be part of the dock's service,
    // and ended with it the moment it stops the dock (BUG-112).
    QStringList arguments{u"--user"_s, u"--collect"_s, u"--quiet"_s, u"--unit=powerdock-update"_s,
                          // What it starts, the new dock say, is not ended with it.
                          u"--property=KillMode=process"_s};
    for (const char *name : {"HOME", "PATH", "LANG", "WAYLAND_DISPLAY", "DBUS_SESSION_BUS_ADDRESS", "XDG_RUNTIME_DIR",
                             "XDG_SESSION_TYPE", "XDG_CONFIG_HOME", "XDG_CACHE_HOME", "XDG_STATE_HOME", "XDG_DATA_DIRS",
                             "XDG_CURRENT_DESKTOP", "POWERDOCK_REPO"}) {
        if (qEnvironmentVariableIsSet(name)) {
            arguments << u"--setenv="_s + QLatin1String(name) + u'=' + qEnvironmentVariable(name);
        }
    }
    arguments << u"bash"_s << script() << argument;

    auto *unit = new QProcess(this);
    auto started = [this, unit, argument](bool inUnit) {
        unit->deleteLater();
        // Without systemd there are no services to be ended with; a session of its own will do.
        if (!inUnit && !QProcess::startDetached(u"bash"_s, {script(), argument})) {
            setState(Failed);
            return;
        }
        // It needs a moment to write its record.
        QTimer::singleShot(1500, this, [this] {
            m_watch.start();
        });
    };
    connect(unit, &QProcess::finished, this, [started](int code, QProcess::ExitStatus status) {
        started(status == QProcess::NormalExit && code == 0);
    });
    connect(unit, &QProcess::errorOccurred, this, [started](QProcess::ProcessError error) {
        if (error == QProcess::FailedToStart) {
            started(false);
        }
    });
    unit->start(u"systemd-run"_s, arguments);
}

void Updater::installInTerminal()
{
    if (canInstall() && !m_version.isEmpty()) {
        // Through bash, and nothing in it needs quoting beyond the path.
        auto *job = new KTerminalLauncherJob(u"bash -c 'bash \""_s + script() + u"\" v"_s + m_version + u"; read -rp \"Press Enter to close\"'"_s, this);
        job->start();
    }
}

void Updater::openReleasePage()
{
    if (!m_version.isEmpty()) {
        QDesktopServices::openUrl(QUrl(u"https://github.com/Haseeb3011/powerdock/releases/tag/v"_s + m_version));
    }
}

void Updater::openLog()
{
    QDesktopServices::openUrl(QUrl::fromLocalFile(stateDir() + u"/update.log"_s));
}
