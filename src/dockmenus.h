// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QObject>
#include <QPointF>
#include <QPointer>
#include <QtQml/qqmlregistration.h>

#include <functional>
#include <optional>

class QMenu;
#include <QQuickItem>
#include <QWindow>

#include <KService>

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
    /// The menu of an app that was closed and is still in the dock.
    Q_INVOKABLE void showRecentMenu(const QString &launcherUrl, const QString &storageId, QQuickItem *anchor);

    /// Menu for the empty part of the dock.
    Q_INVOKABLE void showDockMenu(QQuickItem *anchor);

    /// Menu for an app or file in the launcher, at `position` within `item`:
    /// the app's own actions (none if `appId` is empty), then `actions`, a list
    /// of { id, text, icon }. An entry without an id is a separator.
    Q_INVOKABLE void showLauncherMenu(const QString &appId, const QVariantList &actions, QQuickItem *item, const QPointF &position);

    /// A menu of `actions` (as above) opened from a button: its right edge
    /// lines up with the anchor's, above it or, with `below`, under it.
    Q_INVOKABLE void showActionsMenu(const QVariantList &actions, QQuickItem *anchor, bool below);

Q_SIGNALS:
    void openChanged();
    void settingsRequested();
    /// An entry of the open menu was chosen; `window` still says whose menu.
    void actionTriggered();
    void keepRecentRequested(const QString &launcherUrl);
    void forgetRecentRequested(const QString &launcherUrl);
    /// One of `actions` was chosen; "app-action" for one of the app's own.
    void launcherActionTriggered(const QString &id);

private:
    /// The files the app used last, from Plasma's history; nothing if there are none.
    /// `opened` is called when one of them is chosen.
    void addRecentFiles(QMenu *menu, const KService::Ptr &service, const std::function<void()> &opened = {});
    void addSettingsAction(QMenu *menu);
    /// Centred above `anchor`, or at `position` within it.
    void popup(QMenu *menu, QQuickItem *anchor, const std::optional<QPointF> &position = {});
    void addActions(QMenu *menu, const QVariantList &actions);

    QPointer<QMenu> m_menu;
    QPointer<QWindow> m_window;
};
