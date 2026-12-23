// SPDX-License-Identifier: GPL-2.0-or-later

#include <QApplication>
#include <QCommandLineParser>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QStandardPaths>

#include <KAboutData>
#include <KConfig>
#include <KConfigGroup>
#include <KCrash>
#include <KDBusService>
#include <KLocalizedQmlContext>
#include <KLocalizedString>

#include <Plasma/Theme>

#include "appkeys.h"
#include "applauncher.h"
#include "dockapp.h"
#include "powerdocksettings.h"
#include "updater.h"

// After a crash KCrash starts the dock again. If it crashes again at once (a broken
// config, say) that would loop forever, so the starts of the last minute are counted in
// a small file; a clean exit resets it. From the fourth start in a minute the dock is
// not restarted any more and the crash goes to DrKonqi as before.
static QString startCountFile()
{
    QString dir = QStandardPaths::writableLocation(QStandardPaths::RuntimeLocation);
    if (dir.isEmpty()) {
        dir = QDir::tempPath();
    }
    return dir + QStringLiteral("/powerdock-starts");
}

static void resetStartCount()
{
    QFile::remove(startCountFile());
}

// Returns true if a crash should restart the dock.
static bool countStart()
{
    const qint64 now = QDateTime::currentSecsSinceEpoch();
    qint64 since = now;
    int count = 0;
    QFile file(startCountFile());
    if (file.open(QIODevice::ReadOnly)) {
        const QList<QByteArray> parts = file.readAll().trimmed().split(' ');
        file.close();
        if (parts.size() == 2) {
            since = parts.at(0).toLongLong();
            count = parts.at(1).toInt();
        }
    }
    if (now - since > 60 || count < 0) {
        since = now;
        count = 0;
    }
    ++count;
    if (file.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        file.write(QByteArray::number(since) + ' ' + QByteArray::number(count));
    }
    return count <= 3;
}

// On first run, pin the same apps as the user's existing Plasma task manager,
// so switching to PowerDock doesn't lose their launchers.
static void importPanelLaunchers()
{
    KConfigGroup general = KSharedConfig::openConfig(QStringLiteral("powerdockrc"))->group(QStringLiteral("General"));
    if (general.hasKey("Launchers")) {
        return;
    }

    const KConfig applets(QStringLiteral("plasma-org.kde.plasma.desktop-appletsrc"), KConfig::SimpleConfig);
    const KConfigGroup containments = applets.group(QStringLiteral("Containments"));
    for (const QString &containmentId : containments.groupList()) {
        const KConfigGroup containment = containments.group(containmentId);
        if (containment.readEntry("plugin") != QLatin1String("org.kde.panel")) {
            continue;
        }
        const KConfigGroup appletsGroup = containment.group(QStringLiteral("Applets"));
        for (const QString &appletId : appletsGroup.groupList()) {
            const KConfigGroup applet = appletsGroup.group(appletId);
            const QString plugin = applet.readEntry("plugin");
            if (plugin != QLatin1String("org.kde.plasma.icontasks") && plugin != QLatin1String("org.kde.plasma.taskmanager")) {
                continue;
            }
            const QStringList launchers =
                applet.group(QStringLiteral("Configuration")).group(QStringLiteral("General")).readEntry("launchers", QStringList());
            if (!launchers.isEmpty()) {
                DockSettings::self()->setLaunchers(launchers);
                DockSettings::self()->save();
                return;
            }
        }
    }
}

int main(int argc, char **argv)
{
    // The updater's look for a newer release: no window, no dock, gone when answered.
    if (argc == 2 && qstrcmp(argv[1], "--latest-release") == 0) {
        return Updater::printLatestRelease(argc, argv);
    }

    // QApplication (not QGuiApplication): native QMenu context menus come later.
    QApplication app(argc, argv);

    KLocalizedString::setApplicationDomain("powerdock");

    KAboutData about(QStringLiteral("powerdock"),
                     i18n("PowerDock"),
                     QStringLiteral(POWERDOCK_VERSION_STRING),
                     i18n("A macOS-style dock for KDE Plasma"),
                     KAboutLicense::GPL_V2);
    // Not a KDE project, so none of KAboutData's kde.org defaults.
    about.setOrganizationDomain("haseeb3011.github.io");
    about.setDesktopFileName(QStringLiteral("io.github.haseeb3011.powerdock"));
    about.setHomepage(QStringLiteral("https://github.com/Haseeb3011/powerdock"));
    about.setBugAddress("https://github.com/Haseeb3011/powerdock/issues");
    KAboutData::setApplicationData(about);
    QApplication::setWindowIcon(QIcon::fromTheme(QStringLiteral("io.github.haseeb3011.powerdock"), QIcon::fromTheme(QStringLiteral("user-desktop"))));

    QCommandLineParser parser;
    const QCommandLineOption previewOption(QStringLiteral("preview"),
                                           i18n("Show the window preview of a running app (for testing and screenshots)."),
                                           i18n("app name"));
    parser.addOption(previewOption);
    const QCommandLineOption launcherOption(QStringLiteral("launcher"), i18n("Open or close the app launcher."));
    parser.addOption(launcherOption);
    const QCommandLineOption settingsOption(QStringLiteral("settings"), i18n("Open Dock Settings, also when PowerDock is turned off."));
    parser.addOption(settingsOption);
    const QCommandLineOption cleanupOption(
        QStringLiteral("cleanup"),
        i18n("Give back the Super key and Super+1 to 9 and remove the login entry, before uninstalling. Quit the dock first."));
    parser.addOption(cleanupOption);
    about.setupCommandLine(&parser);
    parser.process(app);
    about.processCommandLine(&parser);

    KCrash::initialize();
    // Handled before the single-instance check, which would pass it to a running dock.
    if (parser.isSet(cleanupOption)) {
        AppLauncher::releaseSuperKey();
        AppKeys::releaseKeys();
        DockApp::removeAutostart();
        return 0;
    }

    KDBusService service(KDBusService::Unique);

    // Crashed: start again (KCrash runs the same command), unless it keeps crashing.
    if (countStart()) {
        KCrash::setFlags(KCrash::AutoRestart);
    }
    QObject::connect(&app, &QCoreApplication::aboutToQuit, &app, &resetStartCount);

    if (qEnvironmentVariableIsEmpty("QT_QUICK_CONTROLS_STYLE")) {
        QQuickStyle::setStyle(QStringLiteral("org.kde.desktop"));
    }

    // Instantiating Plasma::Theme makes KSvg resolve images from the active
    // Plasma Style, so the dock background matches the user's panels.
    Plasma::Theme plasmaTheme;
    Q_UNUSED(plasmaTheme);

    importPanelLaunchers();

    // Turned off: leave at once (at login, say), unless the settings were asked for.
    if (!DockSettings::self()->dockEnabled() && !parser.isSet(settingsOption)) {
        resetStartCount();
        fputs(qPrintable(i18n("PowerDock is turned off. To turn it on, open it from the application menu or run powerdock --settings.") + u'\n'), stderr);
        return 0;
    }
    // Docks come and go with screens and the on/off switch; that must not end the program.
    QApplication::setQuitOnLastWindowClosed(false);

    QQmlApplicationEngine engine;
    KLocalization::setupLocalizedContext(&engine);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        [] {
            QCoreApplication::exit(1);
        },
        Qt::QueuedConnection);

    engine.loadFromModule("io.github.haseeb3011.powerdock", "Main");
    if (!DockSettings::self()->dockEnabled() && !engine.rootObjects().isEmpty()) {
        QMetaObject::invokeMethod(engine.rootObjects().constFirst(), "openSettings");
    }

    // A look for a newer release once a day, if the settings say so and this copy is
    // one the updater can replace (ADR-103).
    if (DockSettings::self()->dockEnabled()) {
        Updater *updater = Updater::instance();
        const auto apply = [updater] {
            updater->setAutomatic(DockSettings::self()->checkForUpdates() && updater->canInstall());
        };
        QObject::connect(DockSettings::self(), &DockSettings::CheckForUpdatesChanged, updater, apply);
        QObject::connect(updater, &Updater::showRequested, &engine, [&engine] {
            if (!engine.rootObjects().isEmpty()) {
                QMetaObject::invokeMethod(engine.rootObjects().constFirst(), "openSettings");
            }
        });
        apply();
    }

    // Launching PowerDock again while it runs (e.g. from the app launcher) opens its
    // settings, or with --preview shows an app's windows.
    QObject::connect(&service, &KDBusService::activateRequested, &engine, [&engine, &parser, &previewOption, &launcherOption](const QStringList &arguments) {
        const auto roots = engine.rootObjects();
        if (roots.isEmpty()) {
            return;
        }
        const bool parsed = !arguments.isEmpty() && parser.parse(arguments);
        if (parsed && parser.isSet(launcherOption)) {
            QMetaObject::invokeMethod(roots.first(), "toggleLauncher", Q_ARG(QVariant, QVariant()));
        } else if (parsed && parser.isSet(previewOption)) {
            QMetaObject::invokeMethod(roots.first(), "showPreview", Q_ARG(QVariant, parser.value(previewOption)));
        } else {
            QMetaObject::invokeMethod(roots.first(), "openSettings");
        }
    });

    return app.exec();
}
