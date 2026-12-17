// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QColor>
#include <QObject>
#include <QtQml/qqmlregistration.h>

#include <memory>

namespace Plasma
{
class Theme;
}

/*
 * Colours of the active Plasma Style (the same source Plasma's own panels use),
 * which can differ from the application colour scheme Kirigami.Theme reports.
 */
class DockTheme : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QColor textColor READ textColor NOTIFY themeChanged)
    Q_PROPERTY(QColor backgroundColor READ backgroundColor NOTIFY themeChanged)
    Q_PROPERTY(QColor highlightColor READ highlightColor NOTIFY themeChanged)
    Q_PROPERTY(QColor highlightedTextColor READ highlightedTextColor NOTIFY themeChanged)
    Q_PROPERTY(QColor negativeBackgroundColor READ negativeBackgroundColor NOTIFY themeChanged)
    Q_PROPERTY(QColor negativeTextColor READ negativeTextColor NOTIFY themeChanged)
    Q_PROPERTY(QColor tooltipTextColor READ tooltipTextColor NOTIFY themeChanged)
    Q_PROPERTY(QColor tooltipBackgroundColor READ tooltipBackgroundColor NOTIFY themeChanged)

public:
    explicit DockTheme(QObject *parent = nullptr);
    ~DockTheme() override;

    QColor textColor() const;
    QColor backgroundColor() const;
    QColor highlightColor() const;
    QColor highlightedTextColor() const;
    QColor negativeBackgroundColor() const;
    QColor negativeTextColor() const;
    QColor tooltipTextColor() const;
    QColor tooltipBackgroundColor() const;

Q_SIGNALS:
    void themeChanged();

private:
    std::unique_ptr<Plasma::Theme> m_theme;
};
