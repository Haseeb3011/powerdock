add_executable(kdock)

target_sources(kdock PRIVATE
    main.cpp
)

qt_add_qml_module(kdock
    URI org.kde.kdock
    VERSION 1.0
    QML_FILES
        qml/Dock.qml
        qml/DockItem.qml
        qml/HoverLabel.qml
        qml/Poof.qml
        qml/TrashItem.qml
        qml/SettingsWindow.qml
        qml/Magnifier.js
    SOURCES
        dockwindow.cpp dockwindow.h
        docktheme.cpp docktheme.h
        dockmenus.cpp dockmenus.h
        launcherbadges.cpp launcherbadges.h
        trash.cpp trash.h
        dockapp.cpp dockapp.h
)

kconfig_target_kcfg_file(kdock
    FILE kdocksettings.kcfg
    CLASS_NAME DockSettings
    MUTATORS
    SINGLETON
    GENERATE_PROPERTIES
    DEFAULT_VALUE_GETTERS
    GENERATE_MOC
    QML_REGISTRATION
)

target_compile_definitions(kdock PRIVATE KDOCK_VERSION_STRING="${PROJECT_VERSION}")

target_link_libraries(kdock PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Widgets
    Qt6::DBus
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
    KF6::KIOCore
    KF6::KIOGui
    KF6::KIOWidgets
    PW::LibTaskManager
    Plasma::Plasma
    LayerShellQt::Interface
)

install(TARGETS kdock ${KDE_INSTALL_TARGETS_DEFAULT_ARGS})
install(FILES ../data/org.kde.kdock.desktop DESTINATION ${KDE_INSTALL_APPDIR})
