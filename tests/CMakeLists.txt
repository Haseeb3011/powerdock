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

add_test(NAME launchersearch
    COMMAND ${QMLTESTRUNNER} -input ${CMAKE_CURRENT_SOURCE_DIR}/tst_launchersearch.qml)
set_tests_properties(launchersearch PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
