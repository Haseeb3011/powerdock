# SPDX-License-Identifier: GPL-2.0-or-later
# The oldest system PowerDock is checked against: KDE Frameworks 6.13, Plasma 6.3, Qt 6.8.
FROM debian:trixie
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    build-essential cmake ninja-build extra-cmake-modules pkg-config ca-certificates dbus dbus-x11 \
    qt6-base-dev qt6-declarative-dev qt6-declarative-dev-tools \
    libkf6coreaddons-dev libkf6config-dev libkf6i18n-dev libkf6windowsystem-dev libkf6dbusaddons-dev \
    libkf6crash-dev libkf6service-dev libkf6kio-dev libkf6svg-dev libkf6iconthemes-dev libkf6globalaccel-dev libkscreen-dev \
    libkf6runner-dev libplasmaactivities-dev libplasmaactivitiesstats-dev \
    libkirigami-dev liblayershellqtinterface-dev libplasma-dev plasma-workspace-dev \
    qml6-module-qtquick qml6-module-qtquick-window qml6-module-qtquick-controls qml6-module-qtquick-templates \
    qml6-module-qtquick-layouts qml6-module-qtquick-effects qml6-module-qtqml-workerscript qml6-module-qttest \
    qml6-module-org-kde-kirigami qml6-module-org-kde-ksvg qml6-module-org-kde-pipewire \
    qml6-module-org-kde-desktop qml6-module-org-kde-iconthemes plasma-workspace
