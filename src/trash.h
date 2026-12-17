// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QList>
#include <QObject>
#include <QUrl>
#include <QtQml/qqmlregistration.h>

class KDirWatch;

/// The Trash item at the end of the dock: state and actions.
class Trash : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(bool empty READ isEmpty NOTIFY emptyChanged)

public:
    explicit Trash(QObject *parent = nullptr);

    bool isEmpty() const;

    Q_INVOKABLE void open();
    Q_INVOKABLE void emptyTrash();
    Q_INVOKABLE void moveToTrash(const QList<QUrl> &urls);

Q_SIGNALS:
    void emptyChanged();

private:
    void refresh();
    void changed(const QString &path);

    KDirWatch *m_watch = nullptr;
    bool m_empty = true;
};
