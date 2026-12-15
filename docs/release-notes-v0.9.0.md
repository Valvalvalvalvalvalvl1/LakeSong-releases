# LakeSong v0.9.0

Build 11. Prepared locally only; not published.

What's new in this update:

- Added Check for Updates button on the main menu.
- Fixed wooden block appearance. Wooden blocks are full cubes
  with visible wood grain on every side.
- Fixed stone block appearance. Stone blocks are full cubes with
  stone facets.
- Fixed jug announcement: first fill says the jug was filled.
- Fixed block announcements: first placement says the block was
  placed.
- One key press now performs one gather, place, or remove action.
- Fixed updater window opening hidden or minimized.
- Fixed changes list previous version; unknown shows full history.
- Improved editing files are not downloaded again when current.
- Fixed large text panels fitting inside the window.

Check for Updates is a small keyboard-focusable button above the
version link. Keyboard order is Exit game, Check for Updates,
version link. It has an accessible name and description, speaks
when selected, scales with text size, and does not overlap the
menu panel, announcement, or version link at 100% or 160% in
rendered screenshots. Activation installs or repairs the embedded
updater beside LakeSong.exe, verifies the updater files, launches
LakeSong-Updater.vbs, announces checking, and exits cleanly so the
updater can replace the executable. Failure stays in the game with
a specific announcement, focus return, and detail in
lakesong-updater-install.log.

Block root cause: the placement cell was centred at terrain height,
embedding the cube in the ground and leaving only a flat top face.
Wooden and stone blocks now sit on terrain as separate asset nodes
with full 1x1x1 cubes, procedural wood grain or stone facets,
collision/support, faced-object labels, sonar names, removal
return, old-save migration, and multiplayer sync.

Announcement root cause: duplicate gameplay press dispatch before
key release could run Interact, Place, or Remove twice and replace
the first success announcement with an already message. One
physical press now performs one action; intentional repeats after
release still announce already full or occupied. Jug, pot,
crafting, gathering, placing, and removing first/second actions
are covered by self-test.

Use **Godot 4.7.2 standard** for LakeSong-Godot editing files
(GDScript; no .NET/Mono required). Accessibility guidance remains
Princeton OIT Write Accessible Code:
https://oit.princeton.edu/services/digital-accessibility/write-accessible-code
Win98 updater palette:
https://www.color-hex.com/color-palette/1054902
The Win98 style applies only to the updater window; the game
window remains a normal Godot window. No WCAG certification is
claimed.

Test evidence: Godot import/script checks exit 0; self-test 355
passed, 0 failed; leak test exit 0 with orphans 0 at all 23
samples; localhost multiplayer host/client PASS with wooden and
stone blocks synced; screenshots inspected including wood and
stone side by side; Windows export exit 0, PE32+ x86-64 GUI, exact
updater payload bytes in exe. LakeSong.exe: 109738856 bytes,
SHA-256
cb0ca4f0153ac8f74a6089fca8fe912b71ea29c9728df22d2106dbce4404f2d9.
Full evidence: TEST_REPORT.md. Windows zip 38443995 bytes,
SHA-256 ad60e297c8a9ef7627910cf675b7efc805ecf545715371c02d4a74804f072e4d;
source zip 146 entries, extracted hash list 144/144 and self-test
pass.

Unverified: Windows Check for Updates launch/exit/replacement,
Windows block rendering, speech/audio, AccessKit/NVDA/JAWS/
Narrator, partner playtest, in-person LAN, and Windows RAM/exit.

Updater GUI repair: launchers use PowerShell -STA and normal
process show-state; the Win98 updater and Godot-files prompt force
normal, centered, visible, taskbar, foreground state and log shown
state/errors to lakesong-updater.log. Previous-version handoff uses
manifest, updater settings, previous record, Godot settings, or
installed source; unknown previous version lists the full plain
changelog for all versions. Current installed Godot source matching
the manifest hash list is checked locally without download, backup,
or reinstall; missing/corrupt/outdated/edited source still repairs.
Large-text panels reserve margins, wrap, and scroll.
