# LakeSong

Temporary working title. A small two-player voxel clearing survival slice for
blind and visual players together, built in Godot 4. Built-in speech only
(no screen-reader dependency). LAN play with PIN joining: one instance
per computer on the same network. Manual address joining remains as a
fallback; playing apart may require port forwarding or a VPN.

**Roadmap: [LakeSong roadmap — planned changes, requirements, and phases](docs/roadmap-after-accessibility-multiplayer.md)**

## Honest status (2026-12-15)

- Code parses, headless self-test passes 378/378, leak test (`-- --leaktest`) shows flat object/node/orphan counts after warmup, two-process direct-connection
  test passes on localhost, screenshots rendered. Evidence: TEST_REPORT.md.
- Windows .exe exported 2026-12-15: `LakeSong.exe`, single file with
  embedded PCK, 109859600 bytes, PE32+ x86-64 GUI executable, built with
  the standard (non-mono) Godot 4.7.2 editor and official export templates;
  the project is GDScript-only, so no .NET runtime is needed. SHA-256
  4ccc78c219ba1bfcc99ad6ec5864f532dd97eedd2944680cc20f26dba83e496b.
  This is v0.9.5 Build 16, repairing the v0.9.4 fresh-folder startup
  freeze by isolating Windows speech in a bounded helper process.
  Windows evidence 2026-12-15: v0.9.5 Build 16 works on the user's
  Windows machine.
- Not yet tested: partner playtesting/blind playability, AccessKit with
  NVDA/JAWS/Narrator, in-person LAN joining, and joining from separate
  networks. Backup pruning to the saved retention was verified on
  Windows on 2026-12-14.
- Collision: the player is a cylinder against solid footprints (rocks,
  trunks, bushes, campfire, placed blocks, steep terrain). Low rocks and
  placed blocks can be stepped/jumped onto; other solids block and slide.
  Any overlap from a save load, placed block, or sync is moved clear
  automatically to the nearest free space, spoken once.
- Crash log: recent action names only (no chat text, PIN, or addresses)
  are kept in the user folder as `lakesong_crash_log.txt`, flushed on
  gather/state changes, with a clean-exit marker for the next launch.
- Visual comfort is an acceptance criterion. Screenshots in `screenshots/`
  await user review; visual discomfort counts as a failed gate.

## The slice

One clearing, one evening: camp, forest edge, stone outcrop, lake. Gather
dry grass, firewood, stone, puffball mushrooms, and berries. Shared
inventory. Vintage Story-style cooking: build a campfire from dry grass and
two firewood, light it with a firestarter or torch, place the pot from camp
(clay sculpting comes later), add two puffball mushrooms and lake water
in any order, cook for 60 seconds (procedural boiling sound at the campfire
bubbles slowly at first and gradually faster as the soup nears done, stopping
on completion or cancellation; one halfway spoken progress note, then a ready
announcement), eat servings. Sound volume controls the boiling loop; Speech
Off and Stop current speech (K) do not silence it. Faced-object speech announces once per
target change, never on timers or state refresh.
Water routes: fill the pot directly at the lake before placing it, or fill
the jug (camp item; replacement craftable in inventory for two stone) at
the lake and pour it into a pot already on the campfire. The campfire menu
always offers Empty pot and Remove pot recovery options, so a dry pot on
the fire cannot softlock the game. Place and remove
crafted blocks. Accessible text chat. Host save with quit/rejoin/continue.

Excluded until the partner completes the full route: procedural terrain,
biomes, seasons, farming, knapping, clayforming, smithing, chiseling,
clothing, armor, races, classes, magic, dragons, Mod Maker.

## Controls

- W A S D: move. Q / E or Left / Right arrows: turn. Up / Down: look.
- Space: jump. F: interact / gather / open campfire menu.
- R: place selected block. X: remove placed block. V: change selected block.
- N or Tab: sonar scan (spoken, partner always named first). C: camp
  direction. P: partner direction. G: GPS panel. M: spoken map.
- J: announcement log (selectable entries, newest first, capped at 50 with
  rotation, consecutive repeats recorded once; menu speech is included).
  L: repeat last announcement. K: stop current speech (temporary;
  the next announcement still speaks).
- B: partner beacon on/off. I: shared inventory and crafting (firestarter,
  torch, jug, wooden blocks, stone block, with have/need counts and spoken
  refusals). T: status readout.
- Custom keybinds: Options, Keybind settings. All 26 gameplay/UI
  actions can be rebound by selecting the action and pressing a key;
  Escape cancels capture. Escape, Enter, Space, and Tab are reserved
  menu keys and cannot be assigned to another action (Space/Enter can
  be assigned back to Jump/Chat). Assigning a key already in use swaps
  the two actions, so no action is ever unbound. Arrow keys navigate
  menus; in game they perform their assigned action. Left/Right also
  turn in game and Tab also scans. Current bindings persist in the
  settings file. "Save keybind settings." saves named profiles on the
  device (user folder, lakesong_keybind_profiles.json); profiles can
  be loaded, overwritten, and deleted in Keybind settings. Resetting
  defaults does not delete saved profiles. Help text and key-labelled
  buttons always show current bindings. No typical blind-gaming preset
  is included yet.
- Enter: chat in game (default; rebindable), activate selected menu item, submit text field.
  Escape: only closes the open menu one level; in game with no menu open,
  Escape opens the pause menu (Resume, Options, Save game, Save and exit
  to menu); at the main menu, Escape does nothing. H: only toggles the
  help panel (types H in text fields), returning to the prior panel/entry.
  Help entries are selectable, spoken one at a time.
- Menus: arrow keys move one step at a time, Enter selects. Only the
  selected item is spoken, on keyboard focus and on mouse hover/selection.
  Panels scroll when content exceeds the window height, and focus stays on
  the same entry after inventory/campfire panels rebuild. Rapid Enter
  cannot deselect a menu or chain into the next entry: panel transitions
  and rebuilds carry a short activation lock. If menu focus is ever lost,
  pressing any key (arrows, Tab, Enter, Escape, H, or another key)
  restores it to the intended entry immediately; no mouse click is needed.
  Check for Updates and version link: bottom right of the main
  menu shows "Check for Updates." above "Version 0.9.3 · Build 14."
  Down arrow from Exit game reaches Check for Updates, then the
  version link; Up arrow returns through both, Tab and Shift+Tab
  include both in
  logical order, visible focus and selected-item speech apply, and
  Enter, Space, or mouse opens "What's new in this update."
  Escape or Close returns focus to the version link. What's new
  also has a keyboard-focusable "Open all changes since last update
  (text document)." link. It writes and opens a plain-text document
  in the user folder listing Added/Improved/Removed/Fixed/Restored
  changes grouped by version since the previous version recorded on
  this device; skipped versions are included, unknown previous
  version shows the full changelog for all versions, and same version states
  no new additions and lists current changes for reference.
  Check for Updates installs or repairs the embedded updater
  beside LakeSong.exe, verifies it, launches LakeSong-Updater.vbs,
  announces checking, and exits cleanly so the updater can replace
  the executable. If repair or launch fails, the game stays open,
  announces the specific failure, returns focus to the button, and
  logs details in lakesong-updater-install.log.
  The bottom announcement is plain shadow text at the earlier
  bottom-left placement, with no large dark backing bar; it wraps,
  grows upward when needed, hides under non-main menu panels, and
  stays clear of the version link.
  Buttons that duplicate a key state it: Help (H), Cancel Join (Escape),
  Resume (Escape), Close help (H or Escape), Stop current speech (K).
  Documented duplicate key pairs only: Q/Left and E/Right turn, N/Tab
  sonar (Tab also moves menu selection), Enter/Space activate.

## Multiplayer

One instance per computer; do not run two instances on one computer.
Host chooses New Game. (loads the host save if one exists, otherwise starts
fresh). The host binds all network interfaces on TCP port 47770
(LAN-accessible, not localhost-only), broadcasts a LAN discovery
announcement on UDP port 47771 once per second until the partner joins,
and speaks/logs the host LAN address, port, and a 6-digit LAN PIN
(digit by digit; status key T repeats them). Partner chooses Join Game.,
enters the PIN, and chooses Join with PIN.; the game searches discovery,
matches the PIN, and connects to the discovered host. The host also
validates the PIN before admitting the partner, so a wrong PIN is
rejected. Cancel Join. or Escape cancels searching or connecting at any
point and returns to the main menu focused on Join Game.
Manual fallback: Join by Address. with host LAN address, port, and PIN,
for networks where discovery broadcast is blocked.
Firewall: allow LakeSong.exe on private networks (UDP 47771 discovery,
TCP 47770 game). Transport is WebSocket (TCP). Shared state is
host-authoritative: inventory, campfire, gathered nodes, placed blocks,
chat, partner position.

## Settings

Speech: On. / Speech: Off. persistent toggle (Off stops current speech,
clears the queue, and blocks all built-in speech until turned On;
announcement log and HUD text still record visually), speech rate
and volume, test speech, Stop current speech (K). temporary interrupt.
The Speech Voice button was removed in v0.8.2 because selecting it
froze the game and jumped memory use by a reported 5-20%; built-in
speech remains and uses the default system voice with no voice-list
enumeration or selection. Old speech-voice settings are removed
from the settings file when settings load/save,
sound volume, announcement amount, brightness, saturation, field of view,
camera motion (off by default), reset saved game. Settings persist
between launches.

## Files

- `scripts/main.gd` — main scene node: world, speech, multiplayer,
  save/load, input routing. Existing menus/assets largely still live
  here (monolith); new/changed menus, assets, and related scripts use
  separate Godot nodes moving forward.
- `scripts/core.gd` — pure logic: shared inventory, campfire state machine.
- `scripts/audio.gd` — procedural sound effects synthesized in code.
- `scripts/settings/keybind_settings.gd` — KeybindSettings node:
  binding data, reserved-key/conflict rules, persistence, profiles.
- `scenes/menus/keybind_settings_panel.tscn` +
  `scripts/menus/keybind_settings_panel.gd` — KeybindSettingsPanel
  menu node/scene: action list, key capture, profile controls.
  Main only instantiates/connects it, routes visibility/capture keys,
  and queries bindings.
- `backups/` — named dated stage backups. `screenshots/` — rendered views.
- No external assets. No generated media.

## v2026.12.14.2 (2026-12-14)

- Exit leak fixed: quitting no longer leaks 2 ObjectDB instances
  (AudioStreamPlaybackWAV + AudioStreamWAV). All exit routes stop
  audio and release stream references before quit.
- Updater: success closes cleanly with no "Press any key" pause;
  pause only on failure or -CheckOnly. Game console output goes to
  lakesong-launch.log / lakesong-launch-error.log beside the exe
  instead of interleaving with updater text.
- LakeSong-Windows.zip contains LakeSong.exe, LakeSong-Updater.bat,
  and LakeSong-Updater.ps1 in one folder level. Extract all three
  together and run LakeSong-Updater.bat.

## v2026.12.14.3 (2026-12-14)

- Updater-only release; LakeSong.exe is unchanged from
  v2026.12.14.2 (same size and SHA-256).
- No blue PowerShell "Writing web request" progress bars: progress
  output is suppressed and the updater prints clear text lines.
- Updater self-update: each run (except -CheckOnly) downloads the
  latest LakeSong-Updater.zip, stages its .bat/.ps1 as .new files
  after verifying they exist, are nonempty, and look like the
  LakeSong updater, and the .bat swaps them in after the script
  exits. A self-update failure leaves the current updater files
  untouched and the game update still proceeds.
- One-time manual step: updater versions before v2026.12.14.3
  cannot self-update. Extract LakeSong-Updater.bat and
  LakeSong-Updater.ps1 from the v2026.12.14.3 LakeSong-Windows.zip
  (or LakeSong-Updater.zip) over the old updater files once; from
  then on the updater keeps itself current automatically.

## v2026.12.14.4 (2026-12-14)

- Custom keybinds for all 26 actions: Options, "Keybind settings."
  Select an action, press a new key; Escape cancels capture.
  Assigning a key already in use swaps the two bindings, so no
  action is left unbound. Reserved keys cannot be taken over:
  Escape (menu close / Save and Exit pause menu), Enter (menu
  activation; assignable back to Chat), Space (menu activation;
  assignable back to Jump), and Tab (menu navigation, fixed sonar
  alternate). Refusals are announced with the reason.
- "Save keybind settings." saves named keybind profiles on the
  device. Profiles can be loaded, overwritten, and deleted;
  "Reset keybinds to defaults." restores defaults without deleting
  saved profiles. Current bindings persist between launches.
  Profiles stay on the device and are never uploaded.
- Separate Godot nodes for clarity, moving forward: KeybindSettings
  node (`scripts/settings/keybind_settings.gd`) owns binding data,
  reserved-key/conflict rules, persistence, and profiles;
  KeybindSettingsPanel scene
  (`scenes/menus/keybind_settings_panel.tscn`,
  `scripts/menus/keybind_settings_panel.gd`) owns the menu, key
  capture, and profile controls. Main only instantiates/connects
  them, routes visibility/capture keys, and queries bindings.
- Test evidence: self-test 222 passed, 0 failed; leak test exit 0,
  orphans 0, flat counts including 60 keybind panel rebuild cycles;
  localhost direct-connection MP pass; Windows export exit 0.
  LakeSong.exe: 109,608,176 bytes, SHA-256
  6218fda02781c85cc728a519cc4499b7c9c83af651b5f7d081382e52616d4a25.
  Full evidence: TEST_REPORT.md.
- Unverified: Windows .exe run, built-in speech audibility and
  keybind capture on Windows, partner playtest/blind playability,
  in-person LAN joining. Space test version does not yet have
  custom keybinds (parity gap).

## v2026.12.14.5 (2026-12-14)

- Careful monolith refactor, no behavior/feature changes. The
  4,545-line `scripts/main.gd` is now a 425-line coordinator (shared
  state, startup, crash log, keybind routing, engine callbacks).
  Separate Godot nodes/scripts own the rest:
  - `MenuSystem` (`scripts/menus/menu_system.gd`): every menu panel,
    focus guard, help/GPS/log/inventory/campfire panels. Each menu
    is its own scene/node/script under `scenes/menus/` and
    `scripts/menus/` (main menu, join, options, pause, campfire,
    inventory, chat, help, GPS, announcement log, keybind settings).
  - `WorldSystem` (`scripts/world/world_system.gd`): terrain data,
    collision, rendering. Asset nodes carry their own scripts under
    `scripts/world/assets/` (tree, rock, dry grass, puffball, berry
    bush, pot, jug, firestarter, torch, campfire, partner, lake,
    terrain, placed block, player camera, sun, world environment).
  - `SpeechSystem`, `NetworkSystem`, `InputSystem`
    (`scripts/systems/`): settings/speech/announcements; LAN
    discovery, PIN auth, host-authoritative actions, chat, save/load;
    keyboard dispatch, movement, camera, sonar/status speech.
  - `KeybindSettings` (`scripts/settings/`) and
    `KeybindSettingsPanel` (`scenes/menus/`, `scripts/menus/`)
    unchanged from v2026.12.14.4. `TestRunner`
    (`scripts/tests/test_runner.gd`) owns self-test/leak/screenshots.
  - Root scene moved to `scenes/main.tscn`.
- GitHub naming audit and standard: `docs/github-naming.md`. Tags
  stay `vYYYY.MM.DD.N`, titles `LakeSong vYYYY.MM.DD.N`, releases are
  manually marked Latest (four-part calendar version is not strict
  Semantic Versioning), and stable asset names (`LakeSong.exe`,
  `LakeSong-Windows.zip`, `LakeSong-source.zip`,
  `lakesong-version.json`, `LakeSong-Updater.*`) are the updater
  contract and do not change. `SHA256SUMS.txt` added as a release
  asset. No published tag/release/asset was renamed.
- Test evidence: import exit 0, every script check exit 0, self-test
  225 passed 0 failed (222 prior + system/menu/asset node checks),
  leak test exit 0 orphans 0, localhost MP host/client pass with
  shared test PIN, Windows export exit 0. LakeSong.exe: 109,508,096
  bytes, SHA-256 145161a40b0d7ba96520186648442704970377895c90ee19a00820b8a4247427. Full evidence: TEST_REPORT.md.
- Unverified: Windows .exe run, built-in speech audibility and
  keybind capture on Windows, partner playtest/blind playability,
  in-person LAN joining. Space test version still lacks custom
  keybinds (parity gap).

## v2026.12.14.6 (2026-12-14, updater GUI + game accessibility)

- Game accessibility update plus updater GUI. LakeSong.exe is new:
  109516336 bytes, SHA-256 31f9b8fe2add385a7e7d2521ab07ee7ab461ec75587de5e022a7ee85c23cd46a.
- Princeton OIT Write Accessible Code points applied to the game
  as well as the updater:
  https://oit.princeton.edu/services/digital-accessibility/write-accessible-code
  Native Godot controls only; AccessKit name/description on every
  panel heading, button, slider (name and value), text field
  (label and instructions), toggle (state), keybind entry
  (action and key), inventory/crafting have/need counts, and
  campfire state; built-in speech speaks only the selected item
  and player-triggered readouts, never all screen text; slider
  focus and adjustment speak name and value; logical Tab order
  contained in each panel, bright visible focus outline, Escape
  returns focus to the previous panel entry, help returns to the
  prior entry; specific form errors state what failed, what to
  do, and that nothing changed; Options Text size slider
  (80-160 percent, persisted) scales UI text while panels scroll
  instead of clipping; Speech On/Off, stop-current-speech key,
  and Camera motion controls pause/stop speech and motion. No
  WCAG certification is claimed; NVDA/JAWS/Narrator and partner
  testing on Windows remain unverified.
- No cmd/PowerShell console window: double-click
  `LakeSong-Updater.vbs` (preferred launcher) and a Win98 popup
  loading window (520x300 centered, never fullscreen, maximum
  size capped; palette https://www.color-hex.com/color-palette/1054902
  #008689 teal, #ffd700 gold, #3fb0da sky, #dd6541 orange error
  accent, #8ec582 segmented green loading blocks on a sunken white
  track, teal-to-sky title gradient, kept light gray #C0C0C0
  body/status/detail areas and gray raised Cancel/title
  buttons, black Tahoma text; gold/orange accents only) shows "Checking for Updates",
  "Downloading Updates", "Updating to the most recent version",
  then "Launching LakeSong", with a segmented progress bar (marquee while
  checking/updating; percent and MB downloaded/total while
  downloading) and a "Cancel." button. Errors show an
  "Update failed" window with a "Close." button and log path;
  cancellation or failure leaves the current LakeSong.exe
  untouched. No "Press any key" pause.
- `LakeSong-Updater.bat` is retained for compatibility and starts
  the same window hidden-console; a brief cmd flash is inherent
  to .bat files. `-CheckOnly`/`-Console` still print text.
- LakeSong-Windows.zip contains LakeSong.exe,
  LakeSong-Updater.bat, LakeSong-Updater.ps1, and
  LakeSong-Updater.vbs in one folder level.
- Updater self-update now stages .bat/.ps1/.vbs and a hidden
  helper swaps them in after the updater exits. One-time manual
  step: updater versions before v2026.12.14.3 cannot self-update,
  so extract LakeSong-Updater.bat, LakeSong-Updater.ps1, and
  LakeSong-Updater.vbs from this release over the old updater
  files once, then run LakeSong-Updater.vbs; from then on the
  updater keeps itself current automatically.
- Blind accessibility, following Princeton OIT Write Accessible
  Code (https://oit.princeton.edu/services/digital-accessibility/write-accessible-code):
  native WinForms controls only (Form, Label, ProgressBar,
  Button), so screen readers get name, role, and value; status
  transitions announced once and download progress only at
  0/25/50/75/100 percent milestones, without stealing focus or
  reading all screen text repeatedly; keyboard operation with
  Tab/Shift+Tab, Enter/Space, Escape to cancel or close,
  Alt+C cancel, Alt+L close, visible focus, initial focus on
  Cancel and focus moved to Close on error/cancel; specific
  error text with log path; resizable DPI-autoscaling window
  with wrapping text for Windows text scaling. No WCAG
  certification is claimed.
- Unverified until run on Windows with the partner: GUI window
  rendering, progress/cancel behavior, updater self-update
  swap, and NVDA/JAWS/Narrator screen-reader behavior.

## Versioning

LakeSong uses [Semantic Versioning 2.0.0](https://semver.org/)
for new releases. Past calendar-version releases remain unchanged;
`v2026.12.14.7` is the `0.7.0` initial-development baseline for
precedence. Latest published patch release: `v0.9.5`, Build 16. Next feature
release: `v0.10.0`. See
`docs/github-naming.md`. Publication gate: the local candidate
.exe is tested on Windows before publication, with Task Manager
memory recorded after warm-up, after repeated Options/main-menu
cycles, and after several minutes idle. Continued growth or an
unresponsive return blocks publication. GitHub release happens
only after local evidence and the Windows candidate result pass.
For v0.9.2, v0.9.3, and v0.9.4, the Windows gate passed and
publication was authorized on 2026-12-14. For v0.9.5, the Windows
gate passed and publication was authorized on 2026-12-15. Simple
updates with no partner changes commit directly to `main`.
Version, build, and What's new entries have one source:
`scripts/systems/version_info.gd` (`VersionInfo` node).

## v2026.12.14.7 (2026-12-14, updater updates itself)

- The updater is one of the things that updates. LakeSong.exe now
  carries the current Win98 updater embedded as exact bytes
  (`scripts/systems/updater_payload.gd`, plain copies in
  `updater_payload/`). On exported Windows startup, before the
  main menu announcement completes, `UpdaterInstallerSystem`
  (`scripts/systems/updater_installer_system.gd`, separate Godot
  node) compares `LakeSong-Updater.bat`, `LakeSong-Updater.ps1`,
  and `LakeSong-Updater.vbs` beside the executable with the
  embedded payload and installs/updates any missing or different
  file. No manual extraction is needed anymore: an old
  pre-v2026.12.14.3 cmd updater only has to download the new
  LakeSong.exe once; the game installs the Win98 updater on
  launch, announces "Updater updated." once, and the next
  double-click of `LakeSong-Updater.vbs` shows the small Win98
  popup with no cmd window and no blue PowerShell progress bar.
- Safety: new bytes are staged as `<name>.new`, read back and
  SHA-256 verified, the old file is renamed to a dated
  `<name>.old-<stamp>` backup, then the staged file is renamed
  into place (never overwritten in place, so a still-running old
  cmd/PowerShell keeps reading its own renamed file). If a file
  is locked, the verified update stays staged, a hidden swap
  helper retries after the old updater exits, and the next launch
  retries as well. Failures are announced specifically, logged to
  `lakesong-updater-install.log` beside the executable, leave the
  old updater untouched where possible, and never stop the game.
  Skipped in the editor and in headless/test modes.
- Accessibility guidance remains Princeton OIT Write Accessible
  Code: https://oit.princeton.edu/services/digital-accessibility/write-accessible-code
  Palette: https://www.color-hex.com/color-palette/1054902
  (#008689, #ffd700, #3fb0da, #dd6541, #8ec582 segmented green
  loading blocks). No WCAG certification is claimed.
- Test evidence: import exit 0, script checks exit 0, self-test
  244 passed 0 failed (237 prior + 7 updater-installer checks:
  embedded payload hashes, missing install, current no-op,
  outdated install with backups, locked staged with old untouched,
  failure reported, install log written), leak test exit 0 with
  orphans 0 at every sample and flat rebuild-cycle counts,
  localhost MP host/client PASS with shared test PIN, Windows
  export exit 0 with exact updater payload bytes verified inside
  LakeSong.exe. LakeSong.exe: 109596848 bytes, SHA-256
  fd6cf34167bf902ae1b71203d5ddd5535c8865bedee2e2f4cce9b847289e8aea.
  Full evidence: TEST_REPORT.md.
- Unverified: Windows v7 launch and updater self-install beside
  the real executable, Win98 popup after self-install,
  AccessKit/NVDA/JAWS/Narrator behavior, built-in speech
  audibility, partner playtest/blind playability, in-person LAN.

## v0.8.0 (2026-12-14, Build 8, version link and What's new)

- Main menu bottom right now shows "Version 0.8.0 · Build 8." as a
  focusable link button, clear of the bottom-left announcement and
  responsive to the Options Text size content scaling.
- Keyboard acceptance route: Down arrow from Exit game reaches the
  version link; Up arrow returns to Exit game; Tab and Shift+Tab
  include the link in logical main-menu order; visible focus and
  selected-item speech apply; Enter, Space, or mouse opens
  "What's new in this update"; Escape or Close returns focus to
  the version link. Focus guard recovery returns to the intended
  link without skipping. H still only toggles help.
- What's new popup is a separate Godot scene/node/script
  (`scenes/menus/whats_new_panel.tscn`,
  `scripts/menus/whats_new_panel.gd`). Entries are selectable one
  at a time with accessible names/descriptions; opening announces
  title and version only, never the whole screen automatically.
  Entries list v0.8.0 changes only, plus Semantic Versioning
  adoption with past releases unchanged.
- Architecture: `VersionInfo`
  (`scripts/systems/version_info.gd`) is the single source for
  version, build, tag, display text, accessible text, and What's
  new entries. Updater payload is unchanged.
- Test evidence: import exit 0; script checks exit 0 for main,
  menu_system, whats_new_panel, version_info, input_system, and
  test_runner; self-test 292 passed, 0 failed, including simulated
  Down/Up, Tab/Shift+Tab, Enter, Space, mouse-signal, Escape,
  Close, H, and focus-guard routes; leak test exit 0 with orphans
  0 at every sample; localhost MP host/client PASS with shared
  test PIN; Windows export exit 0. LakeSong.exe: 109656664 bytes,
  SHA-256 c431ab38e9362b7de956280c5737acc9abef5e37506656e9a67b1537107b7f81. Full evidence: TEST_REPORT.md.
- Prepared locally only; not published by this work. Unverified:
  v0.8.0 Windows rendering, built-in speech, AccessKit with
  NVDA/JAWS/Narrator, partner playtest/blind playability,
  in-person LAN, and the final Win98 updater popup test after
  updating from v2026.12.14.7. No claim is made that the Win98
  popup final test has passed.

<!-- Made in Godot with the sauce -->

## v0.8.0 repair: in-game Options, readability, audio (2026-12-14)

- Escape in gameplay opens visible pause directly in `_input`:
  Resume, Options, Save game, Save and exit. Options opens in
  game; Escape returns to pause Options entry; Resume/Escape
  resumes. Main-menu Options still works.
- All menu/help/What's new/options/keybind/inventory/campfire/
  chat/log/GPS/join buttons and labels autowrap inside wider
  viewport-fitted panels, vertical scroll only, no horizontal
  runoff at text sizes 80/100/120/140/160%. Long help text split
  and shortened (examples: keybind entry 363->82 chars, menus
  330->91, What's new keyboard 150->84, PIN error 157->82,
  campfire pot 176->91). Help/What's new entries max 130 chars.
- HUD/announcement have dark backing, wrap, resize by text size;
  announcement hidden under non-main panels and does not overlap
  main panel/version link. Screenshots rendered 1280x720:
  menu/help/pause/options_ingame and menu/help/pause/options at
  160% in screenshots/, inspected visually.
- Audio root-cause audit: streams were valid 22050 Hz 16-bit,
  Master bus, but cues were quiet, volume mapping subtracted
  extra level, invalid persisted volume was unsanitized, and no
  Windows test route existed. Repair: lazy ensure-ready players,
  Master unmuted 0 dB, louder UI/ping cues, invalid volume
  sanitizes to audible defaults, explicit zero/toggle mute only.
- Options audio controls: Universal/Music/Ping/Effects volume
  sliders and On/Off toggles. Real Music/Ping/Effects buses send
  to Master. Ping = sonar/partner beacon. Effects = menu,
  footsteps, gather, cooking/boiling, world. Music = quiet
  procedural coded-tone ambient loop. Universal affects
  Music/Ping/Effects only; Speech toggle/volume separate.
  Settings persist; old Sound volume migrates to Universal.
  Test sound/Test ping/Test music buttons included.
- Self-test exit 0: 292 passed, 0 failed. READABILITY
  scales=0.8,1.0,1.2,1.4,1.6 detail= (empty). AUDIO
  peak_min=0.241 player_playing=true volume_db=-1.94.
- Leak test exit 0, LEAKTEST DONE, orphans=0 all 20 samples,
  rss_kb=-1 (unmeasurable). Baseline objects=2784 nodes=601
  static_mem=44383796. Panel cycles objects=3046 nodes=665.
  State rebuild objects flat 3045 static_mem flat 55212776.
  Final objects=3162 nodes=673 static_mem=56203476
  video_mem=0 audio_children=12. Windows RAM unverified.
- Localhost MP direct client with shared PIN: host exit 0
  MPTEST HOST PASS; client exit 0 MPTEST CLIENT PASS. PIN
  discovery route timed out in sandbox UDP and is not claimed.
- Windows export exit 0, PE32+ x86-64 GUI. LakeSong.exe
  109656664 bytes, SHA-256 c431ab38e9362b7de956280c5737acc9abef5e37506656e9a67b1537107b7f81. Exact updater payload bytes
  verified inside exe; updater unchanged.
- Unverified: Windows rendering/audio audibility/speech,
  AccessKit/NVDA/JAWS/Narrator, partner playtest, in-person LAN,
  Windows RAM/exit, final Win98 updater popup test.

## Godot source folder

Use **Godot 4.7.2 standard** (GDScript; no .NET/Mono required).
The updater keeps editable project files in `LakeSong-Godot/`
beside LakeSong.exe. If that folder is not installed and the
prompt is not suppressed, the Win98 updater asks first, before
checking/downloading/updating/launching: Download or Not now,
with functioning checkbox "Do not mention this again." saved in
`lakesong-updater-settings.json` beside the exe. Escape/X counts
as Not now and respects the checkbox. If LakeSong-Godot is
installed, updater updates it from LakeSong-source.zip after
SHA-256 verification against SHA256SUMS.txt, staging extraction,
and a dated `LakeSong-Godot-backup-<stamp>` backup before
replace. Source failure leaves existing source untouched, logs
the specific error, and the game update proceeds. Windows
prompt/download/extract remains unverified until final test;
the final test may show the prompt because source is not
installed beside the user's exe.

Updater integrity: after prompt answer, "Checking files" verifies exe/updater hashes and Godot source against docs/source-file-hashes.json; "Repairing files" repairs missing/corrupt/truncated/zero-byte files from verified downloads, dated backups preserve edits, corrupt game is not launched.


## v0.8.1 (2026-12-14, Build 9, updater download stall repair)

- Prepared locally only; not published by this work.
- Evidence for repair: the old v2026.12.14.7 Win98 updater staged
  the v0.8.0 updater files, found v0.8.0, then sat at Downloading
  0% with a 0-byte temporary exe for about 90 seconds. No Godot
  prompt appeared in that run because the old `.ps1` was running;
  the new prompt-first `.ps1` was only staged as `.new`.
- Download repair: 30-second no-byte stall timeout for response
  headers and body reads; stalled attempts are aborted through a
  cancellation token/request abort and retried up to 3 attempts
  with clear retry status and 2s/5s delays. Attempts 1-2 use
  HttpClient with redirect-following handler, TLS 1.2,
  `LakeSong-Updater` User-Agent, identity encoding, and no-cache;
  attempt 3 falls back to HttpWebRequest. No PowerShell web
  cmdlet is used, so no blue progress bar appears.
- The temporary file is opened share-read and flushed after every
  chunk (final flush-to-disk), so its size visibly grows instead
  of remaining 0 bytes. Progress detail updates every 250 ms with
  bytes, MB, one-decimal percent even below 1%, elapsed seconds,
  and attempt number; accessible milestone announcements remain
  sparse. Cancel is checked every 25 ms while waiting and deletes
  the partial file. Downloaded size is validated before use.
- Prompt-first Godot-files behavior, `LakeSong-Godot/`, checkbox
  persistence, source update/backup, and missing/corrupt file
  checking/repair are preserved. Godot version remains
  **Godot 4.7.2 standard** (GDScript; no .NET/Mono required).
- What's new now briefly lists only the v0.8.1 updater stall,
  retry, byte-progress, cancel, prompt, and repair points.
- Test evidence: static updater checks 25 passed, 0 failed;
  Godot import and script checks exit 0; self-test 292 passed,
  0 failed; leak test exit 0, orphans 0 at all 20 samples;
  localhost multiplayer host/client PASS with shared PIN;
  Windows export exit 0, PE32+ x86-64 GUI, exact updater payload
  bytes verified inside LakeSong.exe. LakeSong.exe:
  109672232 bytes, SHA-256 70cbd74e81c5e63b1767cf850b53f62cd022cdad18b5588b5cc40254e4663bcb. Full evidence:
  TEST_REPORT.md.
- Unverified: actual Windows download against GitHub with the new
  updater, stall/retry behavior on the user's network, prompt,
  audio/speech, AccessKit/NVDA/JAWS/Narrator, partner playtest,
  in-person LAN, and Windows RAM/exit. The already-running old
  updater cannot gain this repair until the staged/new updater is
  the one executing.


## v0.8.2 (2026-12-14, Build 10, local only)

- Prepared locally only; not published by this work.
- Updater maximized/capped layout: root, content, and Godot-files
  prompt table layouts distribute status, version, progress,
  detail, checkbox, and buttons at 520x300, minimum, and capped
  760x520 sizes. Resize redraw/invalidation removes stray lines.
  Win98 palette/kept parts, accessibility, keyboard order,
  prompt-first behavior, download retry, and integrity repair are
  preserved.
- Minimized updater restore: the borderless Win98 form restores
  native minimize/system-menu styles and handles minimize/restore
  system commands, so taskbar, Alt-Tab, and title-button restore
  work by design. Download continues while minimized; focus
  returns to Cancel or Close, and prompt focus returns to
  Download. Windows execution remains unverified.
- What's new plain-text changelog link: see Controls above.
  Previous-version tracking uses the updater record beside the
  exe when available and the game settings last-launched/previous
  version otherwise. Bundled plain-language groups cover v0.8.0,
  v0.8.1, and v0.8.2; future releases add one group.
- Removed Speech Voice button only. User reported that button
  froze the game and jumped memory use by 5-20%. Built-in TTS,
  Speech On/Off, speech rate/volume, Test speech, and Stop current
  speech (K) remain. Speech uses the default system voice; game
  code contains no voice-list enumeration or voice selection, and
  old speech-voice settings are sanitized.
- Removed the large bottom announcement bar and restored the
  earlier plain bottom-left shadow-text announcement display.
  Speech, announcement log, AccessKit live region, wrapping, and
  version-link clearance are preserved; announcement text hides
  under non-main menu panels.
- Test evidence: static updater layout/minimize tests 35 passed,
  0 failed; Godot import and script checks exit 0; self-test 307
  passed, 0 failed; leak test exit 0, orphans 0 at all 20
  samples; localhost multiplayer host/client PASS with shared
  PIN; screenshots rendered and inspected for main menu, 160%
  main menu, help, gameplay, and Options; Windows export exit 0,
  PE32+ x86-64 GUI, exact updater payload bytes verified inside
  LakeSong.exe. LakeSong.exe: 109694472 bytes, SHA-256
  f2788736c7c187f538d1ae62f52f66b5603f94e459d712f935ffa788fcc35ce3.
  Full evidence: TEST_REPORT.md.
- Unverified: Windows updater maximized/minimized/taskbar/
  Alt-Tab/prompt restore, default-voice speech audibility after
  Speech Voice removal, changelog text-document opening,
  announcement visual comfort, audio, AccessKit/NVDA/JAWS/
  Narrator, partner playtest, in-person LAN, Windows RAM/exit.

Package evidence is in TEST_REPORT.md. LakeSong-Windows.zip: 38401541 bytes, SHA-256 372589500d9e716eb22209a4e43efb30d55eb9d26962c71b44f9019d4a94fb2e. Source zip: 143 entries; extracted source hash list 141/141, import/self-test pass.


## v0.9.0 (2026-12-14, Build 11, local only)

- Prepared locally only; not published by this work. SemVer minor
  release because the main menu gains a Check for Updates feature;
  block and announcement repairs are included.
- Added Check for Updates button: small keyboard-focusable button
  above the version link, logical order Exit game, Check for
  Updates, version link, with accessible name/description,
  selected-item speech, text-size scaling, and no overlap at 100%
  or 160% in rendered screenshots. Activation repairs/verifies the
  embedded updater beside LakeSong.exe, launches
  LakeSong-Updater.vbs, announces checking, and exits cleanly.
  Failure stays in game with a specific announcement, focus return,
  and lakesong-updater-install.log detail. Editor/headless mock
  tests cover repair, launch path, announcement, mocked quit, and
  failure.
- Fixed wooden block appearance: placement cell now sits on top of
  terrain instead of embedded in it. Wooden blocks are separate
  asset nodes with a full 1x1x1 cube and procedural wood-grain
  strips on top and sides.
- Fixed stone block appearance: stone had the same embedded-cell
  defect. Stone blocks are separate asset nodes with a full cube
  and procedural light/dark stone facets and cracks.
- Fixed jug/block announcements: one physical Interact, Place, or
  Remove press cannot dispatch twice before release and overwrite
  the first success with an "already" message. First jug fill and
  first wooden/stone placement announce success; intentional later
  attempts announce already full/occupied. Inventory decrements
  only on successful placement and returns only on removal.
- Placed wooden/stone blocks are named in faced-object speech and
  sonar, retain collision/support/depenetration, migrate above
  terrain from old saves/sync, and sync in multiplayer.
- First/second-action audit covers jug, pot water/puffball,
  crafting firestarter/torch/jug/wooden/stone blocks, gathering,
  placing, and removing.
- What's new and plain-text changelog include Added Check for
  Updates button, Fixed wooden block appearance, Fixed stone block
  appearance, Fixed jug announcement, and Fixed block
  announcements.
- Test evidence: Godot import/script checks exit 0; self-test 355
  passed, 0 failed; leak test exit 0, orphans 0 at all 23 samples,
  placed-block cycles flat after first cache warmup; localhost
  multiplayer host/client PASS with client-placed wooden and stone
  blocks synced; screenshots rendered and inspected, including
  blocks.png with wood and stone side by side and menu/menu_160;
  Windows export exit 0, PE32+ x86-64 GUI, exact updater payload
  bytes verified inside LakeSong.exe. LakeSong.exe: 109738856
  bytes, SHA-256
  cb0ca4f0153ac8f74a6089fca8fe912b71ea29c9728df22d2106dbce4404f2d9.
  Full evidence: TEST_REPORT.md.
- Unverified: Windows Check for Updates launch/exit/updater
  replacement, block appearance on Windows, speech audibility,
  audio, AccessKit/NVDA/JAWS/Narrator, partner playtest/blind
  playability, in-person LAN, Windows RAM/exit.

- GUI-launch repair after Windows v0.8.2 evidence: .bat no longer
  uses start /min and .vbs no longer uses hidden Shell.Run style 0;
  both launch PowerShell -STA with normal process show-state while
  -WindowStyle Hidden hides only the console. The Win98 form and
  Godot-files prompt force normal, centered, visible, taskbar,
  foreground state (SW_SHOWNORMAL/SetForegroundWindow), log shown
  bounds/state to lakesong-updater.log, and startup/update errors
  are logged and shown instead of silent exit. Minimize/restore,
  capped maximize layout, prompt-first order, accessibility, and
  Win98-updater-only scope are preserved.
- Previous-version repair: updater captures prior version before
  manifest replacement from prior manifest, updater settings,
  previous-version record, Godot user settings, or installed
  Godot source, then writes lakesong-previous-version.txt and
  updater settings previous/installed fields. Game also reads
  updater settings. If previous version is still unknown, the
  plain-text document lists the full changelog for all versions,
  with plain Added/Improved/Removed/Fixed/Restored entries.
- Godot-source repair: manifest carries source version and
  source hash-list SHA-256. Installed LakeSong-Godot matching
  that list and every listed file is checked locally and skipped:
  no download, backup, or reinstall. Missing, corrupt, outdated,
  or edited source still uses verified download, staging, dated
  backup, and repair. Hash-list parsing accepts plain SHA strings
  and object entries.
- 160% layout repair: panels cap narrower, reserve side margins,
  wrap and vertically scroll; bottom Check for Updates/version
  buttons and announcement width adapt to logical viewport.
  Rendered options_160/menu_160 inspected with clear margins.
- Backup before repair:
  backups/lakesong-pre-v0.9.0-gui-launch-changelog-source-160-2026-12-14.zip,
  273528 bytes, 120 entries, testzip None, SHA-256
  706397e8ddc7063cfc1d93006489878df9a6544638c2e3998fbbdd7adfc0b93c.
- Still unverified on Windows: repaired GUI double-click launch,
  prompt/main foreground and taskbar behavior, minimize/restore/
  maximize, source-current skip, previous-version handoff,
  Check for Updates launch/exit/replacement, speech/audio,
  AccessKit/NVDA/JAWS/Narrator, partner playtest, in-person LAN,
  Windows RAM/exit.

Package evidence is in TEST_REPORT.md.

## v0.9.1 (2026-12-14, Build 12, local only)

- Prepared locally only; not published by this work. SemVer patch
  release for the Windows updater GUI startup failure.
- Windows evidence: v0.9.0 console update downloaded, backed up,
  launched Version 0.9.0 Build 11, and showed Check for Updates.
  Double-click GUI launch then showed a visible MessageBox:
  "The property 'ResizeRedraw' cannot be found on this object."
  lakesong-updater.log recorded STA GUI start and the same error.
  Visible launch/error reporting worked; GUI construction failed.
- Root cause: Control.ResizeRedraw and Control.DoubleBuffered are
  protected WinForms properties. PowerShell cannot assign them on
  Form/Panel objects. v0.9.0 assigned ResizeRedraw five times and
  DoubleBuffered twice, including the Godot-files prompt.
- Repair: LakeSongUpdaterForm and LakeSongUpdaterPanel subclasses
  set ControlStyles.ResizeRedraw, OptimizedDoubleBuffer, and
  AllPaintingInWmPaint through protected SetStyle in their
  constructors. Main form, prompt, title panel, error accent,
  progress track, and resize grip use those subclasses. No direct
  ResizeRedraw/DoubleBuffered assignment remains.
- Audit: assigned WinForms properties contain no other known
  protected members; CreateParams/WndProc remain inside the C#
  subclass. No PowerShell 7-only syntax/cmdlets were found;
  Get-FileHash, Expand-Archive, JSON cmdlets, HttpClient, and the
  guarded UI Automation notification path remain PowerShell 5.1
  compatible as far as static audit can establish.
- Preserved: visible normal centered foreground/taskbar launch,
  prompt-first Godot-files behavior, source-current skip,
  previous-version handoff and unknown-version full changelog,
  Check for Updates, accessibility, and Win98 updater only.
- Evidence: partner conflict check main db21e5d, 0 open PRs, no
  newer/conflicting work. Backup
  backups/lakesong-pre-v0.9.1-resizeredraw-gui-2026-12-14.zip,
  282792 bytes, 120 entries, contents verified, SHA-256
  2006a24d26d3c500d512c695625f15e6208e8fc92fa8452e1b157395a8fa5c02.
  Static updater audit 18 passed, 0 failed. Godot import and
  script checks exit 0. Self-test 355 passed, 0 failed,
  whats_new=4. Leak test exit 0, orphans 0 at all 23 samples,
  rss_kb=-1. Localhost multiplayer host/client PASS with shared
  PIN, dry_grass and wooden/stone blocks synced. Windows export
  exit 0, PE32+ x86-64 GUI, LakeSong.exe 109740024 bytes,
  SHA-256 4a487f3423f67793cecbdc97e256afe2fb4b94a12989214f671bec08829d113e;
  exact updater payload bytes occur once each inside exe.
- Unverified: Windows repaired GUI/prompt construction and
  rendering, foreground/taskbar/minimize/restore/maximize,
  source-current skip, previous-version handoff, Check for
  Updates launch/exit/replacement, speech/audio, AccessKit/
  NVDA/JAWS/Narrator, partner playtest, in-person LAN, RAM/exit.

## v0.9.2 (2026-12-14, Build 13)

- SemVer patch release for the Windows v0.9.1 report: Test speech worked, then
  returning from Options to the main menu announced "New Game." and
  the game was reported unresponsive at about 177 MB, low CPU.
- Diagnosis: panel return was not atomic. `show_panel()` first
  focused and spoke the destination default (New Game. on the main
  menu, Resume (Escape). on pause); `_close_options()` then silently
  moved focus to Options. Focus and announcement therefore disagreed
  in synthetic rendered/headless routes. The old code also chose the
  first visible panel by list order, left hidden full-screen panels
  without explicit mouse-input isolation, could record/speak a hidden
  focused control, and had no watchdog if a button callable aborted
  with `activation_in_progress` still set. Those states can block
  activation or mask the intended panel; the exact Windows input
  sequence remains unverified.
- Repair: explicit active panel with normalization to exactly one
  visible/input-active panel; hidden panels are mouse-ignore and
  cannot retain focus, record intended focus, speak, or activate;
  atomic `show_panel()` preferred-entry transitions for Options,
  Help, What's new, Keybinds, Join, show-menu, and return-to-menu;
  focus and selected-item speech name the same intended entry once;
  mouse input normalizes stale panels before GUI routing; activation
  watchdog recovers an aborted activation after 1000 ms. Escape/H
  scope and selected-item speech are preserved. No Speech Voice
  button or voice enumeration returns.
- Leak audit: repeated Options/main-menu and Options/pause Back and
  Escape cycles, panel rebuild/open/close, speech/Test sound/Test
  ping/Test music routes, audio players/streams, timers/tweens,
  signal connections, resources, orphan nodes, static/video memory,
  and Linux RSS/HWM are measured with post-warmup slope gates.
  Audio shutdown now prevents late play/boiling calls from appending
  a second player pool. Announcement/chat/crash logs remain capped;
  material/mesh/audio caches are finite and flat after warm-up.
- Evidence: partner conflict check main 2f91a22, Latest v0.9.1,
  0 open PRs. Backup
  backups/lakesong-pre-v0.9.2-options-return-focus-2026-12-14.zip,
  2595524 bytes, 148 entries, contents verified, SHA-256
  dfface14e2c4e22ff594ae89985a77d3ca62ee1183c74613817766597b6de167.
  Import/script checks exit 0. Self-test 365 passed, 0 failed,
  whats_new=6. Leak test exit 0, failures=0, orphans=0 at all 26
  samples; 1200 Options returns; post-warmup slope objects,
  resources, nodes, RSS, signals, audio streams, and caches delta 0,
  static memory +6508 bytes over 200 iterations. Rendered shots
  exit 0, 13 PNGs, menu_return/menu_return_160 owner and spoken
  Options. Rendered mouse hover/click after return opened Join.
  Localhost multiplayer host/client PASS with shared PIN.
  Windows export exit 0, PE32+ x86-64 GUI, LakeSong.exe
  109785800 bytes, SHA-256 9986dca8aceaa360dcaaa09ba99634d191b29737bdcd4932ededdb68ed0d74dc; exact updater payload bytes
  occur once each inside exe.
- Backup retention: first update with no saved choice asks before
  Godot-files prompt/download/replacement: Keep latest 1 backup
  each. / Keep latest 3 backups each. / Keep backups until manual
  deletion. Each game backup is about 110 MB; choice applies to
  game and LakeSong-Godot backups, persists in
  lakesong-updater-settings.json preserving other settings, and
  can be changed with -ChooseBackupRetention or by editing
  backup_retention ("1", "3", "manual"). Defer/Escape/X saves no
  choice, deletes nothing, allows update, asks next update.
  Pruning only after successful verified backup-creating update,
  exact dated names beside exe, reparse points skipped. Console
  prompt equivalent; CheckOnly/noninteractive defers safely.
  Updater/launch/error/install logs rotate at 256 KiB with one .1
  copy; exact temp/staging cleanup; updater .old rollback files
  keep latest one per updater file.
- Freeze audit: Windows sequence Main menu -> Options -> arrows +
  Enter on Announcement amount. read "normal", music continued,
  window/input stopped at 177.1-177.2 MB, CPU near 0. Exact block
  not reproduced in Linux. Speech remains fully implemented:
  rapid selected-item TTS coalesces latest within 120 ms, native
  DisplayServer interrupt replaces separate stop/speak pair, UI
  move sound coalesces, settings save debounces 300 ms, focus
  guard no longer recursively records unchanged focus each frame,
  long-frame/slow-TTS/focus events use capped crash log. Music,
  Test speech/sound/ping/music, buses/toggles/sliders preserved.
- Windows candidate evidence: candidate
  LakeSong-0.9.2-13-C02-retention-freeze-1.exe is byte-identical to
  LakeSong.exe (109785800 bytes, SHA-256
  9986dca8aceaa360dcaaa09ba99634d191b29737bdcd4932ededdb68ed0d74dc).
  The Announcement amount freeze was reported fixed. Task Manager
  after cycles showed Godot Engine 155.6 MB. Windows video showed
  responsive Options/Announcement amount cycles with Godot Engine
  memory samples 185.3, 187.0, 187.7, 192.5, 190.1, and 187.1 MB,
  then normal exit with the process gone. Retention prompt video
  verified prompt order, deferral reappearance, Keep latest 3
  backups each. saved choice, and third-run prompt suppression.
  Publication was authorized after this evidence.
- Unverified: actual backup pruning after a successful
  backup-creating update, AccessKit/NVDA/JAWS/Narrator, partner
  playtest/blind playability, and in-person LAN. Sandbox RSS is
  not Windows proof.



## v0.9.3 (2026-12-14, Build 14, local candidate)

- SemVer patch candidate for the Windows v0.9.2 update race: the
  first updater disappeared or went behind Explorer at about 17.5
  percent, a second launch showed the retention prompt and started
  a concurrent download, and the race ended with "Cannot create a
  file when that file already exists". Current LakeSong.exe was
  untouched and pruning was never reached.
- Repair: folder-scoped named-mutex single-instance protection with
  abandoned-mutex recovery. A second launch signals and foregrounds
  the running updater, announces that it is already running, and
  exits before prompts/download/deletion. Status transitions flash
  the taskbar button when another window is foreground.
- Collision safety: run-unique download/manifest/package/source/
  checksum temps, attempt-unique CreateNew downloads, unique
  staging directories, unique dated game/source/rollback backups
  without overwrite, atomic settings/previous-version/manifest
  writes, sharing/retry log appends, run-unique launch-log fallback,
  age-bounded exact stale-temp cleanup, mutex-protected no-force
  updater swap helper, and unique in-game installer staging that
  preserves a different existing .new file as pending.
- Retention prompt order/choice, Godot-files prompt/checkbox,
  integrity/source-current skip, accessibility, Win98 updater-only
  styling, speech, music, and audio are preserved.
- Exit-log audit: pending speech is cleared, native Windows TTS is
  stopped before teardown, discovery/join peers are stopped, crash
  log handles are closed, and audio shutdown is retained. Exact
  Windows static-string/Pages-in-use cause remains unverified.
- Evidence: partner check main 3f79fa0, Latest v0.9.2, 0 open PRs;
  backup backups/lakesong-pre-v0.9.3-updater-race-2026-12-14-204727.zip
  verified (41777171 bytes, 137 entries, SHA-256
  abecedebbd8c1737255f226aada58f526e5ba610291dc80e136b94376f4cbd41).
  Static race audit 27/0; import/script checks exit 0; self-test
  367/0, whats_new=5; leak exit 0, orphans=0, 1200 Options returns,
  flat post-warmup slope; localhost MP host/client PASS; export
  exit 0 PE32+ x86-64 GUI. Candidate
  LakeSong-0.9.3-14-C03-updater-race-2.exe is byte-identical to
  LakeSong.exe, 109814072 bytes, SHA-256
  bbf42b1fe6f56beb3bfea00d816912b2611a863965144bbe9012a9bbbba99567.
- Unverified: Windows candidate single-instance/wake/foreground,
  completed update/actual pruning, AccessKit/NVDA/JAWS/Narrator,
  partner playtest/blind playability, in-person LAN, exact Windows
  exit-log behavior. Not committed or published.

## v0.9.3 iteration 2 updater core rebuild (2026-12-14, local candidate)

- Windows iteration 1 failed three runs after retention/Godot prompts:
  `lakesong-version-download-<runid>.tmp.json` did not exist; current
  exe untouched; every log line duplicated exactly 20 times.
- Root cause: download-commit lines (remove destination, move attempt
  file) were stranded inside Write-BoundedLogLine, referencing
  undefined $OutFile/$AttemptFile. Download-File returned without
  committing attempt file to destination, so manifest read failed.
  Log writer appended, then errored on stranded lines, then retried
  20 times, duplicating each event 20 times.
- Rebuilt transaction core: download to attempt-unique file, verify
  exists/non-empty/expected size, move to explicit destination,
  verify destination; Read-UpdateManifest verifies/parses/cleans only
  after consumption; log writer retries only before bytes written and
  never after a successful append. Single-instance/wake, prompts,
  Win98 accessible GUI, integrity/source, self-update, cancel, and
  sparse announcements preserved.
- Executable PowerShell core test with pwsh 7.4.6 and mocked transport
  (sandbox blocks localhost TCP): CORE TEST PASS log=2 manifest=ok
  asset=ok failure=ok cancel=ok. Real HTTP transport and Windows
  WinForms/mutex behavior remain unverified.
- Self-test 368/0; leak exit 0 failures=0 orphans=0; export exit 0.
  Localhost MP timed out in sandbox due blocked TCP; network code
  unchanged from iteration 1 pass.
- Candidate LakeSong-0.9.3-14-C03-updater-race-2.exe byte-identical
  to LakeSong.exe, 109814072 bytes, SHA-256
  bbf42b1fe6f56beb3bfea00d816912b2611a863965144bbe9012a9bbbba99567.
  Not committed or published.

## v0.9.4 (2026-12-14, Build 15)

Build 15. LakeSong.exe is 109848488 bytes, SHA-256
ea8f89c0ba56350d1810ca0feb2756161175022feaf450ad713300b72d1119c4.

What's new in this update:

- Fixed the updater failing while replacing the installed game.
- The updater now waits if LakeSong is still running.
- A failed update restores the previous game automatically.
- Updater text now wraps inside its window.

Failure evidence (2026-12-14): installed F:\LakeSong was v0.9.1.
The manually replaced v0.9.3 updater (RunId=457e76b816fb) saved
retention Retention=1, found Latest v0.9.3 with PriorInstalled
0.9.1, downloaded, created a dated backup, saved the previous
version handoff at 22:12:32, then failed the same second with
"Cannot create a file when that file already exists". The manifest
stayed v0.9.1 and the current exe was untouched, but settings
already claimed installed_version 0.9.3. The same failure occurred
with the older updater at 20:40 and 21:59. A testing-folder
downgrade had succeeded, so the failing stage is the replacement
of the existing installed LakeSong.exe (Move-Item -Force onto an
existing destination), immediately after the handoff log line and
before the manifest write. Root-cause confidence: high for the
stage; the exact Windows attribute/lock state of the installed
exe is unverified because the old log recorded no stage, path,
attributes, or exception type.

Repair: replacement is now a transaction. The updater logs every
stage (backup, previous-version record, exe replacement, manifest
write, Godot source, backup prune, launch) with path and, on
failure, exception type and message. It waits up to 2 minutes for
a LakeSong process running from the same folder to close (never
kills anything), clears a read-only attribute on LakeSong.exe
only, replaces via .NET File.Replace with a unique rollback file
(move-swap fallback), verifies the SHA-256 after replacement,
keeps the rollback until the manifest write succeeds, and rolls
back on hash or manifest failure. installed_version is saved
only after verified replacement and manifest write; failure text
reports the actual exe state instead of always claiming
untouched. Retention prompt, failure detail, and status labels
now have AutoSize disabled so text wraps inside the Win98 updater
window instead of clipping at the right edge. Win98 style remains
updater-only; the game window is unchanged.

Evidence: partner/conflict check main 4877c8a, 0 open PRs, no
partner work. Pre-edit backup
backups/lakesong-pre-v0.9.4-replacement-transaction-2026-12-14-2216.zip
(348406 bytes, 134 entries, SHA-256
21d02b19884b47b9ce0f56c5a6cea902764c25e74a583d8c22315a63507f8870,
unzip -t OK). PowerShell parse OK; executable core test with
portable pwsh 7.4.6 passed 11/11: destination exists, read-only
destination, hash-mismatch rollback, forced manifest failure
rollback, locked-destination simulation (Linux advisory locking;
replacement proceeded, Windows lock behavior unverified),
single-write log marker, stage logs present. Godot import exit
0; self-test 369 passed, 0 failed; leak test exit 0,
failures=0, orphans=0; export exit 0; exact updater payloads once
each in exe (.bat 1010, .ps1 123964, .vbs 1374 bytes).

Unverified on Windows: installed-folder replacement, running-game
wait, read-only/locked exe handling, prompt/detail wrapping,
actual backup pruning (retention now 1), AccessKit/NVDA/JAWS/
Narrator, partner playtest, in-person LAN. Publication blocked
pending Windows Windows test and explicit authorization.

### v0.9.4 iteration 2 (2026-12-14)

Iteration 2 executable: 109842856 bytes, SHA-256
557c1be094b12ff32e936aa92a8dbb299f01711dfabc072b937bf4686fcf15fa.

Windows iteration 1 evidence: embedded updater installed, Check for
Updates downloaded v0.9.3, updater waited for pids 1172 and 17416,
user ended lingering Godot processes, File.Replace succeeded, hash
verified, manifest/settings correct (Previous 0.9.1, Installed
0.9.3, Retention 1), Godot source updated, 11 game backups pruned
leaving latest 1, v0.9.3 launched, second run already current with
source skipped. Defects: heading and waiting detail clipped,
PowerShell console briefly visible, and four Godot-source backups
remained under Retention 1.

Root cause: DirectoryInfo.DirectoryName is empty, so every
Godot-source backup directory failed the parent safety check while
game backup files passed. Iteration 2 uses Parent.FullName for
directories, exact timestamp/run-id patterns, found/kept/removed
logging, nested reparse-point refusal, and read-only clearing only
inside verified exact backups. Current LakeSong-Godot, settings,
saves, personal files, testing folders, and candidates never match.
Updater .old rollbacks are bounded to latest one per file after a
successful update or already-current check.

GUI: visible heading shortened to "Updating LakeSong" with full
"Updating to the most recent version" preserved in accessible
name/description, announcements, and logs. Status font 14 bold,
content padding 18, detail horizontal margin 0, DPI autoscale on
main/retention/Godot prompts. Static bounds: detail width 476 at
520px and 396 at 440px minimum. Win98 style remains updater-only.

Console: Windows build 22000+ launchers use conhost --headless
when present; older Windows retains hidden-window launch and the
script hides a solely-owned console immediately without hiding a
user terminal.

Evidence: partner check main 4877c8a unchanged, no new branch/PR
head. Pre-edit backup
backups/lakesong-pre-v0.9.4-iteration2-gui-prune-console-2026-12-14-2239.zip
(392568 bytes, 136 entries, SHA-256
6a664424babb71ea05d3208e483ed82d9ab0f6759ef7c081fd0526abf8bcec2a,
unzip -t OK). PowerShell parse OK; executable prune test 13/13;
GUI static bounds test 13/13. Godot import exit 0; self-test 371
passed, 0 failed; leak exit 0 failures=0; export exit 0; exact
updater payloads once each (.bat 1504, .ps1 130018, .vbs 2114).

Unverified on Windows: heading/detail wrapping at actual DPI,
headless console suppression, Godot-source pruning to latest 1,
.old bound, AccessKit/NVDA/JAWS/Narrator, partner playtest,
in-person LAN, RAM/exit. Publication blocked pending Windows
Windows test and explicit authorization.

### v0.9.4 iteration 3 (2026-12-14)

Iteration 3 executable: 109848488 bytes, SHA-256
ea8f89c0ba56350d1810ca0feb2756161175022feaf450ad713300b72d1119c4,
byte-identical to the published LakeSong.exe.

Windows iteration 2 evidence: no console flash, heading/detail fit,
already-current v0.9.3, Godot source skipped, updater rollback
Found=1 Kept=1 Removed=0 for each file, v0.9.3 launched. Failure:
"Backup retention prune skipped: no new backup was created by this
successful check/update"; four Godot-source backups remained under
Retention 1. Launched v0.9.3 embedded updater then overwrote
iteration 2 updater files and removed .old rollbacks. That is
expected until v0.9.4 is published because installed v0.9.3 embeds
its own updater payload; iteration 3 must be tested from the
updater zip before launching installed v0.9.3 again, or
re-extracted after any v0.9.3 launch.

Repair: retention pruning now runs after a successful verified
update, or after a successful already-current check when Godot
source is current or repaired/installed. It never runs after
cancellation, failure, deferral, or manual retention. Exact
game/Godot backup patterns, parent/reparse/read-only protections,
and found/kept/removed logging for each group are preserved.
Previous-version handling now preserves the meaningful recorded
previous version on already-current checks: settings previous
0.9.1 is not overwritten with current 0.9.3, a previous-version
record containing current is restored from settings when possible,
and logs use PreviousPreserved instead of PreviousKnown=current.
Godot-source cancellation is rethrown instead of being treated as a
non-fatal source failure, so cancellation cannot prune or launch.

Evidence: partner check main 4877c8a unchanged, no new branch/PR
head. Pre-edit backup
backups/lakesong-pre-v0.9.4-iteration3-retention-previous-2026-12-14-2323.zip
(405787 bytes, 136 entries, SHA-256
ba133945288df4d36c0c970fecffd3e31cd756d3a2ebf4dec7df00d7df8f09e6,
unzip -t OK). PowerShell parse OK; executable function test with
portable pwsh 7.4.6 passed 21/21: already-current retention 1 and
3, verified update without a new backup, failure/cancel/manual/
defer/source-absent no backup pruning, group found/kept/removed
logs, read-only exact backup pruning, previous preservation in
settings/record/log, GUI heading/bounds static, console headless
static. Godot import exit 0; self-test 372 passed, 0 failed; leak
exit 0 failures=0 orphans=0; export exit 0; exact updater payloads
once each (.bat 1504, .ps1 134970, .vbs 2114). First-iteration
updater package preserved unchanged.

Already-current Godot-source pruning and previous-version
preservation were then verified on Windows (below).
Windows final evidence (2026-12-14): the updated updater pruned
Godot-source backups from 4 to 1 under Retention 1 (game backups
Found=1 Kept=1 Removed=0; Godot-source Found=4 Kept=1 Removed=3;
updater rollbacks Found=1 Kept=1 Removed=0 for each file),
previous version 0.9.1 was preserved in settings, the
previous-version record, and the log, with no console flash and no
heading/detail clipping. The v0.9.4 Build 15 executable launched in
a separate folder showing Version 0.9.4, Build 15; Options,
keybind, audio, and speech toggles responded with no lag, freeze,
or crash, and the process cleared after closing. Publication was
authorized by the user on 2026-12-14.

Still unverified: AccessKit with NVDA/JAWS/Narrator, partner
playtest/blind playability, in-person LAN/PIN joining, and
long-session Windows RAM/exit behavior.


## v0.9.5 (2026-12-15, Build 16, startup freeze speech isolation)

See docs/release-notes-v0.9.5.md. Published v0.9.4 froze on fresh-folder
startup (menu rendered, music continued, window immovable, 0% CPU).
Root cause: Godot Windows SAPI driver enumerates all voice tokens per
utterance on the main thread. Repair: Windows speech isolated in a
bounded helper process, one combined startup utterance, settings
sanitized, flushed startup breadcrumbs. Self-test 378/0, leak
failures=0 orphans=0, export exit 0. LakeSong.exe 109859600 bytes
SHA-256 4ccc78c219ba1bfcc99ad6ec5864f532dd97eedd2944680cc20f26dba83e496b.
Windows evidence 2026-12-15: the v0.9.5 Build 16 executable works on
the user's Windows machine. Publication authorized by the user on
2026-12-15. Still unverified: AccessKit/NVDA/JAWS/Narrator, partner
playtest/blind playability, in-person LAN/PIN, long-session Windows
RAM/exit, and helper restart behavior if speech hangs again.
