// SPDX-License-Identifier: GPL-2.0-or-later

#include "screens.h"

#include <QGuiApplication>
#include <QScreen>

#include <KLocalizedString>
#include <KScreen/Config>
#include <KScreen/ConfigMonitor>
#include <KScreen/GetConfigOperation>
#include <KScreen/Output>

Screens::Screens(QObject *parent)
    : QObject(parent)
{
    connect(qGuiApp, &QGuiApplication::screenAdded, this, [this] {
        refresh();
    });
    // The screen may still be listed while this is emitted.
    connect(qGuiApp, &QGuiApplication::screenRemoved, this, [this](QScreen *screen) {
        refresh(screen);
    });
    connect(qGuiApp, &QGuiApplication::primaryScreenChanged, this, [this] {
        refresh();
    });

    // Until libkscreen answers, Qt's idea of the main screen is used.
    auto *operation = new KScreen::GetConfigOperation(KScreen::GetConfigOperation::NoEDID, this);
    connect(operation, &KScreen::ConfigOperation::finished, this, [this](KScreen::ConfigOperation *finished) {
        if (finished->hasError()) {
            qWarning("PowerDock: could not read the screen configuration: %s", qPrintable(finished->errorString()));
            return;
        }
        m_config = static_cast<KScreen::GetConfigOperation *>(finished)->config();
        // Keeps m_config up to date.
        KScreen::ConfigMonitor::instance()->addConfig(m_config);
        connect(KScreen::ConfigMonitor::instance(), &KScreen::ConfigMonitor::configurationChanged, this, [this] {
            refresh();
        });
        refresh();
    });

    refresh();
}

QStringList Screens::names() const
{
    return m_names;
}

QString Screens::mainScreen() const
{
    return m_names.value(0);
}

QVariantList Screens::list() const
{
    return m_list;
}

void Screens::refresh(const QScreen *removed)
{
    QList<const QScreen *> screens;
    const auto connected = QGuiApplication::screens();
    for (const QScreen *screen : connected) {
        // Qt stands in a nameless placeholder while nothing is connected.
        if (screen != removed && !screen->name().isEmpty()) {
            screens.append(screen);
        }
    }

    QString mainName;
    if (m_config) {
        if (const KScreen::OutputPtr output = m_config->primaryOutput()) {
            mainName = output->name();
        }
    }
    const auto isNamed = [&screens](const QString &name) {
        return std::any_of(screens.cbegin(), screens.cend(), [&name](const QScreen *s) {
            return s->name() == name;
        });
    };
    if (!isNamed(mainName)) {
        const QScreen *primary = QGuiApplication::primaryScreen();
        mainName = primary && isNamed(primary->name()) ? primary->name() : screens.isEmpty() ? QString() : screens.first()->name();
    }
    std::stable_partition(screens.begin(), screens.end(), [&mainName](const QScreen *s) {
        return s->name() == mainName;
    });

    QStringList names;
    QVariantList list;
    for (const QScreen *screen : std::as_const(screens)) {
        const QString maker = QStringList{screen->manufacturer(), screen->model()}.join(u' ').trimmed();
        const QSize size = screen->size() * screen->devicePixelRatio();
        const QString resolution = i18nc("@label screen resolution", "%1 × %2", QString::number(size.width()), QString::number(size.height()));
        names.append(screen->name());
        list.append(QVariantMap{
            {QStringLiteral("name"), screen->name()},
            {QStringLiteral("description"), maker.isEmpty() ? resolution : maker + QStringLiteral(", ") + resolution},
            {QStringLiteral("isMain"), screen->name() == mainName},
        });
    }

    if (names == m_names && list == m_list) {
        return;
    }
    m_names = names;
    m_list = list;
    Q_EMIT changed();
}
