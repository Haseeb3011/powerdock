// SPDX-License-Identifier: GPL-2.0-or-later

#include "trash.h"

#include <QStandardPaths>

#include <KConfig>
#include <KConfigGroup>
#include <KDirWatch>
#include <KIO/DeleteOrTrashJob>
#include <KIO/JobUiDelegateFactory>
#include <KIO/OpenUrlJob>

using namespace Qt::StringLiterals;

static QString trashrcPath()
{
    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + "/trashrc"_L1;
}

Trash::Trash(QObject *parent)
    : QObject(parent)
    , m_watch(new KDirWatch(this))
{
    // KIO's trash worker keeps "Empty" in trashrc up to date.
    m_watch->addFile(trashrcPath());
    connect(m_watch, &KDirWatch::dirty, this, &Trash::refresh);
    connect(m_watch, &KDirWatch::created, this, &Trash::refresh);
    connect(m_watch, &KDirWatch::deleted, this, &Trash::refresh);
    refresh();
}

bool Trash::isEmpty() const
{
    return m_empty;
}

void Trash::refresh()
{
    const KConfig trashrc(u"trashrc"_s, KConfig::SimpleConfig);
    const bool empty = trashrc.group(u"Status"_s).readEntry("Empty", true);
    if (empty != m_empty) {
        m_empty = empty;
        Q_EMIT emptyChanged();
    }
}

void Trash::open()
{
    auto *job = new KIO::OpenUrlJob(QUrl(u"trash:/"_s));
    job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
    job->start();
}

void Trash::emptyTrash()
{
    // Asks for confirmation, exactly like Dolphin's "Empty Trash".
    auto *job = new KIO::DeleteOrTrashJob({}, KIO::AskUserActionInterface::EmptyTrash, KIO::AskUserActionInterface::DefaultConfirmation, nullptr);
    job->start();
}

void Trash::moveToTrash(const QList<QUrl> &urls)
{
    if (urls.isEmpty()) {
        return;
    }
    // Honours the user's "confirm move to trash" setting.
    auto *job = new KIO::DeleteOrTrashJob(urls, KIO::AskUserActionInterface::Trash, KIO::AskUserActionInterface::DefaultConfirmation, nullptr);
    job->start();
}
