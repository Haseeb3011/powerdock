// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QDBusMessage>
#include <QHash>
#include <QObject>
#include <QTimer>
#include <QUrl>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

class QDBusServiceWatcher;

/*
 * Badge counts, progress and urgency that apps publish through the Unity
 * LauncherEntry D-Bus API (com.canonical.Unity.LauncherEntry), as used by
 * Thunderbird, Telegram, Discord, Firefox downloads and many others.
 */
class LauncherBadges : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    /// Changes whenever any entry changes; read it in bindings that call entry().
    Q_PROPERTY(int revision READ revision NOTIFY changed)

public:
    explicit LauncherBadges(QObject *parent = nullptr);

    int revision() const;

    /// { count, countVisible, progress, progressVisible, urgent } for an app,
    /// looked up by launcher URL or app id; empty if the app published nothing.
    Q_INVOKABLE QVariantMap entry(const QUrl &launcherUrl, const QString &appId) const;

Q_SIGNALS:
    void changed();

private Q_SLOTS:
    void onUpdate(const QString &appUri, const QVariantMap &properties, const QDBusMessage &message);
    void onServiceUnregistered(const QString &service);

private:
    struct Entry {
        qint64 count = 0;
        bool countVisible = false;
        double progress = 0.0;
        bool progressVisible = false;
        bool urgent = false;
        QString sender;

        bool sameAs(const Entry &o) const
        {
            return count == o.count && countVisible == o.countVisible && progress == o.progress && progressVisible == o.progressVisible
                && urgent == o.urgent;
        }
    };

    void changedSoon();

    static QString normalize(const QString &id);

    QHash<QString, Entry> m_entries;
    QDBusServiceWatcher *m_watcher = nullptr;
    QTimer *m_notify = nullptr;
    int m_revision = 0;
};
