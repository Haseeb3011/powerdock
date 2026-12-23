# Installing PowerDock

PowerDock needs **KDE Plasma 6 on Wayland**, with KDE Frameworks 6.10 and Qt 6.8 or newer. X11 is not supported. Plasma's volume module (**plasma-pa**, part of a usual Plasma desktop) is optional: without it there is no mute button in previews.

Every way of installing builds it from source against your own Plasma, because the Plasma libraries it uses change between releases ([ADR-071](DECISIONS.md#adr-071-one-installer-that-builds-from-source-on-every-distribution)). After a major Plasma upgrade it may need building again: [Update or Repair](#updating), or the command below.

Use one way only: a copy in `~/.local` takes priority over a packaged one.

## With one command

For every distribution in the [table below](#distributions) except NixOS:

```sh
curl -fsSL https://raw.githubusercontent.com/Haseeb3011/powerdock/main/get.sh | bash
```

It installs the newest release into `~/.local`. If packages are missing, it shows your package manager's command and asks before running it with `sudo` (or `doas`). Answer no and nothing is installed. You can [read the script](../get.sh) first.

| End the line with | To |
|---|---|
| `\| bash -s -- --autostart` | also start PowerDock at login |
| `\| bash -s -- --print-deps` | only list the packages it needs |

## Updating

PowerDock looks for a new release once a day and tells you (**General** → **Check for updates automatically** turns that off). To update: right-click the dock → **Dock Settings…** → **General** → **Check for Updates**, then **Update**. Running the command above again does the same.

The new version is built while your dock keeps running, then swapped in. If it does not stay up, the one you had comes back by itself. Afterwards, General also offers **Go Back** to the version before. If PowerDock no longer starts (after a Plasma upgrade, say), right-click it in the application menu → **Update or Repair**. If packages are missing, use **Retry in Terminal**, which can ask for your password.

A copy installed by a package manager is updated there.

## On NixOS

With flakes enabled:

```sh
nix profile install github:Haseeb3011/powerdock
```

Or add the flake to your configuration and put `inputs.powerdock.packages.${pkgs.system}.default` in `environment.systemPackages`. Use a nixpkgs close to the one your Plasma comes from (`inputs.powerdock.inputs.nixpkgs.follows = "nixpkgs"`).

## As a package on Arch and relatives

Pacman then knows about PowerDock and can remove it cleanly. The recipe is in this repository; it is not on the AUR.

```sh
git clone https://github.com/Haseeb3011/powerdock.git
cd powerdock/packaging/aur
makepkg -si
```

To update, run `git pull` and `makepkg -si` again.

## From a clone

`./get.sh --print-deps` lists the packages to install. Then `./install.sh --autostart` installs what you have checked out into `~/.local`. To work on the code, see [DEVELOPMENT.md](DEVELOPMENT.md).

## Distributions

| Distribution | Relatives using the same packages | Checked with |
|---|---|---|
| Arch | CachyOS, EndeavourOS, Manjaro, Garuda | Plasma 6.8 |
| Fedora KDE | Nobara | Fedora 45, Plasma 6.8 |
| openSUSE Tumbleweed | | Plasma 6.8 |
| Ubuntu and Kubuntu 26.04 or newer | | Ubuntu 26.04, Plasma 6.6 |
| KDE neon (24.04 base) | | Plasma 6.8 |
| Debian 13 or newer | | Plasma 6.3 |
| Alpine edge | postmarketOS | Plasma 6.8; run `apk add bash curl` first |
| Void | | Plasma 6.8 |
| NixOS | | nixos-unstable, Plasma 6.8 |

"Checked" means that a script installed exactly the packages `get.sh` asks for in a container of that distribution, built PowerDock, ran its unit tests, installed it and started it without a screen. NixOS builds and starts the flake instead. It does not show how the dock looks or behaves there. The relatives have not been checked, except CachyOS, where PowerDock is developed and used. The results: [each Plasma version, at the first run](TEST-RESULTS.md#distributions-2026-12-20), and [the latest run](TEST-RESULTS.md#distributions-for-040-2026-12-23).

- **Other distributions with Plasma 6** (Gentoo, Solus and more): `get.sh` has no package list for them. It warns and tries the build; install the development packages of whatever CMake says is missing.
- **Image-based systems** (Fedora Kinoite, Bazzite, openSUSE Aeon): `get.sh` prints the `rpm-ostree` or `transactional-update` command that adds the packages. Run it, restart, and run `get.sh` again. Not tried.
- **Not possible:** releases with Plasma 5 (Ubuntu 24.04, Debian 12), SteamOS, and desktops other than Plasma.
- **No Flatpak, Snap or AppImage:** they can't use your Plasma's own libraries, and KWin does not give sandboxed apps the window list a dock needs.

## Uninstalling

```sh
curl -fsSL https://raw.githubusercontent.com/Haseeb3011/powerdock/main/uninstall.sh | bash
```

From a clone, `./uninstall.sh` does the same. It quits PowerDock, gives the Super key and Super+1 to 9 back to whatever had them, removes the login entry and deletes what was installed into `~/.local`. Your settings are kept; add `--purge` (`| bash -s -- --purge`) to delete them too.

If you installed a package, run the script **first**, so PowerDock can still give the Super key back. Then remove the package: `sudo pacman -R powerdock`, or `nix profile remove powerdock`.
