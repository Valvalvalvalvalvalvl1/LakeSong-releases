# LakeSong GitHub naming standard

Audit date: 2026-12-14. Nothing in this document renames a published
tag, release, or asset retroactively.

## Releases and tags

LakeSong uses [Semantic Versioning 2.0.0](https://semver.org/)
from the next release after `v2026.12.14.7`. Past calendar-version
releases are not renamed, retagged, or modified. For SemVer
precedence, `v2026.12.14.7` is the `0.7.0` initial-development
baseline (mapping only; its published tag remains unchanged).

- Tag format: `vMAJOR.MINOR.PATCH` (example: `v0.7.1`), with
  optional SemVer pre-release/build metadata only when needed.
- Release title format: `LakeSong vMAJOR.MINOR.PATCH`
  (example: `LakeSong v0.7.1`), matching the tag exactly.
- Initial development remains `0.y.z`: backward-compatible bug
  fixes increment PATCH (`0.7.0` baseline -> `0.7.1`); new
  backward-compatible functionality increments MINOR and resets
  PATCH (`0.7.x` -> `0.8.0`).
- `1.0.0` defines the stable public game/API contract. After
  `1.0.0`, incompatible changes increment MAJOR and reset MINOR
  and PATCH; backward-compatible functionality increments MINOR;
  backward-compatible bug fixes increment PATCH.
- Released version contents must not be modified. Corrections are
  released as a new SemVer version.
- Every release is still manually marked **Latest** when published,
  because the installed updater downloads from
  `releases/latest/download/...`.
- Extra release information goes in the optional description,
  including changes, test evidence, and unverified areas.
- Changes are implemented on a new branch, tested (including
  memory-leak checks), merged to `main` after partner-conflict
  checks, and tagged from `main`.
- Each release asset stays far under GitHub's 2 GiB per-asset limit;
  asset count stays far under the 1000-asset limit.

### SemVer FAQ application

Reviewed https://semver.org/ specification, FAQ, BNF grammar,
precedence rules, and regex guidance on 2026-12-14. Older SemVer
specification pages are historical and superseded by 2.0.0.

- Declared public API/contract for LakeSong: save/settings/keybind
  profile formats, LAN/network protocol and PIN joining behavior,
  updater manifest fields and stable asset names, documented
  keyboard/accessibility behavior, and documented game rules.
  Incompatible changes to that contract require the SemVer major
  rule after `1.0.0`; during `0.y.z`, anything may change, but
  breaking changes must still be stated in the optional description.
- `v` is a tag prefix, not part of the semantic version: tag
  `v0.7.1` carries semantic version `0.7.1`. Manifest `version`
  matches the tag for updater clarity.
- No leading zeroes. Pre-release identifiers use ASCII
  alphanumerics/hyphens, are never empty, and numeric identifiers
  have no leading zeroes. Build metadata is ignored for precedence
  and must not be used to distinguish otherwise equal releases.
- Validate new version strings with the SemVer regex from
  https://semver.org/ before tagging. Keep version strings short.
- Deprecation: document the deprecation and ship it in a minor
  release before removal in a later major release (after `1.0.0`);
  during `0.y.z`, deprecate in a minor release when practical.
- Dependency-only updates without public-contract change are
  compatible: patch when fixing a bug, minor when introducing new
  functionality.
- Accidental incompatible change in a minor/patch release: do not
  modify the released version. Document and announce the problem,
  then release a new version restoring compatibility or, when user
  impact makes reversal worse, a major version conveying the break.
- Rapid iteration stays in `0.y.z` or on a development branch for
  the next major version. Release `1.0.0` when the public contract
  is stable and users depend on it.

## Stable release asset names (updater contract)

These names must not change without updating the updater, manifest,
and this document together, and keeping the installed updater working
or documenting an explicit one-time migration:

- `LakeSong.exe` — Windows game executable.
- `LakeSong-Windows.zip` — exe + updater `.bat`/`.ps1`/`.vbs`, one folder level.
- `LakeSong-source.zip` — source archive, no exe/saves/settings/profiles.
- `lakesong-version.json` — updater manifest (version, date, file,
  size, SHA-256). The `version` field matches the release tag.
- `LakeSong-Updater.zip`, `LakeSong-Updater.bat`,
  `LakeSong-Updater.ps1`, `LakeSong-Updater.vbs` — updater package
  and scripts (`.vbs` added in v2026.12.14.6 as the preferred
  no-console launcher; stable names otherwise unchanged).
- `SHA256SUMS.txt` — SHA-256 checksums for the release assets above
  (added in v2026.12.14.5; plain text, one `hash  filename` per line).

Versioned archive names (for example `LakeSong-v0.7.1.zip`)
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
