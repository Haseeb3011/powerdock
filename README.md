# PowerDock

A macOS-style dock for **KDE Plasma 6** that still looks like part of Plasma.

It adds what Plasma's panels lack, such as icons that zoom under the pointer, and draws everything with your own Plasma Style, colours, icons, blur and animation speed.

![PowerDock on the MacTahoe-Dark Plasma Style](docs/images/dock.png)

> **Status:** v0.4.0, an early release. It has only been used on a real desktop on CachyOS with Plasma 6.8 and one monitor. [What has and hasn't been tested](docs/TESTING.md)

## Features

- **Zoom and motion:** icons grow smoothly under the pointer and stay sharp. Apps bounce while they open or want attention.
- **Apps and windows:** pinned and running apps, a dot for each open window, unread badges and download progress. Each app's recent files are in its right-click menu, and recently closed apps can stay on the dock.
- **Window previews:** live pictures of an app's windows, with music controls, a seek bar and a mute button for apps that play sound.
- **Drag and drop:** reorder icons, drag one off to unpin it, drop files on an app to open them or on the Trash to delete them.
- **App launcher:** a compact panel or a full-screen grid, on the dock and the **Super** key. It has your KDE favorites, folders and KRunner's search, and shows all apps as a list or as category boxes.
- **Where you want it:** bottom, left or right. It works alongside Plasma's panels, and shrinks its icons when there are too many to fit.
- **Out of the way:** always visible, auto-hide, or dodge windows, with your own show and hide delays.
- **Several screens:** a dock on each, or only on the ones you choose, each with its own icon size and hiding.
- **Light:** nothing runs while the dock is idle, and the launcher gives its memory back after use.

## Install

You need **KDE Plasma 6 on Wayland**. This builds the newest release for your system and installs it into `~/.local`. If packages are missing, it shows the command and asks before installing them. Run it again to update, and after a major Plasma upgrade.

```sh
curl -fsSL https://raw.githubusercontent.com/Haseeb3011/powerdock/main/get.sh | bash
```

On NixOS: `nix profile install github:Haseeb3011/powerdock`

| Works with | Not supported |
|---|---|
| Arch and relatives, Fedora KDE, openSUSE Tumbleweed, Kubuntu 26.04+, Debian 13+, KDE neon, Alpine edge, Void, NixOS | Plasma 5 (Ubuntu 24.04, Debian 12), X11, SteamOS |

Apart from Arch (CachyOS), these have been built and started in containers, not used on a desktop: [reports are welcome](CONTRIBUTING.md). The Arch package, image-based systems such as Bazzite, and other details are in the [installation guide](docs/INSTALL.md).

## Using it

- **First start:** the command above starts it; with Nix or the Arch package, open **PowerDock** from your applications. Your Plasma panels can stay, and the dock makes room for one on the same edge. Remove your bottom panel if you only want the dock.
- **Settings:** right-click the dock → **Dock Settings…**. Turn on **Start at login** there. [Every setting](docs/CONFIGURATION.md)
- **Update:** **Dock Settings…** → **General** → **Check for Updates**. PowerDock also looks once a day and tells you. [How it works](docs/INSTALL.md#updating)
- **Pin an app:** right-click it → **Keep in Dock**.
- **Super key:** PowerDock takes it from Plasma's launcher, and Super+1 to 9 from Plasma's task manager. Turn off **Open with the Super key** (Launcher page) or **Super+1 to 9 open the first nine apps** (Apps page) to give them back.

## Known issues

- **Gwenview appears as "Gwenview Importer"**, and a pinned Gwenview gets a second icon when you open it. This comes from Plasma 6.8 itself (seen on 6.8.4), so Plasma's own task manager does the same. Plasma's development version has changed the code responsible. Until that reaches you, these commands hide the cause for your user only; then log out and back in:

  ```sh
  mkdir -p ~/.local/share/applications
  sed '/^StartupWMClass=/d' /usr/share/applications/org.kde.gwenview_importer.desktop > ~/.local/share/applications/org.kde.gwenview_importer.desktop
  kbuildsycoca6
  ```

  To undo it, delete `~/.local/share/applications/org.kde.gwenview_importer.desktop`.

## Uninstall

This also gives the Super key and Super+1 to 9 back. Your settings are kept.

```sh
curl -fsSL https://raw.githubusercontent.com/Haseeb3011/powerdock/main/uninstall.sh | bash
```

If you installed it as a package or with Nix, run this first and then remove the package.

## Contributing

Bug reports and patches are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md). The [docs folder](docs/README.md) covers how it works, every setting, and the reasons behind each decision.

## License

[GPL-2.0-or-later](LICENSE)
