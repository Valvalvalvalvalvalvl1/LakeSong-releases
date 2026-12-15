# LakeSong v0.9.2

Build 13.

What's new in this update:

- Fixed returning from Options to the main menu.
- Focus and speech now name the same menu entry.
- Keyboard and mouse stay responsive after Options.
- Hidden menus can no longer block the open menu.
- First update asks how many backups to keep.

Windows v0.9.1 evidence: Test speech worked. Screenshots showed
Options at 160% text size, focus reaching Back to main menu
(Escape)., then the main menu announcement "New Game." The game was
reported unresponsive after returning; Task Manager showed Godot at
about 177 MB with low CPU.

Diagnosis: returning from Options was a two-step transition.
`show_panel()` first focused and spoke the destination default
(New Game. or Resume (Escape).), then `_close_options()` silently
moved focus to Options. Synthetic rendered/headless routes reproduced
focus on Options. with the announcement still naming the default.
The old panel choice also used first-visible list order, hidden
full-screen panels lacked explicit mouse-input isolation, hidden
controls could record/speak focus, and an aborted button callable
could leave activation blocked with no watchdog.

Repair: one explicit active panel is normalized before keyboard,
mouse, focus-guard, and activation routing. Hidden panels are
mouse-ignore, cannot retain or record focus, cannot speak, and
cannot activate. Options, Help, What's new, Keybinds, Join,
show-menu, and return-to-menu transitions choose the final entry
atomically and announce that selected entry once. An activation
watchdog recovers an aborted activation after 1000 ms. Escape still
closes one menu level or opens pause in game; H still only toggles
help outside text fields; selected-item speech only is preserved.
The Speech Voice button does not return.

Leak audit: 3 x 100 iterations of main-menu Options Back/Escape
and pause Options Back/Escape (1200 returns), Test speech/Test
sound/Test ping/Test music cues, panel rebuild/open/close, speech,
audio players/streams, timers/tweens, signal connections,
resources, orphan nodes, static/video memory, and Linux RSS/HWM.
Post-warmup slope gates fail continued linear growth. Audio
shutdown prevents late play/boiling calls from creating a second
player pool.

Use **Godot 4.7.2 standard** for LakeSong-Godot editing files
(GDScript; no .NET/Mono required). Accessibility guidance:
Princeton OIT Write Accessible Code,
https://oit.princeton.edu/services/digital-accessibility/write-accessible-code
Win98 updater palette:
https://www.color-hex.com/color-palette/1054902
No WCAG certification is claimed.

Test evidence: partner conflict check main 2f91a22, Latest
v0.9.1, 0 open PRs; backup contents verified; Godot import/script
checks exit 0; self-test 365 passed, 0 failed, whats_new=6; leak
test exit 0, failures=0, orphans=0 at all 26 samples, 1200 Options
returns, post-warmup objects/resources/nodes/RSS/signals/caches
delta 0 and static memory +6508 bytes over 200 iterations;
rendered screenshots exit 0, 13 PNGs, menu return at 100% and
160% owner/spoken Options.; rendered mouse click after return
opened Join; localhost multiplayer host/client PASS with shared
PIN; Windows export exit 0, PE32+ x86-64 GUI, exact updater
payload bytes once each in LakeSong.exe. LakeSong.exe:
109785800 bytes, SHA-256 9986dca8aceaa360dcaaa09ba99634d191b29737bdcd4932ededdb68ed0d74dc. Full evidence:
TEST_REPORT.md.

Backup retention: first update asks Keep latest 1 backup each. /
Keep latest 3 backups each. / Keep backups until manual deletion.
before download/replacement. Each game backup is about 110 MB.
Defer/Escape/X saves no choice and deletes nothing. Pruning only
after successful verified backup-creating update, exact dated
game/LakeSong-Godot backup names only. Change later with
-ChooseBackupRetention or backup_retention in
lakesong-updater-settings.json. Logs rotate at 256 KiB with one
.1 copy.

Freeze audit: Announcement amount. Enter read "normal", music
continued, window/input stopped near 0 CPU. Exact Windows block
not reproduced locally. Working speech/music/audio preserved;
rapid TTS coalesces latest, native TTS interrupt replaces
stop/speak pair, settings saves debounce, focus guard avoids
per-frame recursive recording, capped diagnostics log long
frames/slow TTS/focus changes.

Windows candidate evidence: candidate
LakeSong-0.9.2-13-C02-retention-freeze-1.exe is byte-identical to
LakeSong.exe. The Announcement amount freeze was reported fixed.
Task Manager after cycles showed Godot Engine 155.6 MB. Video
showed responsive Options/Announcement amount cycles with Godot
Engine memory samples 185.3, 187.0, 187.7, 192.5, 190.1, and
187.1 MB, then normal exit with the process gone. Retention prompt
video verified prompt order, deferral reappearance, Keep latest 3
backups each. saved choice, and third-run prompt suppression.
Publication was authorized after this evidence.

Unverified: actual backup pruning after a successful
backup-creating update, AccessKit/NVDA/JAWS/Narrator, partner
playtest/blind playability, and in-person LAN. Sandbox RSS is not
Windows proof.
