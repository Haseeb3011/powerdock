// SPDX-License-Identifier: GPL-2.0-or-later

#include "docktheme.h"

#include <Plasma/Theme>

using ColorSet = Kirigami::Platform::PlatformTheme::ColorSet;

DockTheme::DockTheme(QObject *parent)
    : QObject(parent)
    , m_theme(std::make_unique<Plasma::Theme>())
{
    connect(m_theme.get(), &Plasma::Theme::themeChanged, this, &DockTheme::themeChanged);
}

DockTheme::~DockTheme() = default;

QColor DockTheme::textColor() const
{
    return m_theme->color(Plasma::Theme::TextColor);
}

QColor DockTheme::backgroundColor() const
{
    return m_theme->color(Plasma::Theme::BackgroundColor);
}

QColor DockTheme::highlightColor() const
{
    return m_theme->color(Plasma::Theme::HighlightColor);
}

QColor DockTheme::highlightedTextColor() const
{
    return m_theme->color(Plasma::Theme::HighlightedTextColor);
}

QColor DockTheme::negativeBackgroundColor() const
{
    return m_theme->color(Plasma::Theme::NegativeBackgroundColor);
}

QColor DockTheme::negativeTextColor() const
{
    return m_theme->color(Plasma::Theme::NegativeTextColor);
}

QColor DockTheme::tooltipTextColor() const
{
    return m_theme->color(Plasma::Theme::TextColor, ColorSet::Tooltip);
}

QColor DockTheme::tooltipBackgroundColor() const
{
    return m_theme->color(Plasma::Theme::BackgroundColor, ColorSet::Tooltip);
}
