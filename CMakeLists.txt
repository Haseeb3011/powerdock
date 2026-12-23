# SPDX-License-Identifier: GPL-2.0-or-later

cmake_minimum_required(VERSION 3.22)

project(powerdock VERSION 0.3.0 LANGUAGES CXX)

set(QT_MIN_VERSION "6.8.0")
set(KF_MIN_VERSION "6.10.0")

find_package(ECM ${KF_MIN_VERSION} REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})

include(KDEInstallDirs)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)
include(FeatureSummary)
include(ECMInstallIcons)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
# libkscreen's headers need C++20.
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 ${QT_MIN_VERSION} REQUIRED COMPONENTS
    Core Gui Widgets DBus Network Qml Quick QuickControls2
)

find_package(KF6 ${KF_MIN_VERSION} REQUIRED COMPONENTS
    CoreAddons Config I18n WindowSystem DBusAddons Crash
    Service KIO Svg Kirigami IconThemes GlobalAccel Runner
)

find_package(LayerShellQt REQUIRED)
# libkscreen is versioned with Plasma, not with the other frameworks.
find_package(KF6Screen REQUIRED)
find_package(Plasma REQUIRED)
find_package(LibTaskManager REQUIRED)
# The favorites and recent files of Plasma's launchers.
find_package(PlasmaActivities REQUIRED)
find_package(PlasmaActivitiesStats REQUIRED)

qt_policy(SET QTP0001 NEW)
qt_policy(SET QTP0004 NEW)

# Older Plasma releases lack a few calls. Probe for each instead of guessing the
# version that added it; the code falls back where one is missing (BUG-031).
include(CheckCXXSourceCompiles)
set(CMAKE_REQUIRED_LIBRARIES LayerShellQt::Interface)
check_cxx_source_compiles("
#include <LayerShellQt/Window>
void probe(LayerShellQt::Window *w) { w->setActivateOnShow(false); }
int main() { return 0; }" HAVE_LAYERSHELL_ACTIVATE_ON_SHOW)
check_cxx_source_compiles("
#include <LayerShellQt/Window>
void probe(LayerShellQt::Window *w) { w->setWantsToBeOnActiveScreen(false); }
int main() { return 0; }" HAVE_LAYERSHELL_WANTS_ACTIVE_SCREEN)
set(CMAKE_REQUIRED_LIBRARIES Plasma::Plasma)
check_cxx_source_compiles("
#include <Plasma/Theme>
int main() { return static_cast<int>(Plasma::Theme::NegativeBackgroundColor) ? 0 : 1; }" HAVE_PLASMA_NEGATIVE_BACKGROUND)
check_cxx_source_compiles("
#include <Plasma/Theme>
void probe(Plasma::Theme &t) { t.color(Plasma::Theme::TextColor, Kirigami::Platform::PlatformTheme::ColorSet::Tooltip); }
int main() { return 0; }" HAVE_PLASMA_COLOR_SET)
unset(CMAKE_REQUIRED_LIBRARIES)
foreach(feature
        HAVE_LAYERSHELL_ACTIVATE_ON_SHOW HAVE_LAYERSHELL_WANTS_ACTIVE_SCREEN
        HAVE_PLASMA_NEGATIVE_BACKGROUND HAVE_PLASMA_COLOR_SET)
    if(${feature})
        add_compile_definitions(${feature})
    endif()
endforeach()

add_subdirectory(src)

if(BUILD_TESTING)
    add_subdirectory(tests)
endif()

feature_summary(WHAT ALL FATAL_ON_MISSING_REQUIRED_PACKAGES)
