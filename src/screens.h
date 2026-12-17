// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QObject>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

#include <KScreen/Types>

class QScreen;

/*
 * The connected screens, and which one KDE treats as the main (primary) one.
 *
 * Qt's own primaryScreen() does not follow the order set in System Settings on
 * Wayland, so that is read from libkscreen.
 */
class Screens : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    /// Connector names ("HDMI-A-1"), the main screen first.
    Q_PROPERTY(QStringList names READ names NOTIFY changed)
    Q_PROPERTY(QString mainScreen READ mainScreen NOTIFY changed)
    /// The same screens for the settings window: { name, description, isMain }.
    Q_PROPERTY(QVariantList list READ list NOTIFY changed)

public:
    explicit Screens(QObject *parent = nullptr);

    QStringList names() const;
    QString mainScreen() const;
    QVariantList list() const;

Q_SIGNALS:
    void changed();

private:
    void refresh(const QScreen *removed = nullptr);

    KScreen::ConfigPtr m_config;
    QStringList m_names;
    QVariantList m_list;
};
