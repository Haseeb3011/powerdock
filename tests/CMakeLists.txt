# SPDX-License-Identifier: GPL-2.0-or-later

find_package(Qt6 ${QT_MIN_VERSION} REQUIRED COMPONENTS QuickTest)

# Qt 6's runner; /usr/bin/qmltestrunner may be the Qt 5 one.
find_program(QMLTESTRUNNER qmltestrunner PATHS ${QT6_INSTALL_PREFIX}/${QT6_INSTALL_BINS} NO_DEFAULT_PATH)
if(NOT QMLTESTRUNNER)
    find_program(QMLTESTRUNNER qmltestrunner6 qmltestrunner REQUIRED)
endif()

add_test(NAME magnifier
    COMMAND ${QMLTESTRUNNER} -input ${CMAKE_CURRENT_SOURCE_DIR}/tst_magnifier.qml
            -import ${CMAKE_SOURCE_DIR}/src/qml)
set_tests_properties(magnifier PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")

add_test(NAME previewcontroller
    COMMAND ${QMLTESTRUNNER} -input ${CMAKE_CURRENT_SOURCE_DIR}/tst_previewcontroller.qml)
set_tests_properties(previewcontroller PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")

add_test(NAME favoritelayout
    COMMAND ${QMLTESTRUNNER} -input ${CMAKE_CURRENT_SOURCE_DIR}/tst_favoritelayout.qml)
set_tests_properties(favoritelayout PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")

add_test(NAME screenvalues
    COMMAND ${QMLTESTRUNNER} -input ${CMAKE_CURRENT_SOURCE_DIR}/tst_screenvalues.qml)
set_tests_properties(screenvalues PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")

add_test(NAME categories
    COMMAND ${QMLTESTRUNNER} -input ${CMAKE_CURRENT_SOURCE_DIR}/tst_categories.qml)
set_tests_properties(categories PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")

add_test(NAME settingssearch
    COMMAND ${QMLTESTRUNNER} -input ${CMAKE_CURRENT_SOURCE_DIR}/tst_settingssearch.qml)
set_tests_properties(settingssearch PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")

# The rule that decides which MPRIS player belongs to which app (no bus needed).
find_package(Qt6 ${QT_MIN_VERSION} REQUIRED COMPONENTS Test DBus Qml)
qt_add_executable(tst_mediaplayer tst_mediaplayer.cpp ${CMAKE_SOURCE_DIR}/src/mediaplayer.cpp)
target_include_directories(tst_mediaplayer PRIVATE ${CMAKE_SOURCE_DIR}/src)
target_link_libraries(tst_mediaplayer PRIVATE Qt6::Test Qt6::DBus Qt6::Qml)
add_test(NAME mediaplayer COMMAND tst_mediaplayer)

# The rule that decides which app a sound stream belongs to (no sound server needed).
qt_add_executable(tst_soundmatch tst_soundmatch.cpp ${CMAKE_SOURCE_DIR}/src/soundmatch.cpp)
target_include_directories(tst_soundmatch PRIVATE ${CMAKE_SOURCE_DIR}/src)
target_link_libraries(tst_soundmatch PRIVATE Qt6::Test Qt6::Qml)
add_test(NAME soundmatch COMMAND tst_soundmatch)

# What the dock makes of apps' badges and of Plasma's job progress (no bus needed).
qt_add_executable(tst_launcherbadges tst_launcherbadges.cpp ${CMAKE_SOURCE_DIR}/src/launcherbadges.cpp)
target_include_directories(tst_launcherbadges PRIVATE ${CMAKE_SOURCE_DIR}/src)
target_link_libraries(tst_launcherbadges PRIVATE Qt6::Test Qt6::DBus Qt6::Qml)
add_test(NAME launcherbadges COMMAND tst_launcherbadges)

# The blur's shape: the same as KSvg's, for every Plasma Style on this computer.
find_package(KF6 ${KF_MIN_VERSION} REQUIRED COMPONENTS Svg)
qt_add_executable(tst_frameshape tst_frameshape.cpp ${CMAKE_SOURCE_DIR}/src/frameshape.cpp)
target_include_directories(tst_frameshape PRIVATE ${CMAKE_SOURCE_DIR}/src)
target_link_libraries(tst_frameshape PRIVATE Qt6::Test KF6::Svg)
add_test(NAME frameshape COMMAND tst_frameshape)
set_tests_properties(frameshape PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")

# Looking for a newer release, and reading what update.sh did (against a local server).
find_package(Qt6 ${QT_MIN_VERSION} REQUIRED COMPONENTS Network)
find_package(KF6 ${KF_MIN_VERSION} REQUIRED COMPONENTS I18n KIO)
qt_add_executable(tst_updater tst_updater.cpp ${CMAKE_SOURCE_DIR}/src/updater.cpp)
target_include_directories(tst_updater PRIVATE ${CMAKE_SOURCE_DIR}/src)
target_link_libraries(tst_updater PRIVATE Qt6::Test Qt6::Network Qt6::DBus Qt6::Gui Qt6::Qml KF6::I18n KF6::KIOGui)
add_test(NAME updater COMMAND tst_updater)

# Swapping the installed dock, and going back when the new one does not stay up.
add_test(NAME swap COMMAND bash ${CMAKE_CURRENT_SOURCE_DIR}/tst_swap.sh)
