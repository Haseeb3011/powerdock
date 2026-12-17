// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QObject>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

/*
 * The files used last, from Plasma's own history. With history turned off in
 * System Settings there is nothing to show.
 */
class RecentFiles : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    /// Newest first: { url, name, icon, when }.
    Q_PROPERTY(QVariantList items READ items NOTIFY itemsChanged)

public:
    explicit RecentFiles(QObject *parent = nullptr);

    QVariantList items() const;

    Q_INVOKABLE void refresh();
    Q_INVOKABLE void open(const QUrl &url);

Q_SIGNALS:
    void itemsChanged();

private:
    QVariantList m_items;
};
