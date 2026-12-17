// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QtQml/qqmlregistration.h>

#include <KConfigGroup>
#include <KRunner/ResultsModel>
#include <KSharedConfig>

/*
 * The search behind KRunner and Plasma's launcher, so results (apps, files,
 * settings, sums) and the choice of what is searched match System Settings.
 */
class SearchModel : public KRunner::ResultsModel
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit SearchModel(QObject *parent = nullptr)
        : KRunner::ResultsModel(parent)
    {
        using namespace Qt::StringLiterals;
        // The kinds of result shown first, as Kickoff reads them: apps unless changed.
        const KConfigGroup favorites = KSharedConfig::openConfig(u"krunnerrc"_s)->group(u"Plugins"_s).group(u"Favorites"_s);
        setFavoriteIds(favorites.readEntry("plugins", QStringList{u"krunner_services"_s}));
    }
};
