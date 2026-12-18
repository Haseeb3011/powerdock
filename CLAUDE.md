# PowerDock

A macOS-style dock for KDE Plasma 6 (Qt 6/QML + C++, Wayland layer-shell).

## Start here

For any change, read [docs/MAINTAINING.md](docs/MAINTAINING.md): it maps each feature to its files and documentation section, and says how much to check. Read only those. Don't read the long documents (`DECISIONS`, `BUGS`, `TESTING`, `DEVLOG`) from top to bottom; `grep` their headings.

## Commands

- `./run.sh` builds and restarts the dock (logs to stderr). It replaces the owner's running dock.
- `./install.sh` updates the installed copy in ~/.local
- `ctest --test-dir build --output-on-failure` runs the tests
- `scripts/nest/nest build|start|input|js|film|shot|log|stop` drives and films the dock in a test desktop, without touching the owner's (docs/DEVELOPMENT.md §6). Never `pkill` apps from it.

## Documentation is part of every change

The owner asked for very detailed documentation of everything done and decided:

- decision → new ADR in docs/DECISIONS.md
- bug found (even before running) → entry in docs/BUGS.md (symptom, cause, fix, status)
- work session → entry in docs/DEVLOG.md
- behaviour or structure change → docs/ARCHITECTURE.md
- test result → docs/TESTING.md
- new setting → docs/CONFIGURATION.md

Templates are in MAINTAINING.md §6. Don't record something as verified unless it was actually observed.

## Rules

- Show visual changes to the owner (screenshot or Claude artifact) and keep new visual features off until they approve them. Approval covers only what was clearly approved.
- Keep PowerDock natively themed: Plasma Style assets and colours, no custom skin, no effects outside Plasma's theming.
- Don't modify the owner's Plasma panels or config without asking first.
- Keep TasksModel use within Dock.qml, DockItem.qml and dockmenus.cpp.
- Push, install and release only when asked. The repository is public: no personal paths, names or addresses in files or screenshots.

## Traps that cost the most (all in MAINTAINING.md §5)

- TasksModel gives an app a new row when it starts, opens a window and quits.
- At instant animation speed `Kirigami.Units.longDuration` is 1, not 0.
- Disabled items draw icons grey; block input with a cover instead.
- Blur can't fade and lags or leads if sent at the wrong point in the frame.
- Film animations opening **and** closing; still screenshots hide most faults.
- Memory and idle CPU matter as much as looks: nothing runs at rest, things are built when used and let go when idle (`nest mem`, `nest cpu`).
