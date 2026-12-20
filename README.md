# PowerDock

A macOS-style dock for **KDE Plasma 6** that still looks like part of Plasma.

PowerDock adds the dock behaviours Plasma's panels lack: parabolic zoom, bounce on launch, running dots, unread badges, dragging an icon off the dock to remove it, and a Trash. It draws everything with your own Plasma Style, colour scheme, accent colour, icon theme, blur and animation speed, so it looks like part of the desktop rather than a reskin.

![PowerDock on the MacTahoe-Dark Plasma Style](docs/images/dock.png)

> **Status:** v0.2.6, working prototype. Every v1 feature is implemented and the dock runs on Plasma 6.8 / Wayland. Most interactive behaviour has been checked in a test desktop with virtual screens; **much has not been tried on real hardware**, including two real monitors and touch. See [docs/TESTING.md](docs/TESTING.md) for exactly what has and hasn't been checked.

## Features

| Feature | What it does |
|---|---|
| **Parabolic zoom** | Icons swell as the pointer passes over them, with a smooth cos² falloff. The icon under the pointer never slides away. Icons stay sharp at every size. |
| **Bounce** | An app bounces while it launches, and bounces 3 times when it asks for attention, repeating every 5 s. |
| **Running dots** | One dot per open window (up to 3). The active app's dots use your accent colour. |
| **Window previews** | Rest the pointer on a running app to see live thumbnails of its windows: click to switch, close from the card. Can be turned off in the settings. |
| **Pinned apps** | Pinned apps come first, then a separator, then other running apps. Your pins are imported from Plasma's task manager on first run. |
| **Drag and drop** | Drag icons to reorder them. Drag a pinned icon off the dock to remove it, with a puff of smoke. Drag a running app among the pinned ones to pin it. Drop an app on the dock to pin it. Drop files on an app to open them with it, or on the Trash to delete them. Hold a file over an app to bring its window forward. |
| **Smart clicks** | Click to launch or focus an app. Click the active app to minimise it. Click an app with several windows to bring them all forward, or to cycle through them if it's already in front. Middle-click opens a new window. |
| **Badges** | Unread counts, progress bars and urgency from apps that publish them, such as Thunderbird, Telegram, Discord and Firefox downloads. |
| **Right-click menus** | Native menus listing the app's windows, its own actions (for example "New Private Window"), New Window, Keep in Dock, and Close. |
| **App launcher** | A button on the dock and the **Super** key open a compact panel (your KDE favorites, with pop-up folders, recent files, all apps) or a full-screen grid laid out like Launchpad. Search apps, files and settings; right-click a result to pin it. A footer like Windows 11's: your name (account settings), shortcuts (System Settings, and folders if you choose) and one Power menu (Sleep, Restart, Shut Down, Lock Screen, Log Out), or four plain buttons. Right-click an empty place for **Dock Settings…**. |
| **Trash** | An empty or full icon, click to open, right-click to empty, drop files to delete them. |
| **Visibility** | Always visible (maximised windows stop above the dock), auto-hide, dodge windows, or dodge the active window. Push the pointer against the bottom edge to reveal it. |
| **Magic Lamp** | Minimised windows fly into their own icon. |
| **Settings** | A settings window that applies changes live. Open it by right-clicking the dock or launching PowerDock again. |
| **Several screens** | A dock on every screen, or only the ones you tick; the main screen always has one. Each dock shows all running apps, or only those on its screen. |
| **On/off and button icon** | Turn PowerDock off from its settings and back on from the application menu. Choose the launcher button's icon. |

![Settings window](docs/images/settings.png)

## Why a standalone dock and not a panel widget?

A Plasma panel can't let icons grow past its own height, and it can't let clicks pass through its empty space. Real zoom needs both. PowerDock is therefore its own Wayland layer-shell surface, like a panel, but it still uses Plasma's own libraries for tasks, theming and blur. The full reasoning is in [docs/DECISIONS.md](docs/DECISIONS.md#adr-001-standalone-dock-instead-of-a-panel-widget).

## Supported distributions

PowerDock needs **KDE Plasma 6 on Wayland** (KDE Frameworks 6.10 and Qt 6.8 or newer). X11 is not supported. It was developed on CachyOS with Plasma 6.8, and that is the only place it has been used on a real desktop.

For the others, "checked" means a script did this in a container of the distribution: installed exactly the packages `get.sh` asks for, built, ran the unit tests, installed, and started the dock in both launcher styles without a screen ([`scripts/test-distros.sh`](scripts/test-distros.sh)). It does not show how the dock looks or behaves on that desktop: reports are welcome.

| Distribution | Also covers | Checked with | Install with |
|---|---|---|---|
| Arch | CachyOS, EndeavourOS, Manjaro, Garuda | Plasma 6.8 | `get.sh`, or the package recipe |
| Fedora KDE | Nobara | Fedora 45, Plasma 6.8 | `get.sh` |
| openSUSE Tumbleweed | | Plasma 6.8 | `get.sh` |
| Ubuntu / Kubuntu 26.04 or newer | | Ubuntu 26.04, Plasma 6.6 | `get.sh` |
| KDE neon (24.04 base) | | Plasma 6.8 | `get.sh` |
| Debian 13 or newer | | Plasma 6.3 | `get.sh` |
| Alpine edge | postmarketOS | Plasma 6.8, musl | `get.sh` (first `apk add bash curl`) |
| Void | | Plasma 6.8 | `get.sh` |
| NixOS | | nixos-unstable, Plasma 6.8 (flake built and started) | the flake |

"Also covers" lists relatives that use the same packages; they have not been checked themselves.

- **Other distributions with Plasma 6** (Gentoo, Solus and more): `get.sh` has no package list for them. It warns and tries the build; install the development packages of whatever CMake says is missing.
- **Image-based systems** (Fedora Kinoite, Bazzite, openSUSE Aeon): `get.sh` prints the `rpm-ostree` or `transactional-update` command to add the packages, then you restart and run it again. Not tried.
- **Not possible:** releases that ship Plasma 5 (Ubuntu 24.04, Debian 12) and SteamOS. Linux Mint and other desktops without Plasma can't run it either.
- **No Flatpak, Snap or AppImage.** The dock is built against your Plasma's own libraries, and KWin does not give sandboxed apps the window list it needs.

## Build and run

```sh
git clone https://github.com/Haseeb3011/powerdock.git
cd powerdock
./run.sh            # configures on first run, builds, replaces a running PowerDock, starts it
```

Or by hand:

```sh
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug
cmake --build build
./build/bin/powerdock
ctest --test-dir build          # unit tests
```

While you try PowerDock, set your existing bottom task panel to auto-hide or remove it, or the two will overlap.

## Install

Every option builds PowerDock from source against your own Qt and Plasma, so it looks and behaves the same however you install it, and keeps working with your distribution's library versions. After a major Plasma upgrade, run it again.

**With one command** (every distribution above except NixOS). This installs the newest release into `~/.local`. Run it again to update. If packages are missing, it shows your package manager's command and asks before running it with `sudo` (or `doas`); answer no and nothing is installed. [Read the script](get.sh) first if you like.

```sh
curl -fsSL https://raw.githubusercontent.com/Haseeb3011/powerdock/main/get.sh | bash
```

To also start PowerDock at login, end the line with `| bash -s -- --autostart`. To only see which packages it needs, end it with `| bash -s -- --print-deps`.

**NixOS.** With flakes enabled:

```sh
nix profile install github:Haseeb3011/powerdock
```

or add the flake to your configuration and put `inputs.powerdock.packages.${pkgs.system}.default` in `environment.systemPackages`. Use a nixpkgs close to the one your Plasma comes from (`inputs.powerdock.inputs.nixpkgs.follows = "nixpkgs"`).

**As a package (Arch and relatives).** Pacman then knows about it and can remove it cleanly. (It is built from the recipe in this repository; it is not on the AUR, which is not taking new accounts.)

```sh
git clone https://github.com/Haseeb3011/powerdock.git
cd powerdock/packaging/aur
makepkg -si
```

Then open **PowerDock**, and tick **Start PowerDock when I log in** in its settings. To update, run `git pull` and `makepkg -si` again.

**From a clone.** Install the packages (`./get.sh --print-deps` lists them), then `./install.sh --autostart` installs what you have checked out into `~/.local`.

Use either a package or `~/.local`, not both: the copy in `~/.local` takes priority over the packaged one.

**PowerDock takes the Super key** from Plasma's application launcher while it is set to. Untick **Open it with the Super key** in the settings to give it back.

## Uninstall

One command, however you installed it (on NixOS too, to give the Super key back):

```sh
curl -fsSL https://raw.githubusercontent.com/Haseeb3011/powerdock/main/uninstall.sh | bash
```

From a clone, `./uninstall.sh` does the same. It quits PowerDock, gives the Super key back to whatever had it, removes the login entry, and deletes what was installed into `~/.local`. Your settings are kept; add `--purge` (`| bash -s -- --purge`) to delete them too.

If you installed a package, remove it with your package manager afterwards (`sudo pacman -R powerdock`, `nix profile remove powerdock`). Run the script **before** that, so PowerDock can still give the Super key back.

## Using it

- **Settings:** right-click any icon → **Dock Settings…**, or open **PowerDock** from KRunner or your app launcher.
- **Open apps:** press the **Super** key or click the launcher button, then type.
- **Favorites:** right-click an app to add it. In the compact panel, drag one tile onto another to make a folder.
- **Pin an app:** right-click it → **Keep in Dock**, or drop it onto the dock.
- **Remove a pin:** drag it off the dock, or untick **Keep in Dock**.

## Documentation

| Document | Contents |
|---|---|
| [docs/MAINTAINING.md](docs/MAINTAINING.md) | Start here to change something: which files, how much to check, known traps |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | How PowerDock works: components, data flow, coordinates, rendering, every file |
| [docs/DECISIONS.md](docs/DECISIONS.md) | Every design decision, with context, alternatives and consequences |
| [docs/BUGS.md](docs/BUGS.md) | Every bug found so far: symptom, cause, fix, status |
| [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) | Setting up, building, debugging, testing tools, conventions |
| [docs/TESTING.md](docs/TESTING.md) | Automated tests and the manual test checklist with results |
| [docs/CONFIGURATION.md](docs/CONFIGURATION.md) | Every setting in `~/.config/powerdockrc` |
| [docs/ROADMAP.md](docs/ROADMAP.md) | Phases done, open questions, what comes next |
| [docs/proposals/](docs/proposals/) | Ideas and designs, such as the [feature review](docs/proposals/feature-review-2026-12.md) waiting for a decision |
| [docs/DEVLOG.md](docs/DEVLOG.md) | A dated journal of the work, step by step |

## Contributing

Bug reports and patches are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

GPL-2.0-or-later (see [LICENSES/](LICENSES/)), because PowerDock links Plasma's GPL `libtaskmanager`.
