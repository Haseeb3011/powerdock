# Contributing to PowerDock

PowerDock is young and has been used on few computers, so a bug report, or a note that something works on yours, is as useful as code.

## Reporting a bug

Please include:

- your distribution, and your Plasma, KDE Frameworks and Qt versions (`kinfo` prints all of them);
- your Plasma Style, and any third-party KWin effects (blur effects in particular);
- what you did, what you expected and what happened, with a screenshot if it is visual;
- the log: `journalctl --user -t powerdock -b`; for an update that failed, also `~/.local/state/powerdock/update.log`.

Check the log and screenshots for window titles, file names or anything else you don't want to publish.

Reports from distributions other than CachyOS are especially useful: elsewhere PowerDock has only been built and started in containers, never used on a desktop.

Much has only been tried in a test desktop, not on real hardware. [docs/TESTING.md](docs/TESTING.md) lists what still needs a try; any item on it is a good first contribution. [Known faults](docs/BUGS.md#still-open-or-not-powerdocks-to-fix) are listed too.

## Changing code

1. Set up as described in [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md). `./run.sh` builds PowerDock and replaces the running dock with it.
2. For a large change or a new feature, open an issue first so we can agree on the approach.
3. Keep PowerDock natively themed: Plasma Style assets and colours, no custom skin.
4. Run `ctest --test-dir build --output-on-failure`. To drive or film the dock without touching your own desktop, use `scripts/nest` ([docs/DEVELOPMENT.md](docs/DEVELOPMENT.md#6-the-test-desktop-scriptsnest)).
5. Follow the [code conventions](docs/DEVELOPMENT.md#7-code-conventions) and update the documents the change affects ([documentation rules](docs/DEVELOPMENT.md#9-documentation-rules)).
6. For a visual change, attach a before and after screenshot to the pull request.

## Licence

PowerDock is GPL-2.0-or-later. By contributing you agree that your contribution is released under the same licence. New source files start with an `SPDX-License-Identifier: GPL-2.0-or-later` line.
