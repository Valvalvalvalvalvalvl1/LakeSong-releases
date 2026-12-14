# LakeSong v0.8.0

Build 8. LakeSong.exe: 109656664 bytes, SHA-256
c431ab38e9362b7de956280c5737acc9abef5e37506656e9a67b1537107b7f81.

What's new in this update:

- In game, Escape opens pause; choose Options there. Escape
  returns to pause; Resume/Escape resumes.
- Menu text is shorter, wraps, and scrolls at 80-160% text size.
  Announcements/status have backing and do not overlap menus.
- Sound cues are louder/checked. Options: Universal, Music,
  Ping, Effects sliders/toggles; Test sound/ping/music. Speech
  remains separate. Music is a quiet procedural ambient loop.

- Version and build are shown at the bottom right of the main
  menu: "Version 0.8.0 · Build 8." Selecting that link opens this
  What's new list in the game.
- Keyboard route: Down arrow from Exit game reaches the version
  link, Up arrow returns to Exit game, and Tab and Shift+Tab
  include the link in logical order. Visible focus and
  selected-item speech apply. Enter, Space, or mouse opens the
  popup. Escape or Close returns focus to the version link.
- Semantic Versioning is adopted for new releases. Past
  calendar-version releases remain unchanged; this feature
  release is version 0.8.0, Build 8.
- What's new entries are selectable one at a time. Opening the
  popup announces the title and version only; the whole screen is
  not read automatically.

Accessibility guidance remains Princeton OIT Write Accessible
Code: https://oit.princeton.edu/services/digital-accessibility/write-accessible-code
Native controls, accessible name/description, visible focus,
managed focus return, selected-item speech only, and text-size
scaling apply to the version link and What's new popup. No WCAG
certification is claimed.

Updater payload is unchanged from v2026.12.14.7. The final Win98
updater popup test after updating from v2026.12.14.7 remains
pending; this release does not claim that test has passed.

Test evidence: Godot import exit 0; script checks exit 0;
self-test 292 passed, 0 failed, including in-game Options, readability at 80/100/120/140/160%, audio buses/controls, simulated Down/Up,
Tab/Shift+Tab, Enter, Space, mouse-signal, Escape, Close, H, and
focus-guard routes for the version link; leak test exit 0,
orphan nodes 0 at every sample, final objects 3019, nodes 634,
static memory 54849727 bytes, video memory 0, RSS unmeasurable
in the sandbox (rss_kb=-1); localhost multiplayer host/client
PASS with shared test PIN; Windows export exit 0; exact updater
payload bytes verified inside LakeSong.exe. Prepared locally;
not published by this work. v0.8.0 Windows rendering, speech,
AccessKit/NVDA/JAWS/Narrator, partner playtest, in-person LAN,
and final Win98 updater popup test remain unverified.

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
