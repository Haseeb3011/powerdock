// SPDX-License-Identifier: GPL-2.0-or-later

#include "dockapp.h"

#include <QPixmapCache>
#include <QQmlEngine>
#include <QTimer>
#ifdef __GLIBC__
#include <malloc.h>
#endif

#include "powerdocksettings.h"
#include "savenow.h"

#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QDir>
#include <QFile>
#include <QStandardPaths>

#include <KDesktopFile>
#include <KConfigGroup>

using namespace Qt::StringLiterals;

static QString autostartPath()
{
    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + "/autostart/io.github.haseeb3011.powerdock.desktop"_L1;
}

// Quote a program path for a desktop file's Exec= line, as the Desktop Entry
// Specification requires for paths containing spaces or other reserved characters.
static QString quoteExec(QString path)
{
    path.replace(u'\\', u"\\\\"_s);
    path.replace(u'"', u"\\\""_s);
    path.replace(u'`', u"\\`"_s);
    path.replace(u'$', u"\\$"_s);
    path.replace(u'%', u"%%"_s);
    return u'"' + path + u'"';
}

DockApp::DockApp(QObject *parent)
    : QObject(parent)
{
}

bool DockApp::startAtLogin() const
{
    if (!QFile::exists(autostartPath())) {
        return false;
    }
    const KDesktopFile file(autostartPath());
    return !file.desktopGroup().readEntry("Hidden", false);
}

void DockApp::setStartAtLogin(bool enable)
{
    if (enable == startAtLogin()) {
        return;
    }

    if (enable) {
        QDir().mkpath(QFileInfo(autostartPath()).absolutePath());
        KDesktopFile file(autostartPath());
        KConfigGroup group = file.desktopGroup();
        group.writeEntry("Type", u"Application"_s);
        group.writeEntry("Name", u"PowerDock"_s);
        group.writeEntry("Comment", u"A macOS-style dock for KDE Plasma"_s);
        group.writeEntry("Icon", u"latte-dock"_s);
        // Absolute path, so a build-tree or ~/.local install works too.
        group.writeEntry("Exec", quoteExec(QCoreApplication::applicationFilePath()));
        group.writeEntry("X-KDE-AutostartPhase", 2);
        group.writeEntry("OnlyShowIn", u"KDE;"_s);
        group.deleteEntry("Hidden");
        saveNow(file);
    } else {
        removeAutostart();
    }
    Q_EMIT startAtLoginChanged();
}

void DockApp::removeAutostart()
{
    QFile::remove(autostartPath());
}

QString DockApp::version() const
{
    return QCoreApplication::applicationVersion();
}

void DockApp::highlightWindows(const QStringList &windowIds)
{
    QDBusMessage message = QDBusMessage::createMethodCall(u"org.kde.KWin"_s,
                                                          u"/org/kde/KWin/HighlightWindow"_s,
                                                          u"org.kde.KWin.HighlightWindow"_s,
                                                          u"highlightWindows"_s);
    message << windowIds;
    QDBusConnection::sessionBus().asyncCall(message);
}

void DockApp::resetToDefaults()
{
    DockSettings *settings = DockSettings::self();
    const QStringList launchers = settings->launchers();
    const bool enabled = settings->dockEnabled();
    const QString favoriteLayout = settings->favoriteLayout();
    settings->setDefaults();
    settings->setLaunchers(launchers);
    settings->setDockEnabled(enabled);
    settings->setFavoriteLayout(favoriteLayout);
    settings->save();
}

void DockApp::trimMemorySoon()
{
    // A window's memory is freed when its render thread has finished, a moment
    // after it is deleted. Freed memory stays with the program unless asked back.
    if (!m_trim) {
        m_trim = new QTimer(this);
        m_trim->setSingleShot(true);
        m_trim->setInterval(1500);
        connect(m_trim, &QTimer::timeout, this, [this] {
            if (QQmlEngine *engine = qmlEngine(this)) {
                engine->trimComponentCache();
                engine->collectGarbage();
            }
            QPixmapCache::clear();
#ifdef __GLIBC__
            malloc_trim(0);
#endif
        });
    }
    m_trim->start();
}
