// SPDX-License-Identifier: GPL-2.0-or-later

#include "applauncher.h"

#include <QAction>
#include <QCollator>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QSet>

#include <KApplicationTrader>
#include <KConfigGroup>
#include <KGlobalAccel>
#include <KGlobalShortcutInfo>
#include <KIO/ApplicationLauncherJob>
#include <KIO/JobUiDelegateFactory>
#include <KLocalizedString>
#include <KService>
#include <KSharedConfig>
#include <KSycoca>

using namespace Qt::StringLiterals;

AppLauncher::AppLauncher(QObject *parent)
    : QObject(parent)
    , m_toggle(new QAction(this))
{
    m_toggle->setObjectName(u"toggle-launcher"_s);
    m_toggle->setText(i18nc("@action global shortcut", "Toggle App Launcher"));
    connect(m_toggle, &QAction::triggered, this, &AppLauncher::toggleRequested);

    connect(KSycoca::self(), &KSycoca::databaseChanged, this, &AppLauncher::reload);
    reload();
}

QVariantList AppLauncher::apps() const
{
    return m_apps;
}

void AppLauncher::reload()
{
    KService::List services = KApplicationTrader::query([](const KService::Ptr &service) {
        return !service->noDisplay() && service->showInCurrentDesktop() && service->showOnCurrentPlatform();
    });

    QCollator collator;
    collator.setCaseSensitivity(Qt::CaseInsensitive);
    std::sort(services.begin(), services.end(), [&collator](const KService::Ptr &a, const KService::Ptr &b) {
        return collator.compare(a->name(), b->name()) < 0;
    });

    QVariantList apps;
    QSet<QString> seen;
    for (const KService::Ptr &service : std::as_const(services)) {
        const QString id = service->storageId();
        if (seen.contains(id)) {
            continue;
        }
        seen.insert(id);
        apps.append(QVariantMap{
            {u"id"_s, id},
            {u"name"_s, service->name()},
            {u"genericName"_s, service->genericName()},
            {u"keywords"_s, service->keywords().join(u' ')},
            {u"icon"_s, service->icon()},
        });
    }

    m_apps = apps;
    Q_EMIT appsChanged();
}

void AppLauncher::launch(const QString &storageId)
{
    const KService::Ptr service = KService::serviceByStorageId(storageId);
    if (!service) {
        return;
    }
    auto *job = new KIO::ApplicationLauncherJob(service);
    job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
    job->start();
}

static void callSessionBus(const QString &service, const QString &path, const QString &interface, const QString &method)
{
    QDBusConnection::sessionBus().asyncCall(QDBusMessage::createMethodCall(service, path, interface, method));
}

void AppLauncher::lockScreen()
{
    callSessionBus(u"org.freedesktop.ScreenSaver"_s, u"/ScreenSaver"_s, u"org.freedesktop.ScreenSaver"_s, u"Lock"_s);
}

static void promptLogout(const QString &method)
{
    callSessionBus(u"org.kde.LogoutPrompt"_s, u"/LogoutPrompt"_s, u"org.kde.LogoutPrompt"_s, method);
}

void AppLauncher::logOut()
{
    promptLogout(u"promptLogout"_s);
}

void AppLauncher::restart()
{
    promptLogout(u"promptReboot"_s);
}

void AppLauncher::shutDown()
{
    promptLogout(u"promptShutDown"_s);
}

void AppLauncher::setSuperKeyEnabled(bool enabled)
{
    const QKeySequence meta(Qt::Key_Meta);
    KGlobalAccel *accel = KGlobalAccel::self();
    KConfigGroup state = KSharedConfig::openConfig(u"powerdockrc"_s)->group(u"SuperKey"_s);

    if (enabled) {
        if (accel->setShortcut(m_toggle, {}, KGlobalAccel::Autoloading) && accel->shortcut(m_toggle).contains(meta)) {
            return; // already ours
        }
        // Remember who has the key, so turning the option off can give it back.
        const auto owners = KGlobalAccel::globalShortcutsByKey(meta);
        for (const KGlobalShortcutInfo &owner : owners) {
            if (owner.componentUniqueName() == u"powerdock"_s) {
                continue;
            }
            QStringList keys;
            const auto ownerKeys = owner.keys();
            for (const QKeySequence &key : ownerKeys) {
                keys << key.toString(QKeySequence::PortableText);
            }
            state.writeEntry("PreviousAction",
                             QStringList{owner.componentUniqueName(), owner.uniqueName(), owner.componentFriendlyName(), owner.friendlyName()});
            state.writeEntry("PreviousKeys", keys);
            state.config()->syncNow();
        }
        KGlobalAccel::stealShortcutSystemwide(meta);
        accel->setShortcut(m_toggle, {meta}, KGlobalAccel::NoAutoloading);
        return;
    }

    if (!accel->shortcut(m_toggle).contains(meta) && !state.hasKey("PreviousAction")) {
        return;
    }
    accel->setShortcut(m_toggle, {}, KGlobalAccel::NoAutoloading);

    const QStringList previous = state.readEntry("PreviousAction", QStringList());
    if (previous.size() == 4) {
        QList<QKeySequence> keys;
        const QStringList stored = state.readEntry("PreviousKeys", QStringList());
        for (const QString &key : stored) {
            keys << QKeySequence(key, QKeySequence::PortableText);
        }
        QDBusMessage restore = QDBusMessage::createMethodCall(u"org.kde.kglobalaccel"_s,
                                                              u"/kglobalaccel"_s,
                                                              u"org.kde.KGlobalAccel"_s,
                                                              u"setForeignShortcutKeys"_s);
        restore << previous << QVariant::fromValue(keys);
        QDBusConnection::sessionBus().asyncCall(restore);
        state.deleteGroup();
        state.config()->syncNow();
    }
}
