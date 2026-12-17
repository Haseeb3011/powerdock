// SPDX-License-Identifier: GPL-2.0-or-later

#include <QApplication>
#include <QCommandLineParser>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QQuickWindow>

#include <KAboutData>
#include <KConfig>
#include <KConfigGroup>
#include <KCrash>
#include <KDBusService>
#include <KLocalizedQmlContext>
#include <KLocalizedString>

#include <Plasma/Theme>

#include "kdocksettings.h"

// On first run, pin the same apps as the user's existing Plasma task manager,
// so switching to KDock doesn't lose their launchers.
static void importPanelLaunchers()
{
    KConfigGroup general = KSharedConfig::openConfig(QStringLiteral("kdockrc"))->group(QStringLiteral("General"));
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
    // QApplication (not QGuiApplication): native QMenu context menus come later.
    QApplication app(argc, argv);

    KLocalizedString::setApplicationDomain("kdock");

    KAboutData about(QStringLiteral("kdock"),
                     i18n("KDock"),
                     QStringLiteral(KDOCK_VERSION_STRING),
                     i18n("A macOS-style dock for KDE Plasma"),
                     KAboutLicense::GPL_V2);
    KAboutData::setApplicationData(about);
    QApplication::setWindowIcon(QIcon::fromTheme(QStringLiteral("latte-dock"), QIcon::fromTheme(QStringLiteral("user-desktop"))));
    QApplication::setDesktopFileName(QStringLiteral("org.kde.kdock"));

    QCommandLineParser parser;
    const QCommandLineOption previewOption(QStringLiteral("preview"),
                                           i18n("Show the window preview of a running app (for testing and screenshots)."),
                                           i18n("app name"));
    parser.addOption(previewOption);
    const QCommandLineOption launcherOption(QStringLiteral("launcher"), i18n("Open or close the app launcher."));
    parser.addOption(launcherOption);
    about.setupCommandLine(&parser);
    parser.process(app);
    about.processCommandLine(&parser);

    KCrash::initialize();
    KDBusService service(KDBusService::Unique);

    if (qEnvironmentVariableIsEmpty("QT_QUICK_CONTROLS_STYLE")) {
        QQuickStyle::setStyle(QStringLiteral("org.kde.desktop"));
    }

    // Instantiating Plasma::Theme makes KSvg resolve images from the active
    // Plasma Style, so the dock background matches the user's panels.
    Plasma::Theme plasmaTheme;
    Q_UNUSED(plasmaTheme);

    importPanelLaunchers();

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

    engine.loadFromModule("org.kde.kdock", "Dock");

    // Launching KDock again while it runs (e.g. from the app launcher) opens its
    // settings, or with --preview shows an app's windows.
    QObject::connect(&service, &KDBusService::activateRequested, &engine, [&engine, &parser, &previewOption, &launcherOption](const QStringList &arguments) {
        const auto roots = engine.rootObjects();
        if (roots.isEmpty()) {
            return;
        }
        const bool parsed = !arguments.isEmpty() && parser.parse(arguments);
        if (parsed && parser.isSet(launcherOption)) {
            QMetaObject::invokeMethod(roots.first(), "toggleLauncher");
        } else if (parsed && parser.isSet(previewOption)) {
            QMetaObject::invokeMethod(roots.first(), "showPreview", Q_ARG(QVariant, parser.value(previewOption)));
        } else {
            QMetaObject::invokeMethod(roots.first(), "openSettings");
        }
    });

    return app.exec();
}
