# LakeSong v0.8.0

Build 8. LakeSong.exe: 109608176 bytes, SHA-256
03667a2a9ad8287c0d1e00fa4e36e3bb3080bcc5ec1b6372974c3c540055810f.

What's new in this update:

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
self-test 266 passed, 0 failed, including simulated Down/Up,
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
