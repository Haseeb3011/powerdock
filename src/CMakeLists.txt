# SPDX-License-Identifier: GPL-2.0-or-later

add_executable(powerdock)

target_sources(powerdock PRIVATE
    main.cpp
)

# Put the QML files at the module's root in the resources. Left in qml/, they are
# seen as a second copy of the module and Qt 6.8 refuses to load them (BUG-032).
file(GLOB qml_sources RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} qml/*.qml qml/*.js)
foreach(source IN LISTS qml_sources)
    get_filename_component(name ${source} NAME)
    set_source_files_properties(${source} PROPERTIES QT_RESOURCE_ALIAS ${name})
endforeach()

qt_add_qml_module(powerdock
    URI io.github.haseeb3011.powerdock
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/Dock.qml
        qml/DockItem.qml
        qml/DockTile.qml
        qml/IconAhead.qml
        qml/HoverLabel.qml
        qml/Poof.qml
        qml/TrashItem.qml
        qml/SettingsWindow.qml
        qml/SettingsGroup.qml
        qml/SettingRow.qml
        qml/SettingsSearch.js
        qml/PreviewController.qml
        qml/PreviewSizes.qml
        qml/DockPreview.qml
        qml/WindowPreview.qml
        qml/Launcher.qml
        qml/LauncherButton.qml
        qml/CompactLauncher.qml
        qml/FullScreenLauncher.qml
        qml/FavoritesGrid.qml
        qml/SearchField.qml
        qml/SearchResults.qml
        qml/ItemFrame.qml
        qml/AppTile.qml
        qml/AppList.qml
        qml/PowerButtons.qml
        qml/ProfileButton.qml
        qml/FlatButton.qml
        qml/FooterButton.qml
        qml/SectionHeader.qml
        qml/FolderPopup.qml
        qml/FavoriteTile.qml
        qml/LauncherLabel.qml
        qml/PointerWatch.qml
        qml/FavoriteLayout.js
        qml/Magnifier.js
        qml/ScreenValues.js
        qml/SoundStreams.qml
        qml/RecentItem.qml
        qml/SeekBar.qml
        qml/CategoryBar.qml
        qml/CategoryGrid.qml
        qml/CategoryPopup.qml
        qml/ViewButton.qml
        qml/Categories.js
    SOURCES
        shellwindow.cpp shellwindow.h
        frameshape.cpp frameshape.h
        dockwindow.cpp dockwindow.h
        panelspace.cpp panelspace.h
        launcherwindow.cpp launcherwindow.h
        popupwindow.cpp popupwindow.h
        applauncher.cpp applauncher.h
        docktheme.cpp docktheme.h
        dockmenus.cpp dockmenus.h
        launcherbadges.cpp launcherbadges.h
        trash.cpp trash.h
        mediaplayer.cpp mediaplayer.h
        soundmatch.cpp soundmatch.h
        appkeys.cpp appkeys.h
        dockapp.cpp dockapp.h
        screens.cpp screens.h
        favorites.cpp favorites.h
        recentfiles.cpp recentfiles.h
        searchmodel.h
        updater.cpp updater.h
)

kconfig_target_kcfg_file(powerdock
    FILE powerdocksettings.kcfg
    CLASS_NAME DockSettings
    MUTATORS
    SINGLETON
    GENERATE_PROPERTIES
    DEFAULT_VALUE_GETTERS
    GENERATE_MOC
    QML_REGISTRATION
)

target_compile_definitions(powerdock PRIVATE POWERDOCK_VERSION_STRING="${PROJECT_VERSION}")

target_link_libraries(powerdock PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Widgets
    Qt6::DBus
    Qt6::Network
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    KF6::CoreAddons
    KF6::ConfigGui
    KF6::I18n
    KF6::I18nQml
    KF6::WindowSystem
    KF6::Svg
    KF6::KirigamiPlatform
    KF6::DBusAddons
    KF6::Crash
    KF6::Service
    KF6::GlobalAccel
    KF6::KIOCore
    KF6::KIOGui
    KF6::KIOWidgets
    KF6::Screen
    KF6::Runner
    Plasma::Activities
    Plasma::ActivitiesStats
    PW::LibTaskManager
    Plasma::Plasma
    LayerShellQt::Interface
)

install(TARGETS powerdock ${KDE_INSTALL_TARGETS_DEFAULT_ARGS})
# The updater, which has to run apart from the program it replaces (ADR-102).
install(PROGRAMS ../data/update/update.sh DESTINATION ${KDE_INSTALL_DATADIR}/powerdock)
install(FILES ../data/update/swap.sh DESTINATION ${KDE_INSTALL_DATADIR}/powerdock)
# The launcher entry needs the installed binary's absolute path: ~/.local/bin
# is not on every session's PATH, and KWin matches permissions by that path.
configure_file(../data/io.github.haseeb3011.powerdock.desktop.in ${CMAKE_CURRENT_BINARY_DIR}/io.github.haseeb3011.powerdock.desktop @ONLY)
install(FILES ${CMAKE_CURRENT_BINARY_DIR}/io.github.haseeb3011.powerdock.desktop DESTINATION ${KDE_INSTALL_APPDIR})
# The icon: one scalable drawing and two for the small sizes (data/icons, named SIZE-apps-NAME.svg).
ecm_install_icons(ICONS
    ../data/icons/sc-apps-io.github.haseeb3011.powerdock.svg
    ../data/icons/16-apps-io.github.haseeb3011.powerdock.svg
    ../data/icons/22-apps-io.github.haseeb3011.powerdock.svg
    DESTINATION ${KDE_INSTALL_ICONDIR} THEME hicolor)
