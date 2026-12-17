# PowerDock

A macOS-style dock for KDE Plasma 6 (Qt 6/QML + C++, Wayland layer-shell). Start with README.md and docs/ARCHITECTURE.md.

## Commands

- `./run.sh` builds and restarts the dock (logs to stderr)
- `./install.sh` updates the installed copy in ~/.local
- `ctest --test-dir build --output-on-failure` runs the tests

## Documentation is part of every change

The owner asked for very detailed documentation of everything done and decided:

- decision → new ADR in docs/DECISIONS.md
- bug found (even before running) → entry in docs/BUGS.md (symptom, cause, fix, status)
- work session → entry in docs/DEVLOG.md
- behaviour or structure change → docs/ARCHITECTURE.md
- test result → docs/TESTING.md
- new setting → docs/CONFIGURATION.md

Don't record something as verified unless it was actually observed.

## Rules

- Show visual changes to the owner (screenshot or Claude artifact) and keep new visual features off until they approve them. Approval covers only what was clearly approved.

- Keep PowerDock natively themed: Plasma Style assets and colours, no custom skin.
- Don't modify the owner's Plasma panels or config without asking first.
- Keep TasksModel use within Dock.qml, DockItem.qml and dockmenus.cpp.
