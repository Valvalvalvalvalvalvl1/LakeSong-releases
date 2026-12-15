# LakeSong v0.9.1

Build 12. Prepared locally only; not published.

What's new in this update:

- Fixed updater window startup error.
- Fixed editing-files prompt startup error.
- Updater window and prompt open visible and stay in front.

Windows v0.9.0 evidence: console update downloaded v0.9.0, backed
up the previous executable, launched Version 0.9.0 Build 11, and
showed Check for Updates. Double-click GUI launch showed a visible
MessageBox: "The property 'ResizeRedraw' cannot be found on this
object." lakesong-updater.log recorded STA GUI start and the same
error. Visible launch and error reporting worked; WinForms
construction failed before the updater window could open.

Root cause: Control.ResizeRedraw and Control.DoubleBuffered are
protected WinForms properties and cannot be assigned from
PowerShell. The updater assigned ResizeRedraw five times and
DoubleBuffered twice across the main form, painted panels, resize
grip, and Godot-files prompt.

Repair: LakeSongUpdaterForm and LakeSongUpdaterPanel subclasses
set ControlStyles.ResizeRedraw, OptimizedDoubleBuffer, and
AllPaintingInWmPaint through SetStyle in their constructors. The
main form and prompt use the form subclass; title panel, error
accent, progress track, and resize grip use the panel subclass.
No direct ResizeRedraw or DoubleBuffered assignment remains.
Assigned-property audit found no other known protected WinForms
members, and no PowerShell 7-only syntax or cmdlets were found.

Preserved: visible normal centered foreground/taskbar launch,
prompt-first Godot-files behavior with the exact "Do not mention
this again." checkbox, source-current skip without download/
backup/reinstall, previous-version handoff, unknown previous
version full plain-text changelog, Check for Updates, native
accessible controls and sparse announcements, and Win98 style
only for the updater window. The game window remains a normal
Godot window.

Use **Godot 4.7.2 standard** for LakeSong-Godot editing files
(GDScript; no .NET/Mono required). Accessibility guidance:
Princeton OIT Write Accessible Code,
https://oit.princeton.edu/services/digital-accessibility/write-accessible-code
Win98 updater palette:
https://www.color-hex.com/color-palette/1054902
No WCAG certification is claimed.

Test evidence: partner conflict check main db21e5d, 0 open PRs;
backup contents verified; static updater audit 18 passed, 0
failed; Godot import/script checks exit 0; self-test 355 passed,
0 failed, whats_new=4; leak test exit 0, orphans 0 at all 23
samples; localhost multiplayer host/client PASS with shared PIN;
Windows export exit 0, PE32+ x86-64 GUI, exact updater payload
bytes once each in LakeSong.exe. LakeSong.exe: 109740024 bytes,
SHA-256 4a487f3423f67793cecbdc97e256afe2fb4b94a12989214f671bec08829d113e.
Full evidence: TEST_REPORT.md.

Unverified: Windows repaired GUI/prompt construction/rendering,
foreground/taskbar/minimize/restore/maximize, source-current
skip, previous-version handoff, Check for Updates launch/exit/
replacement, speech/audio, AccessKit/NVDA/JAWS/Narrator, partner
playtest/blind playability, in-person LAN, and Windows RAM/exit.
