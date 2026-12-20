# SPDX-License-Identifier: GPL-2.0-or-later
{
  lib,
  stdenv,
  cmake,
  ninja,
  pkg-config,
  kdePackages,
}:

stdenv.mkDerivation {
  pname = "powerdock";
  version = builtins.head (
    builtins.match ".*project\\(powerdock VERSION ([0-9.]+).*" (builtins.readFile ../../CMakeLists.txt)
  );

  src = lib.cleanSource ../..;

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    kdePackages.extra-cmake-modules
    kdePackages.wrapQtAppsHook
  ];

  # Also what the wrapper takes its QML modules from.
  buildInputs = with kdePackages; [
    qtbase
    qtdeclarative
    qtwayland
    kcoreaddons
    kconfig
    ki18n
    kwindowsystem
    kdbusaddons
    kcrash
    kservice
    kio
    ksvg
    kirigami
    kiconthemes
    kglobalaccel
    krunner
    kpipewire
    qqc2-desktop-style
    layer-shell-qt
    libkscreen
    libplasma
    plasma-workspace
    plasma-activities
    plasma-activities-stats
  ];

  cmakeFlags = [ (lib.cmakeBool "BUILD_TESTING" false) ];

  meta = {
    description = "A macOS-style dock for KDE Plasma 6 that follows your Plasma theme";
    homepage = "https://github.com/Haseeb3011/powerdock";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    mainProgram = "powerdock";
  };
}
