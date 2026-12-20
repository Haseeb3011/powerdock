// SPDX-License-Identifier: GPL-2.0-or-later

#include "appkeys.h"
#include "savenow.h"

#include <QAction>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDebug>
#include <QKeySequence>

#include <KConfigGroup>
#include <KGlobalAccel>
#include <KGlobalShortcutInfo>
#include <KLocalizedString>
#include <KSharedConfig>

using namespace Qt::StringLiterals;

namespace
{
QKeySequence keyFor(int number)
{
    return QKeySequence(Qt::META | (Qt::Key_0 + number));
}

QString actionName(int number)
{
    return u"activate-app-%1"_s.arg(number);
}

KConfigGroup state()
{
    return KSharedConfig::openConfig(u"powerdockrc"_s)->group(u"AppKeys"_s);
}

// Gives key N back to whoever had it before PowerDock took it, if that was recorded.
void restoreOwner(int number)
{
    KConfigGroup group = state();
    const QString actionKey = u"PreviousAction%1"_s.arg(number);
    const QStringList previous = group.readEntry(actionKey, QStringList());
    if (previous.size() != 4) {
        return;
    }
    QList<QKeySequence> keys;
    const QStringList stored = group.readEntry(u"PreviousKeys%1"_s.arg(number), QStringList());
    for (const QString &key : stored) {
        keys << QKeySequence(key, QKeySequence::PortableText);
    }
    KGlobalAccel::self(); // registers the D-Bus types for key lists
    QDBusMessage restore = QDBusMessage::createMethodCall(u"org.kde.kglobalaccel"_s, u"/kglobalaccel"_s, u"org.kde.KGlobalAccel"_s,
                                                          u"setForeignShortcutKeys"_s);
    restore << previous << QVariant::fromValue(keys);
    // Blocking: `--cleanup` exits straight afterwards.
    const QDBusMessage reply = QDBusConnection::sessionBus().call(restore);
    if (reply.type() == QDBusMessage::ErrorMessage) {
        qWarning() << "Could not give Super+" << number << "back:" << reply.errorMessage();
        return;
    }
    group.deleteEntry(actionKey);
    group.deleteEntry(u"PreviousKeys%1"_s.arg(number));
    saveNow(*group.config());
}
}

AppKeys::AppKeys(QObject *parent)
    : QObject(parent)
{
    for (int number = 1; number <= 9; ++number) {
        auto *action = new QAction(this);
        action->setObjectName(actionName(number));
        action->setText(i18nc("@action global shortcut, %1 is a number from 1 to 9", "Open App %1 in the Dock", number));
        connect(action, &QAction::triggered, this, [this, number] {
            Q_EMIT pressed(number);
        });
        m_actions << action;
    }
}

void AppKeys::setEnabled(bool enabled)
{
    KGlobalAccel *accel = KGlobalAccel::self();
    for (int number = 1; number <= 9; ++number) {
        QAction *action = m_actions.at(number - 1);
        const QKeySequence key = keyFor(number);
        KConfigGroup group = state();

        if (enabled) {
            if (accel->setShortcut(action, {}, KGlobalAccel::Autoloading) && accel->shortcut(action).contains(key)) {
                continue; // already ours
            }
            // Remember who has the key, so that turning the option off can give it back.
            const auto owners = KGlobalAccel::globalShortcutsByKey(key);
            for (const KGlobalShortcutInfo &owner : owners) {
                if (owner.componentUniqueName() == u"powerdock"_s) {
                    continue;
                }
                QStringList keys;
                const auto ownerKeys = owner.keys();
                for (const QKeySequence &ownerKey : ownerKeys) {
                    keys << ownerKey.toString(QKeySequence::PortableText);
                }
                group.writeEntry(u"PreviousAction%1"_s.arg(number),
                                 QStringList{owner.componentUniqueName(), owner.uniqueName(), owner.componentFriendlyName(), owner.friendlyName()});
                group.writeEntry(u"PreviousKeys%1"_s.arg(number), keys);
                saveNow(*group.config());
            }
            KGlobalAccel::stealShortcutSystemwide(key);
            accel->setShortcut(action, {key}, KGlobalAccel::NoAutoloading);
        } else {
            if (!accel->shortcut(action).contains(key) && !group.hasKey(u"PreviousAction%1"_s.arg(number))) {
                continue;
            }
            accel->setShortcut(action, {}, KGlobalAccel::NoAutoloading);
            restoreOwner(number);
        }
    }
}

void AppKeys::releaseKeys()
{
    for (int number = 1; number <= 9; ++number) {
        // Forget our shortcut first, so that the key is free for its previous owner.
        QDBusMessage forget = QDBusMessage::createMethodCall(u"org.kde.kglobalaccel"_s, u"/kglobalaccel"_s, u"org.kde.KGlobalAccel"_s, u"unregister"_s);
        forget << u"powerdock"_s << actionName(number);
        QDBusConnection::sessionBus().call(forget);
        restoreOwner(number);
    }
}
