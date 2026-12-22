// SPDX-License-Identifier: GPL-2.0-or-later

#include "soundmatch.h"

#include <QFile>
#include <QStringList>

using namespace Qt::StringLiterals;

namespace
{
QString normalised(const QString &name)
{
    QString out = name.toLower();
    if (out.endsWith(".desktop"_L1)) {
        out.chop(8);
    }
    return out;
}

// From /proc/<pid>/stat: "pid (name) state parent …". The name may hold spaces and brackets.
SoundMatch::Process readProcess(int pid)
{
    QFile file(u"/proc/%1/stat"_s.arg(pid));
    if (!file.open(QIODevice::ReadOnly)) {
        return {};
    }
    const QByteArray stat = file.readAll();
    const int open = stat.indexOf('(');
    const int close = stat.lastIndexOf(')');
    if (open < 0 || close < open) {
        return {};
    }
    const QList<QByteArray> rest = stat.mid(close + 2).split(' ');
    return {rest.size() > 1 ? rest.at(1).toInt() : 0, QString::fromLocal8Bit(stat.mid(open + 1, close - open - 1))};
}

// Whether the app's process is the stream's, or started it as a helper of the same
// program (a browser plays sound from a child process). The walk stops at a parent
// of another name, so a player started from a terminal is not the terminal's.
bool sameProgram(int appPid, int streamPid, const std::function<SoundMatch::Process(int)> &process)
{
    if (appPid <= 0 || streamPid <= 0) {
        return false;
    }
    if (appPid == streamPid) {
        return true;
    }
    const SoundMatch::Process stream = process(streamPid);
    int parent = stream.parent;
    for (int depth = 0; depth < 6 && parent > 1; ++depth) {
        const SoundMatch::Process above = process(parent);
        if (stream.name.isEmpty() || above.name != stream.name) {
            return false;
        }
        if (parent == appPid) {
            return true;
        }
        parent = above.parent;
    }
    return false;
}

// Many programs run under these, so the name says nothing about which app it is.
bool saysNothing(const QString &name)
{
    static const QStringList generic{u"electron"_s, u"python"_s, u"python3"_s, u"java"_s, u"wine"_s, u"wine64-preloader"_s};
    return name.isEmpty() || generic.contains(name);
}

bool nameFits(const QString &app, const QString &name)
{
    if (saysNothing(name)) {
        return false;
    }
    // "org.mozilla.firefox" plays as "firefox"; "spotify-launcher" and "brave-browser"
    // play as "spotify" and "brave".
    return name == app || name == app.section(u'.', -1) || app.startsWith(name + u'-');
}
}

SoundMatch::SoundMatch(QObject *parent)
    : QObject(parent)
{
}

bool SoundMatch::belongs(const QString &appId, int appPid, int streamPid, const QString &binary, const QString &appName, const QString &portalId) const
{
    return matches(appId, appPid, streamPid, binary, appName, portalId, readProcess);
}

bool SoundMatch::matches(const QString &appId,
                         int appPid,
                         int streamPid,
                         const QString &binary,
                         const QString &appName,
                         const QString &portalId,
                         const std::function<Process(int)> &process)
{
    const QString app = normalised(appId);
    if (app.isEmpty()) {
        return false;
    }
    // A sandboxed app says who it is.
    if (!portalId.isEmpty()) {
        return normalised(portalId) == app;
    }
    if (sameProgram(appPid, streamPid, process)) {
        return true;
    }
    const QString program = normalised(binary);
    if (nameFits(app, program)) {
        return true;
    }
    // Apps built on Chromium call their sound "Chromium", whatever they are.
    const QString name = normalised(appName);
    return !(name == u"chromium"_s && program != u"chromium"_s) && nameFits(app, name);
}
