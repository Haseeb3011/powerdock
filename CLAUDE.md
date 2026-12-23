# PowerDock

A macOS-style dock for KDE Plasma 6 (Qt 6/QML + C++, Wayland layer-shell). Public on GitHub; current release v0.4.0. What each release brought, what waits for the next and what is planned: [docs/ROADMAP.md](docs/ROADMAP.md).

## Start here

For any change, read [docs/MAINTAINING.md](docs/MAINTAINING.md): it maps each feature to its files and documentation section, says how much to check, and has the record templates (§6). Read only what it points to. Never read the records (`DECISIONS`, `BUGS`, `TEST-RESULTS`, `DEVLOG`) from top to bottom; `grep` their headings.

## Commands

- `scripts/nest/nest build|start|input|js|film|shot|log|mem|cpu|stop` drives, films and measures the dock in a test desktop, without touching the owner's (docs/DEVELOPMENT.md §6). Never `pkill` apps from it.
- `ctest --test-dir build --output-on-failure` runs the tests (`cmake --build build` first)
- `./run.sh` builds and restarts the dock (logs to stderr). It **replaces the owner's running dock**.
- `./install.sh` updates the installed copy in ~/.local. Only when asked. It stops the running dock whatever its `HOME`: to try it or `get.sh`, run them inside the test desktop.
- `scripts/test-old-kde.sh` and `scripts/test-distros.sh [name…]` build, test and start it in containers (Docker, several GB)

## Rules

- Ask before every push, install on the owner's PC, and release (docs/DEVELOPMENT.md §10). Approval for one doesn't cover the next. Commit when asked.
- Before a commit, scan the staged diff (`git diff --cached`) for the owner's username, email, home paths and temporary paths; none may appear. The repository is public: the same goes for screenshots. Commit messages carry no attribution lines.
- Show visual changes to the owner (screenshot or Claude artifact) and keep new visual features off until they approve them. Approval covers only what was clearly approved.
- Keep PowerDock natively themed: Plasma Style assets and colours, no custom skin, no effects outside Plasma's theming.
- Don't modify the owner's Plasma panels or config without asking first.
- Keep TasksModel use within Dock.qml, DockItem.qml and dockmenus.cpp.
- A fault only the owner sees may come from their theme or effects (a Kvantum theme draws double borders on every native menu, ADR-069): compare with a plain Qt program before changing the code.
- The AUR package is on hold (AUR registration is closed): don't prepare or upload one unless the owner says so.

## Documentation is part of every change

The owner asked for very detailed documentation of everything done and decided:

- decision → new ADR in docs/DECISIONS.md, and a row in its index
- bug found (even before running) → entry in docs/BUGS.md (symptom, cause, fix, status), and a row in its index
- work session → entry in docs/DEVLOG.md
- behaviour or structure change → docs/ARCHITECTURE.md
- test result → docs/TEST-RESULTS.md, and the table in docs/TESTING.md
- new setting → docs/CONFIGURATION.md

Don't record something as verified unless it was actually observed.

## Traps that cost the most (all in MAINTAINING.md §5)

- TasksModel gives an app a new row when it starts, opens a window and quits.
- At instant animation speed `Kirigami.Units.longDuration` is 1, not 0.
- Disabled items draw icons grey; block input with a cover instead.
- Inside a `Loader`, `item`, `source`, `status` and `progress` are the loader's own.
- Blur can't fade and lags or leads if sent at the wrong point in the frame.
- Environment variables set in the dock are inherited by every app started from it.
- Film animations opening **and** closing; still screenshots hide most faults.
- Memory and idle CPU matter as much as looks: nothing runs at rest, things are built when used and let go when idle.
