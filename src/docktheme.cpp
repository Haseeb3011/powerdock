// SPDX-License-Identifier: GPL-2.0-or-later

#include "docktheme.h"

#include <Plasma/Theme>

// Newer Plasma picks a colour family with Kirigami's ColorSet; older with its own ColorGroup.
#ifdef HAVE_PLASMA_COLOR_SET
static constexpr auto tooltipColors = Kirigami::Platform::PlatformTheme::ColorSet::Tooltip;
#else
static constexpr auto tooltipColors = Plasma::Theme::ToolTipColorGroup;
#endif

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
#ifdef HAVE_PLASMA_NEGATIVE_BACKGROUND
    return m_theme->color(Plasma::Theme::NegativeBackgroundColor);
#else
    // Older Plasma has no such role. Its negative text colour is the same red.
    return m_theme->color(Plasma::Theme::NegativeTextColor);
#endif
}

QColor DockTheme::negativeTextColor() const
{
    return m_theme->color(Plasma::Theme::NegativeTextColor);
}

QColor DockTheme::tooltipTextColor() const
{
    return m_theme->color(Plasma::Theme::TextColor, tooltipColors);
}

QColor DockTheme::tooltipBackgroundColor() const
{
    return m_theme->color(Plasma::Theme::BackgroundColor, tooltipColors);
}
