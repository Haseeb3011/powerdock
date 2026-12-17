// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QHash>
#include <QObject>
#include <QStringList>
#include <QTimer>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

#include <memory>

namespace KActivities
{
class Consumer;
namespace Stats
{
class ResultWatcher;
}
}

/*
 * KDE's own favorites, the ones Plasma's application launchers show. They are
 * kept by the activity manager, so adding or removing one here changes it there
 * too, and the other way round.
 */
class Favorites : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    /// In order: { key, appId, name, icon }. `appId` is empty for files.
    Q_PROPERTY(QVariantList items READ items NOTIFY itemsChanged)

public:
    explicit Favorites(QObject *parent = nullptr);
    ~Favorites() override;

    QVariantList items() const;

    Q_INVOKABLE void add(const QString &appId);
    Q_INVOKABLE void remove(const QString &key);
    /// Start the app, or open the file.
    Q_INVOKABLE void open(const QString &key);

Q_SIGNALS:
    void itemsChanged();

private:
    void reload();

    std::unique_ptr<KActivities::Consumer> m_activities;
    std::unique_ptr<KActivities::Stats::ResultWatcher> m_watcher;
    QTimer m_reloadSoon;
    QVariantList m_items;
    /// The names a favorite is stored under, needed to remove it.
    QHash<QString, QStringList> m_resources;
};
