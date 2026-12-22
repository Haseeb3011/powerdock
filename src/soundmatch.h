// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QObject>
#include <QString>
#include <QtQml/qqmlregistration.h>

#include <functional>

/// Decides which app in the dock a sound stream belongs to.
class SoundMatch : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

public:
    struct Process {
        int parent = 0;
        QString name;
    };

    explicit SoundMatch(QObject *parent = nullptr);

    /// Whether the stream is this app's. `appPid` is 0 for an app with no window.
    Q_INVOKABLE bool belongs(const QString &appId, int appPid, int streamPid, const QString &binary, const QString &appName, const QString &portalId) const;

    /// The same with the process table given, for the tests.
    static bool matches(const QString &appId,
                        int appPid,
                        int streamPid,
                        const QString &binary,
                        const QString &appName,
                        const QString &portalId,
                        const std::function<Process(int)> &process);
};
