# LakeSong v2026.12.14.7

The updater is now one of the things that updates. No manual
extraction. LakeSong.exe: 109596848 bytes, SHA-256
fd6cf34167bf902ae1b71203d5ddd5535c8865bedee2e2f4cce9b847289e8aea.

What happened with v2026.12.14.6: the old cmd updater downloaded
and launched the new game correctly, but the Win98 popup did not
occur, because updater versions before v2026.12.14.3 only download
LakeSong.exe and cannot update themselves.

Fix in v2026.12.14.7: LakeSong.exe carries the current Win98
updater (LakeSong-Updater.bat, LakeSong-Updater.ps1,
LakeSong-Updater.vbs) embedded as exact bytes. On launch, the game
compares the updater files beside LakeSong.exe with the embedded
copies and installs/updates any that are missing or different,
announcing "Updater updated." once. So the old updater only has to
download this release once; the game installs the Win98 updater on
launch, and the next double-click of LakeSong-Updater.vbs shows the
small Win98 popup loading window with no cmd window and no blue
PowerShell progress bar. New updater bytes are staged, SHA-256
verified, old files are kept as dated .old backups, locked files
finish swapping after the old updater window closes or on next
launch, and failures are announced and logged to
lakesong-updater-install.log without stopping the game.

Accessibility guidance: Princeton OIT Write Accessible Code —
https://oit.princeton.edu/services/digital-accessibility/write-accessible-code
The Princeton OIT points were applied to both the game and the
updater: native controls, name/role/value for screen readers,
keyboard operation with visible focus and managed focus return,
specific errors, sparse status announcements (selected item and
status transitions only, never all screen text), text scaling,
and pause/stop controls for speech and camera motion. No WCAG
certification is claimed. NVDA/JAWS/Narrator behavior and partner
playtesting on Windows remain unverified.

Updater window: Win98 popup loading window, 520x300 centered,
never fullscreen, maximum size capped. Palette
https://www.color-hex.com/color-palette/1054902 — #008689 teal,
#ffd700 gold, #3fb0da sky, #dd6541 orange (error accent),
#8ec582 segmented green loading blocks on a sunken white track,
teal-to-sky title gradient, kept light gray #C0C0C0
body/status/detail areas and gray raised Cancel/title buttons,
black Tahoma text; gold/orange accents only. Checking for
Updates / Downloading Updates / Updating to the most recent
version / Launching LakeSong, with percent and MB text and a
Cancel. button. No cmd/PowerShell console window when launched
with LakeSong-Updater.vbs.

Test evidence: Godot import exit 0; script checks exit 0;
self-test 244 passed, 0 failed (including updater-installer
missing/outdated/current/locked/failure temp-dir tests); leak
test exit 0, orphan nodes 0 at every sample, flat object/node
counts across rebuild cycles, final nodes 613, static memory
54387614 bytes, video memory 0, RSS unmeasurable in the sandbox;
localhost multiplayer host/client PASS with shared test PIN;
Windows export exit 0; exact updater payload bytes verified
inside LakeSong.exe; SHA256SUMS verified. Windows v7 launch,
updater self-install beside the real executable, Win98 popup
after self-install, speech, AccessKit/NVDA/JAWS/Narrator,
partner playtest, and in-person LAN remain unverified.
