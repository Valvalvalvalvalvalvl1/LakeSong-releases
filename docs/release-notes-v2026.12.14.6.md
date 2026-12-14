# LakeSong v2026.12.14.6

Updater GUI window plus game accessibility update. LakeSong.exe:
109516336 bytes, SHA-256 31f9b8fe2add385a7e7d2521ab07ee7ab461ec75587de5e022a7ee85c23cd46a.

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
#8ec582 segmented green loading blocks on a sunken white
track, teal-to-sky title gradient, kept light gray #C0C0C0
body/status/detail areas and gray raised Cancel/title
buttons, black Tahoma text; gold/orange accents only. Checking for Updates / Downloading Updates /
Updating to the most recent version / Launching LakeSong, with
percent and MB text and a Cancel. button. No cmd/PowerShell
console window when launched with LakeSong-Updater.vbs.

Game: AccessKit names/descriptions on panel headings, buttons,
sliders with values, labeled text fields with instructions,
toggle states, keybind entries, inventory have/need counts, and
campfire state; slider focus/adjustment speaks name and value;
logical Tab order, bright focus outline, Escape/help focus
return; specific PIN/address/profile errors; persisted Options
Text size slider (80-160 percent) with scrolling panels.

One-time step for pre-v2026.12.14.3 updaters: extract
LakeSong-Updater.bat, LakeSong-Updater.ps1, and
LakeSong-Updater.vbs over the old updater files once, then run
LakeSong-Updater.vbs. From then on the updater self-updates.

Test evidence: Godot import exit 0; script checks exit 0;
self-test 237 passed, 0 failed; leak test orphans 0; localhost
multiplayer host/client PASS; Windows export exit 0; updater
static checks passed; SHA256SUMS verified. Windows rendering,
speech, updater GUI/screen-reader behavior, NVDA/JAWS/Narrator,
partner playtest, and in-person LAN remain unverified.
