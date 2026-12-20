# SPDX-License-Identifier: GPL-2.0-or-later
{
  description = "A macOS-style dock for KDE Plasma 6";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        powerdock = pkgs.callPackage ./packaging/nix/package.nix { };
        default = powerdock;
      });
    };
}
