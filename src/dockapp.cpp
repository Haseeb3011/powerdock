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
#include "shellwindow.h"

#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QDir>
#include <QGuiApplication>
#include <QFile>
#include <QIcon>
#include <QImage>
#include <QStandardPaths>
#include <QUrl>

#include <KDesktopFile>
#include <KConfigGroup>
#include <KService>
#include <KSharedConfig>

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
    // What KDE's own icon loaders listen to. Queued behind them, so that the new
    // theme is in use when the icons are measured again.
    QDBusConnection::sessionBus().connect(QString(), u"/KIconLoader"_s, u"org.kde.KIconLoader"_s, u"iconChanged"_s, this, SLOT(iconThemeSwitched()));
}

void DockApp::iconThemeSwitched()
{
    QTimer::singleShot(500, this, [this] {
        ++m_iconThemeRevision;
        Q_EMIT iconThemeChanged();
    });
}

int DockApp::iconThemeRevision() const
{
    return m_iconThemeRevision;
}

qreal DockApp::iconFill(const QString &icon, const QString &fallback) const
{
    const QString path = icon.startsWith("file:"_L1) ? QUrl(icon).toLocalFile() : icon;
    const QIcon loaded = path.startsWith(u'/') ? QIcon(path) : QIcon::fromTheme(path, QIcon::fromTheme(fallback));
    const QImage image = loaded.pixmap(QSize(96, 96), 1.0).toImage().convertToFormat(QImage::Format_ARGB32);
    if (image.isNull()) {
        return 1;
    }
    QRect drawn;
    for (int y = 0; y < image.height(); ++y) {
        const auto *line = reinterpret_cast<const QRgb *>(image.constScanLine(y));
        for (int x = 0; x < image.width(); ++x) {
            if (qAlpha(line[x]) > 40) { // a soft shadow is not the icon
                drawn |= QRect(x, y, 1, 1);
            }
        }
    }
    return drawn.isEmpty() ? 1 : qreal(qMax(drawn.width(), drawn.height())) / qMax(image.width(), image.height());
}

int DockApp::minimizeAnimationMs() const
{
    // A missing file or key gives the defaults: the same on every distribution.
    const KSharedConfigPtr kwin = KSharedConfig::openConfig(u"kwinrc"_s, KConfig::SimpleConfig);
    kwin->reparseConfiguration();
    const KConfigGroup plugins = kwin->group(u"Plugins"_s);
    if (plugins.readEntry("magiclampEnabled", false)) {
        const int ms = kwin->group(u"Effect-magiclamp"_s).readEntry("AnimationDuration", 0);
        return ms > 0 ? ms : 250;
    }
    return plugins.readEntry("squashEnabled", true) ? 250 : 0;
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
        group.writeEntry("Icon", u"io.github.haseeb3011.powerdock"_s);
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
            // The graphics driver's turn, once what was freed counts as old (over a second).
            // It works by the second: the first time it finds what is old, the next it
            // gives that back, unless the graphics chip was still at it.
            for (const int wait : {2500, 4000, 6000}) {
                QTimer::singleShot(wait, this, [] {
                    const QWindowList windows = QGuiApplication::allWindows();
                    for (QWindow *window : windows) {
                        if (auto *shell = qobject_cast<ShellWindow *>(window)) {
                            shell->drainGraphicsCache();
                        }
                    }
                });
            }
        });
    }
    m_trim->start();
}

QVariantMap DockApp::appInfo(const QString &launcherUrl) const
{
    const QString prefix = u"applications:"_s;
    if (!launcherUrl.startsWith(prefix)) {
        return {};
    }
    const KService::Ptr service = KService::serviceByStorageId(launcherUrl.mid(prefix.size()));
    // Hidden from menus: a helper, or a window matched to the wrong entry (BUG-085).
    // Nor the dock's own settings window.
    if (!service || service->noDisplay() || service->desktopEntryName() == QGuiApplication::desktopFileName()) {
        return {};
    }
    return {{u"storageId"_s, service->storageId()}, {u"name"_s, service->name()}, {u"icon"_s, service->icon()}};
}

QIcon DockApp::icon(const QString &name) const
{
    return QDir::isAbsolutePath(name) ? QIcon(name) : QIcon::fromTheme(name);
}
