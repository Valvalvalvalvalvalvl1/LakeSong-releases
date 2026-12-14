# LakeSong GitHub naming standard

Audit date: 2026-12-14. Nothing in this document renames a published
tag, release, or asset retroactively.

## Releases and tags

- Tag format: `vYYYY.MM.DD.N` (example: `v2026.12.14.5`), where `N`
  increments for multiple releases on one date. This is a four-part
  calendar version, not strict Semantic Versioning (which has three
  parts), so GitHub's automatic "latest" label by semantic version
  must not be relied on: every release is manually marked **Latest**
  when published. The installed updater downloads from
  `releases/latest/download/...`, so the manual Latest selection is
  part of the release procedure.
- Release title format: `LakeSong vYYYY.MM.DD.N`
  (example: `LakeSong v2026.12.14.5`), matching the tag exactly.
- Release notes state changes, test evidence, and unverified areas.
- Each release asset stays far under GitHub's 2 GiB per-asset limit;
  asset count stays far under the 1000-asset limit.

## Stable release asset names (updater contract)

These names must not change without updating the updater, manifest,
and this document together, and keeping the installed updater working
or documenting an explicit one-time migration:

- `LakeSong.exe` — Windows game executable.
- `LakeSong-Windows.zip` — exe + updater `.bat`/`.ps1`, one folder level.
- `LakeSong-source.zip` — source archive, no exe/saves/settings/profiles.
- `lakesong-version.json` — updater manifest (version, date, file,
  size, SHA-256). The `version` field matches the release tag.
- `LakeSong-Updater.zip`, `LakeSong-Updater.bat`,
  `LakeSong-Updater.ps1` — updater package and scripts.
- `SHA256SUMS.txt` — SHA-256 checksums for the release assets above
  (added in v2026.12.14.5; plain text, one `hash  filename` per line).

Versioned archive names (for example `LakeSong-v2026.12.14.5.zip`)
must not replace the stable names above; they may only be added as
extra assets, because installed updaters fetch the stable names from
the latest release.

## Repository files

- Godot script/scene paths: lowercase `snake_case`
  (`scripts/menus/menu_system.gd`, `scenes/menus/help_panel.tscn`).
- Godot node names: `PascalCase` (`MenuSystem`, `HelpPanel`, `Lake`).
- Documentation: `README.md`, `TEST_REPORT.md`, `docs/*.md`
  (lowercase snake/kebab case under `docs/`).
- No spaces in file or folder names, no Windows reserved names
  (`CON`, `PRN`, `AUX`, `NUL`, `COM1`-`COM9`, `LPT1`-`LPT9`), and no
  paths that differ only by case. Paths are case-sensitive on GitHub
  and Linux even though Windows is not.
- Audit result 2026-12-14: no spaces, reserved names, case collisions,
  or non-snake_case Godot paths found. Root `main.tscn` moved to
  `scenes/main.tscn` so every scene lives under `scenes/`;
  `project.godot` main-scene path updated to match.
