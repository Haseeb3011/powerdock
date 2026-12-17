// SPDX-License-Identifier: GPL-2.0-or-later

#include "trash.h"

#include <QDirIterator>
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

// The home folder's trash, one .trashinfo file per thing in it.
static QString homeTrashPath()
{
    return QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation) + "/Trash/info"_L1;
}

static bool homeTrashHasItems()
{
    return QDirIterator(homeTrashPath(), {u"*.trashinfo"_s}, QDir::Files | QDir::Hidden).hasNext();
}

static bool trashrcSaysEmpty()
{
    const KConfig trashrc(u"trashrc"_s, KConfig::SimpleConfig);
    return trashrc.group(u"Status"_s).readEntry("Empty", true);
}

Trash::Trash(QObject *parent)
    : QObject(parent)
    , m_watch(new KDirWatch(this))
{
    // KIO's trash worker keeps "Empty" in trashrc up to date, for every disk.
    // Other programs (GTK and Electron apps, gio) only move files, so the home
    // folder's trash is watched as well.
    m_watch->addFile(trashrcPath());
    m_watch->addDir(homeTrashPath());
    connect(m_watch, &KDirWatch::dirty, this, &Trash::changed);
    connect(m_watch, &KDirWatch::created, this, &Trash::changed);
    connect(m_watch, &KDirWatch::deleted, this, &Trash::changed);
    refresh();
}

bool Trash::isEmpty() const
{
    return m_empty;
}

void Trash::changed(const QString &path)
{
    if (path == trashrcPath()) {
        refresh();
        return;
    }
    // The home trash changed, perhaps behind KIO's back: it has the last word.
    const bool empty = !homeTrashHasItems();
    if (empty != m_empty) {
        m_empty = empty;
        Q_EMIT emptyChanged();
    }
}

void Trash::refresh()
{
    const bool empty = trashrcSaysEmpty() && !homeTrashHasItems();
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
