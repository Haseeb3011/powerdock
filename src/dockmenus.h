// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QObject>
#include <QPointer>
#include <QtQml/qqmlregistration.h>

class QMenu;
#include <QQuickItem>
#include <QWindow>

/*
 * Native (Breeze/QStyle) context menus for dock items. They follow the user's
 * widget style and colour scheme, like Plasma's own task manager menus.
 */
class DockMenus : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    /// True while a menu is showing; the dock stays visible meanwhile.
    Q_PROPERTY(bool open READ isOpen NOTIFY openChanged)

    /// The dock the last menu was opened from.
    Q_PROPERTY(QWindow *window READ window NOTIFY openChanged)

public:
    explicit DockMenus(QObject *parent = nullptr);
    ~DockMenus() override;

    bool isOpen() const;
    QWindow *window() const;

    /// Menu for the app at `row` of `tasksModel` (a TaskManager::TasksModel),
    /// shown above `anchor`.
    Q_INVOKABLE void showTaskMenu(QObject *tasksModel, int row, QQuickItem *anchor);

    /// Menu for the Trash item.
    Q_INVOKABLE void showTrashMenu(QQuickItem *anchor);

    /// Menu for the empty part of the dock.
    Q_INVOKABLE void showDockMenu(QQuickItem *anchor);

Q_SIGNALS:
    void openChanged();
    void settingsRequested();

private:
    void addSettingsAction(QMenu *menu);
    void popup(QMenu *menu, QQuickItem *anchor);

    QPointer<QMenu> m_menu;
    QPointer<QWindow> m_window;
};
