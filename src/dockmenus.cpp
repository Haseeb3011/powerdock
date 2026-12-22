// SPDX-License-Identifier: GPL-2.0-or-later

#include "dockmenus.h"
#include "dockwindow.h"

#include "powerdocksettings.h"
#include "trash.h"

#include <QActionGroup>
#include <QCursor>
#include <QDir>
#include <QFileInfo>
#include <QFontMetrics>
#include <QMimeDatabase>
#include <QIcon>
#include <QMenu>
#include <QQuickItem>
#include <QQuickWindow>
#include <QUrl>

#include <KApplicationTrader>
#include <KIO/ApplicationLauncherJob>
#include <KIO/JobUiDelegateFactory>
#include <KLocalizedString>
#include <KService>

#include <PlasmaActivities/Stats/Query>
#include <PlasmaActivities/Stats/ResultSet>
#include <PlasmaActivities/Stats/Terms>

#include <taskmanager/abstracttasksmodel.h>
#include <taskmanager/tasksmodel.h>

using namespace Qt::StringLiterals;
using TaskManager::AbstractTasksModel;

namespace
{

// The .desktop service behind a launcher URL (or, failing that, an app id).
KService::Ptr serviceFor(const QUrl &launcherUrl, const QString &appId)
{
    if (launcherUrl.scheme() == "applications"_L1) {
        if (auto service = KService::serviceByStorageId(launcherUrl.path())) {
            return service;
        }
    } else if (launcherUrl.scheme() == "preferred"_L1) {
        const QString what = launcherUrl.host();
        if (what == "filemanager"_L1) {
            return KApplicationTrader::preferredService(u"inode/directory"_s);
        }
        if (what == "browser"_L1) {
            return KApplicationTrader::preferredService(u"x-scheme-handler/https"_s);
        }
        if (what == "mailer"_L1) {
            return KApplicationTrader::preferredService(u"x-scheme-handler/mailto"_s);
        }
    } else if (launcherUrl.isLocalFile() && launcherUrl.path().endsWith(".desktop"_L1)) {
        KService::Ptr service(new KService(launcherUrl.toLocalFile()));
        if (service->isValid()) {
            return service;
        }
    }
    if (!appId.isEmpty()) {
        if (auto service = KService::serviceByDesktopName(appId)) {
            return service;
        }
        return KService::serviceByStorageId(appId);
    }
    return {};
}

// What the history may call the app: its desktop file's name, and the last part of that
// ("org.kde.gwenview" also records as "gwenview").
QStringList historyNames(const KService::Ptr &service)
{
    QString id = service->storageId();
    if (id.endsWith(".desktop"_L1)) {
        id.chop(8);
    }
    QStringList names{id};
    const QString last = id.section(u'.', -1);
    if (last != id && !last.isEmpty()) {
        names << last;
    }
    return names;
}

// Whether the app says it takes files: without a field for them in Exec there is nothing to hand over.
bool takesFiles(const KService::Ptr &service)
{
    const QString exec = service->exec();
    return exec.contains("%f"_L1) || exec.contains("%F"_L1) || exec.contains("%u"_L1) || exec.contains("%U"_L1);
}

constexpr int kRecentShown = 5;

} // namespace

void DockMenus::addRecentFiles(QMenu *menu, const KService::Ptr &service, const std::function<void()> &opened)
{
    if (!service || !takesFiles(service)) {
        return;
    }
    using namespace KActivities::Stats;
    using namespace KActivities::Stats::Terms;
    // More than are shown: some have been moved or deleted since.
    const auto query = UsedResources | RecentlyUsedFirst | Agent(historyNames(service)) | Type::any() | Activity::any() | Url::file() | Limit(30);
    const bool takesFolders = service->mimeTypes().contains(u"inode/directory"_s);

    QList<QFileInfo> files;
    for (const auto &result : ResultSet(query)) {
        const QFileInfo file(result.resource());
        if (!file.isAbsolute() || result.resource().contains("/."_L1) || !(file.isFile() || (takesFolders && file.isDir()))) {
            continue;
        }
        files << file;
        if (files.size() == kRecentShown) {
            break;
        }
    }
    if (files.isEmpty()) {
        return;
    }

    QMenu *into = menu->addMenu(QIcon::fromTheme(u"document-open-recent"_s), i18nc("@title:menu", "Recent Files"));
    const QFontMetrics metrics(into->font());
    const int widest = metrics.averageCharWidth() * 40;
    for (const QFileInfo &file : std::as_const(files)) {
        // Two files of one name are told apart by their folder.
        const bool shared = std::count_if(files.cbegin(), files.cend(), [&file](const QFileInfo &other) {
                                return other.fileName() == file.fileName();
                            }) > 1;
        QString text = file.fileName();
        if (shared) {
            text += u" — "_s + file.dir().dirName();
        }
        text = metrics.elidedText(text, Qt::ElideMiddle, widest).replace(u'&', u"&&"_s);
        QAction *action = into->addAction(QIcon::fromTheme(QMimeDatabase().mimeTypeForFile(file).iconName()), text);
        const QUrl url = QUrl::fromLocalFile(file.absoluteFilePath());
        connect(action, &QAction::triggered, this, [service, url, opened] {
            auto *job = new KIO::ApplicationLauncherJob(service);
            job->setUrls({url});
            job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
            job->start();
            if (opened) {
                opened();
            }
        });
    }
    menu->addSeparator();
}

DockMenus::DockMenus(QObject *parent)
    : QObject(parent)
{
}

DockMenus::~DockMenus()
{
    delete m_menu;
}

bool DockMenus::isOpen() const
{
    return !m_menu.isNull();
}

QWindow *DockMenus::window() const
{
    return m_window;
}

void DockMenus::showTaskMenu(QObject *tasksModelObject, int row, QQuickItem *anchor)
{
    auto *model = qobject_cast<TaskManager::TasksModel *>(tasksModelObject);
    if (!model || row < 0 || row >= model->rowCount()) {
        return;
    }

    const QPersistentModelIndex index(model->index(row, 0));
    const QUrl launcherUrl = index.data(AbstractTasksModel::LauncherUrlWithoutIcon).toUrl();
    const QString appId = index.data(AbstractTasksModel::AppId).toString();
    const bool isLauncher = index.data(AbstractTasksModel::IsLauncher).toBool();
    const bool isPinned = isLauncher || index.data(AbstractTasksModel::HasLauncher).toBool();
    const bool isRunning = index.data(AbstractTasksModel::IsWindow).toBool();
    const bool isGroup = index.data(AbstractTasksModel::IsGroupParent).toBool();
    const KService::Ptr service = serviceFor(launcherUrl, appId);

    auto *menu = new QMenu;
    QPointer<TaskManager::TasksModel> safeModel(model);

    // The app's open windows, the active one checked.
    if (isRunning) {
        QList<QPersistentModelIndex> windows;
        if (isGroup) {
            for (int c = 0; c < model->rowCount(index); ++c) {
                windows.append(QPersistentModelIndex(model->index(c, 0, index)));
            }
        } else {
            windows.append(index);
        }

        auto *group = new QActionGroup(menu);
        for (const QPersistentModelIndex &window : std::as_const(windows)) {
            QString title = window.data(Qt::DisplayRole).toString();
            if (title.isEmpty()) {
                title = window.data(AbstractTasksModel::AppName).toString();
            }
            QAction *action = menu->addAction(window.data(Qt::DecorationRole).value<QIcon>(), title);
            action->setCheckable(true);
            action->setChecked(window.data(AbstractTasksModel::IsActive).toBool());
            action->setActionGroup(group);
            connect(action, &QAction::triggered, this, [safeModel, window] {
                if (safeModel && window.isValid()) {
                    safeModel->requestActivate(window);
                }
            });
        }
        menu->addSeparator();
    }

    if (DockSettings::self()->recentFilesInMenu()) {
        addRecentFiles(menu, service);
    }

    // The app's own actions ("New Private Window", "Compose Message", ...).
    if (service) {
        bool added = false;
        const auto actions = service->actions();
        for (const KServiceAction &serviceAction : actions) {
            if (serviceAction.noDisplay() || serviceAction.isSeparator()) {
                continue;
            }
            QAction *action = menu->addAction(QIcon::fromTheme(serviceAction.icon(), QIcon::fromTheme(service->icon())), serviceAction.text());
            connect(action, &QAction::triggered, this, [serviceAction] {
                auto *job = new KIO::ApplicationLauncherJob(serviceAction);
                job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
                job->start();
            });
            added = true;
        }
        if (added) {
            menu->addSeparator();
        }
    }

    if (isRunning && index.data(AbstractTasksModel::CanLaunchNewInstance).toBool()) {
        QAction *newWindow = menu->addAction(QIcon::fromTheme(u"window-new"_s), i18nc("@action:inmenu", "New Window"));
        connect(newWindow, &QAction::triggered, this, [safeModel, index] {
            if (safeModel && index.isValid()) {
                safeModel->requestNewInstance(index);
            }
        });
    } else if (!isRunning) {
        QAction *open = menu->addAction(QIcon::fromTheme(u"system-run"_s), i18nc("@action:inmenu", "Open"));
        connect(open, &QAction::triggered, this, [safeModel, index] {
            if (safeModel && index.isValid()) {
                safeModel->requestActivate(index);
            }
        });
    }

    if (!launcherUrl.isEmpty()) {
        QAction *keep = menu->addAction(QIcon::fromTheme(u"window-pin"_s), i18nc("@action:inmenu", "Keep in Dock"));
        keep->setCheckable(true);
        keep->setChecked(isPinned);
        connect(keep, &QAction::toggled, this, [safeModel, launcherUrl](bool checked) {
            if (!safeModel) {
                return;
            }
            if (checked) {
                safeModel->requestAddLauncher(launcherUrl);
            } else {
                safeModel->requestRemoveLauncher(launcherUrl);
            }
        });
    }

    if (isRunning) {
        menu->addSeparator();
        const int windowCount = isGroup ? model->rowCount(index) : 1;
        QAction *close = menu->addAction(QIcon::fromTheme(u"window-close"_s),
                                         i18ncp("@action:inmenu", "Close Window", "Close All %1 Windows", windowCount));
        connect(close, &QAction::triggered, this, [safeModel, index] {
            if (safeModel && index.isValid()) {
                // On a group this closes every window of the app.
                safeModel->requestClose(index);
            }
        });
    }

    addSettingsAction(menu);
    popup(menu, anchor);
}

void DockMenus::showRecentMenu(const QString &launcherUrl, const QString &storageId, QQuickItem *anchor)
{
    const KService::Ptr service = KService::serviceByStorageId(storageId);
    if (!service) {
        return;
    }
    auto *menu = new QMenu;

    if (DockSettings::self()->recentFilesInMenu()) {
        addRecentFiles(menu, service);
    }
    const auto actions = service->actions();
    for (const KServiceAction &serviceAction : actions) {
        if (serviceAction.noDisplay() || serviceAction.isSeparator()) {
            continue;
        }
        QAction *action = menu->addAction(QIcon::fromTheme(serviceAction.icon(), QIcon::fromTheme(service->icon())), serviceAction.text());
        connect(action, &QAction::triggered, this, [serviceAction] {
            auto *job = new KIO::ApplicationLauncherJob(serviceAction);
            job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
            job->start();
        });
    }
    if (!menu->isEmpty()) {
        menu->addSeparator();
    }

    QAction *open = menu->addAction(QIcon::fromTheme(u"system-run"_s), i18nc("@action:inmenu", "Open"));
    connect(open, &QAction::triggered, this, [service] {
        auto *job = new KIO::ApplicationLauncherJob(service);
        job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
        job->start();
    });
    QAction *keep = menu->addAction(QIcon::fromTheme(u"window-pin"_s), i18nc("@action:inmenu", "Keep in Dock"));
    connect(keep, &QAction::triggered, this, [this, launcherUrl] {
        Q_EMIT keepRecentRequested(launcherUrl);
    });
    QAction *forget = menu->addAction(QIcon::fromTheme(u"list-remove"_s), i18nc("@action:inmenu", "Remove from Recent Apps"));
    connect(forget, &QAction::triggered, this, [this, launcherUrl] {
        Q_EMIT forgetRecentRequested(launcherUrl);
    });

    addSettingsAction(menu);
    popup(menu, anchor);
}

void DockMenus::showTrashMenu(QQuickItem *anchor)
{
    auto *menu = new QMenu;
    auto *trash = new Trash(menu);

    QAction *open = menu->addAction(QIcon::fromTheme(u"document-open-folder"_s), i18nc("@action:inmenu", "Open Trash"));
    connect(open, &QAction::triggered, trash, &Trash::open);

    QAction *empty = menu->addAction(QIcon::fromTheme(u"trash-empty"_s), i18nc("@action:inmenu", "Empty Trash…"));
    empty->setEnabled(!trash->isEmpty());
    connect(empty, &QAction::triggered, this, [] {
        // Outlive the menu: the confirmation dialog appears after it closes.
        Trash().emptyTrash();
    });

    addSettingsAction(menu);
    popup(menu, anchor);
}

void DockMenus::showDockMenu(QQuickItem *anchor)
{
    auto *menu = new QMenu;
    addSettingsAction(menu);
    popup(menu, anchor);
}

void DockMenus::showLauncherMenu(const QString &appId, const QVariantList &actions, QQuickItem *item, const QPointF &position)
{
    auto *menu = new QMenu;

    const KService::Ptr service = appId.isEmpty() ? KService::Ptr() : KService::serviceByStorageId(appId);
    if (DockSettings::self()->recentFilesInMenu()) {
        // The launcher closes, as after one of the app's own actions.
        addRecentFiles(menu, service, [this] {
            Q_EMIT launcherActionTriggered(u"app-action"_s);
        });
    }
    if (service) {
        const auto serviceActions = service->actions();
        for (const KServiceAction &serviceAction : serviceActions) {
            if (serviceAction.noDisplay() || serviceAction.isSeparator()) {
                continue;
            }
            QAction *action = menu->addAction(QIcon::fromTheme(serviceAction.icon(), QIcon::fromTheme(service->icon())), serviceAction.text());
            connect(action, &QAction::triggered, this, [this, serviceAction] {
                auto *job = new KIO::ApplicationLauncherJob(serviceAction);
                job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
                job->start();
                Q_EMIT launcherActionTriggered(u"app-action"_s);
            });
        }
        if (!menu->isEmpty()) {
            menu->addSeparator();
        }
    }

    addActions(menu, actions);

    popup(menu, item, position);
}

void DockMenus::addActions(QMenu *menu, const QVariantList &actions)
{
    QActionGroup *choice = nullptr; // entries with "checked" are one choice among them
    for (const QVariant &entry : actions) {
        const QVariantMap map = entry.toMap();
        const QString id = map.value(u"id"_s).toString();
        if (id.isEmpty()) {
            menu->addSeparator();
            continue;
        }
        QAction *action = menu->addAction(QIcon::fromTheme(map.value(u"icon"_s).toString()), map.value(u"text"_s).toString());
        if (map.contains(u"checked"_s)) {
            if (!choice) {
                choice = new QActionGroup(menu);
            }
            choice->addAction(action);
            action->setCheckable(true);
            action->setChecked(map.value(u"checked"_s).toBool());
        }
        connect(action, &QAction::triggered, this, [this, id] {
            Q_EMIT launcherActionTriggered(id);
        });
    }
}

void DockMenus::showActionsMenu(const QVariantList &actions, QQuickItem *anchor, bool below)
{
    auto *menu = new QMenu;
    addActions(menu, actions);
    // The menu's size is known once it has been built; the popup is placed from its corner.
    const QSize size = menu->sizeHint();
    const QPointF position(anchor->width() - size.width(), below ? anchor->height() : -size.height());
    popup(menu, anchor, position);
}

void DockMenus::addSettingsAction(QMenu *menu)
{
    if (!menu->isEmpty()) {
        menu->addSeparator();
    }
    QAction *settings = menu->addAction(QIcon::fromTheme(u"configure"_s), i18nc("@action:inmenu", "Dock Settings…"));
    connect(settings, &QAction::triggered, this, &DockMenus::settingsRequested);
}

void DockMenus::popup(QMenu *menu, QQuickItem *anchor, const std::optional<QPointF> &position)
{
    delete m_menu;
    m_menu = menu;

    menu->setAttribute(Qt::WA_DeleteOnClose);
    // Fires for entries of submenus too.
    connect(menu, &QMenu::triggered, this, &DockMenus::actionTriggered);
    connect(menu, &QMenu::aboutToHide, this, [this, menu] {
        menu->deleteLater();
        // Let the click that closed the menu land before the dock may hide.
        QMetaObject::invokeMethod(this, &DockMenus::openChanged, Qt::QueuedConnection);
    });
    connect(menu, &QObject::destroyed, this, &DockMenus::openChanged);

    // On Wayland a menu must be a popup of the window that got the click.
    QWindow *parentWindow = anchor ? anchor->window() : nullptr;
    m_window = parentWindow;
    menu->winId();
    if (parentWindow && menu->windowHandle()) {
        menu->windowHandle()->setTransientParent(parentWindow);
    }

    // Centred above the anchor, like a macOS dock menu; beside it on a side dock.
    const int edge = parentWindow ? parentWindow->property("edge").toInt() : DockWindow::BottomEdge;
    QPoint pos;
    const QSize size = menu->sizeHint();
    if (anchor && position) {
        pos = anchor->mapToGlobal(*position).toPoint();
    } else if (anchor) {
        const QPointF topLeft = anchor->mapToGlobal(QPointF(0, 0));
        if (edge == DockWindow::BottomEdge) {
            pos = QPoint(qRound(topLeft.x() + anchor->width() / 2 - size.width() / 2.0), qRound(topLeft.y()) - size.height());
        } else {
            const qreal x = edge == DockWindow::LeftEdge ? topLeft.x() + anchor->width() : topLeft.x() - size.width();
            pos = QPoint(qRound(x), qRound(topLeft.y() + anchor->height() / 2 - size.height() / 2.0));
        }
    } else {
        pos = QCursor::pos();
    }
    menu->popup(pos);
    Q_EMIT openChanged();
}
