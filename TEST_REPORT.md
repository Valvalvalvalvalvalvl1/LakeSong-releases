# LakeSong test report — 2026-12-14

Environment: Godot 4.7.2.stable.mono.official (Linux x86_64) on the build
machine, GDScript only. Evidence levels are kept separate: code presence,
parsing, headless tests, rendered screenshots, untested areas.

## Commands and results

Import:
`godot --headless --path . --import` → exit 0, 0 script errors.

Parse checks (each exit 0, no warnings shown):
`godot --headless --path . --check-only --script scripts/core.gd`
`godot --headless --path . --check-only --script scripts/audio.gd`
`godot --headless --path . --check-only --script scripts/main.gd`

Self-test: `godot --headless --path . -- --selftest` → exit 0.
Final lines: `PASS speech voice setting persists` /
`SELFTEST RESULT: 41 passed, 0 failed`.
Coverage: inventory add/take/describe, full campfire route (build, light,
place pot, add puffballs and water, cook timer completion, eat), refusal
cases, save/load round-trip (inventory, campfire, removed nodes, placed
blocks), four menu buttons with terminal punctuation and connected signals,
world surface checks, compass, procedural audio stream count, menu speech
limited to title plus focused item, announcement-log dedupe and rotation
at the 50-entry cap, sonar always naming the partner, spoken-map
landmarks, selectable help and GPS entries, firestarter/torch crafting
with refusal, and speech-voice setting persistence.

Two-process direct connection (localhost):
`godot --headless --path . -- --mp-host` and `-- --mp-client` →
host exit 0, client exit 0.
Host log: `MPTEST HOST PASS chat and gather received dry_grass=1`.
Client log: `MPTEST CLIENT PASS inventory synced dry_grass=1`.
Note: ENet (UDP) was tried first and failed in this sandbox because UDP
sends return "Operation not permitted" (verified with a Python UDP loopback
test; TCP loopback works). Transport was switched to WebSocket (TCP), still
direct host/join by IP and port. The ENet failure is an environment limit,
not evidence about ENet on user machines.

Screenshots: `xvfb-run godot --path . --resolution 1280x720 -- --shots`
→ exit 0, five 1280x720 PNGs in `screenshots/` (menu, clearing, lake,
forest, camp), each `err=0`. Rendering fell back to OpenGL/llvmpipe under
Xvfb. Menu, clearing, lake, and camp images were visually inspected during
the build; two defects found and fixed (panel layout, washed-out palette).
Final visual-comfort judgment belongs to the user.

Windows export: `godot --headless --path . --export-release "Windows Desktop" ./LakeSong.exe`
→ exit 1. Reason: export templates absent
(`~/.local/share/godot/export_templates/4.7.2.stable.mono/windows_release_x86_64.exe`
not found). Official templates archive is 1,281,349,702 bytes; not
downloaded for usage economy. No .exe produced. Preset is configured.

## Backups (each verified with `unzip -l`)

- `backups/lakesong-stage1-2026-12-14.zip` — menu/world/speech code, parse-clean.
- `backups/lakesong-stage2-2026-12-14.zip` — after self-test 31/31.
- `backups/lakesong-stage3-2026-12-14.zip` — after multiplayer test pass.
- `backups/lakesong-final-2026-12-14.zip` — project, docs, screenshots.
- `backups/lakesong-pre-parity-2026-12-14.zip` — before the space-to-Godot
  parity repair (8 files, verified with `unzip -l`, exit 0).
- `backups/lakesong-parity-2026-12-14.zip` — after the parity repair.

## Untested / unverified

- Windows .exe: not exported (templates missing). Main-menu buttons in an
  exported build are unverified; menu logic is verified headless and in
  rendered screenshots only.
- Built-in speech on Windows: code uses DisplayServer TTS with a no-voice
  guard; this Linux machine has no TTS voice, so speech output itself is
  unheard and unverified.
- Partner playtest: not done. Blind playability is not claimed.
- Joining from separate networks: untested; port forwarding or VPN may be
  required. Localhost two-process connection is verified.
- Long-session behavior, disconnect mid-cooking, and save compatibility
  across future versions: untested.

## Parity repair — 2026-12-14

The space test version received fixes the Godot build lacked. Ported to the
Godot build: sonar always names the partner first; help entries selectable
and spoken one at a time instead of one read-all announcement; main menu
speaks title plus focused item only; announcement log records all speech
including menus, dedupes consecutive repeats, rotates at 50 entries, and is
reviewable entry by entry (J); GPS panel (G) and spoken map (M); repeat
last announcement (L) and stop speech (K); speech voice selection with
persistence, plus stop-speech control in Options; button selection speech
on mouse hover as well as keyboard focus; crafting inside the inventory
screen with firestarter and torch recipes, have/need counts, and spoken
refusals; scrolling panels; focus restored to the same entry after
inventory/campfire rebuilds instead of jumping to the first button.

Verification after the repair, Godot 4.7.2 standard build: import exit 0
(after removing a stale mono-build `.godot` cache that made the standard
build abort import with exit 134; the cache regenerates), `--check-only`
exit 0 on all three scripts, self-test exit 0 with 41 passed and 0 failed,
two-process localhost connection host exit 0 and client exit 0 with
`MPTEST HOST PASS` and `MPTEST CLIENT PASS`, screenshots rendered exit 0
(five 1280x720 PNGs; menu inspected after fixing a collapsed scroll panel
found in the first rendered check).

Still unverified: Windows .exe and its menu buttons (export templates
absent), built-in speech audibility and voice list on Windows, partner
playtest, separate-network joining, and visual comfort judgment by the
user. Headless and rendered checks do not establish blind playability.

## Windows export — 2026-12-14

User authorized installing export templates and exporting. The project is
GDScript-only, so the standard (non-mono) Godot 4.7.2 editor
(4.7.2.stable.official.ed1daf0bf, 77,860,424-byte official Linux zip) and
official standard export templates were used instead of the mono build,
giving a single .exe with no .NET dependency. Templates archive
Godot_v4.7.2-stable_export_templates.tpz: 1,281,349,702 bytes, curl
exit 0, installed to ~/.local/share/godot/export_templates/4.7.2.stable/
(version.txt: 4.7.2.stable). Preset changes: binary_format/architecture
x86_64, binary_format/embed_pck=true, application/modify_resources=false,
exclude_filter="screenshots/*".

Export command: Godot_v4.7.2-stable_linux.x86_64 --headless --path .
--export-release "Windows Desktop" ./LakeSong.exe → exit 0, final log
lines "[ 74% ] savepack | Storing File: res://project.binary" and
"[ DONE ] savepack" (export.log). Result: LakeSong.exe,
109,330,904 bytes, PE32+ executable (GUI) x86-64 for MS Windows,
SHA-256 346556a10e148d27ed9d6ec542af3878d7992ed6ad873cfeadf06d28a5d302e1.
Self-test rerun after export: exit 0, SELFTEST RESULT: 41 passed, 0 failed.

Export success only: the .exe has not been run on Windows. Menu buttons,
built-in speech audibility/voices, and separate-network joining in the
exported build remain unverified pending user/partner testing.

## Pot softlock fix + jug + help key — 2026-12-14

User testing of LakeSong.exe reported a softlock when the pot went on the
campfire before water was added. Fix: campfire menu in every pot state
(pot/cooking/done) offers Empty pot and Remove pot from campfire plus
Close; water and puffballs add in any order; emptying returns uncooked
ingredients; removing returns the pot to shared inventory with the fire
still lit; a burned-down fire returns the pot to shared inventory.
Jug added: empty jug at camp, replacement craftable in the inventory
screen for two stone with spoken have/need refusal. At the lake shore (F):
empty jug fills first, otherwise the pot fills directly; a full jug pours
into a pot already on the campfire and returns empty. Jug empty/full state
shows in inventory readout and status readout; jug is a shared-inventory
item, so save/load and multiplayer sync carry it. Startup speech: main
menu announces "LakeSong main menu. New Game. Press H for help." and game
start announcement also contains "Press H for help."; both spoken and
logged, no read-all.

Evidence, standard Godot 4.7.2: pre-fix backup
backups/lakesong-pre-pot-softlock-fix-2026-12-14.zip verified openable
(20 files). Import exit 0; --check-only exit 0 on core/audio/main, no
script/parse errors. Self-test exit 0: SELFTEST RESULT: 63 passed,
0 failed (22 new checks: pot-first-no-water route to finished soup,
remove/empty recovery, burn-down pot return, pot panel recovery options,
direct pot fill, jug fill/pour into dry pot on fire, craft jug refusal
and success, help-key phrase spoken and logged). Two-process localhost
MP: host exit 0, client exit 0, MPTEST HOST PASS / MPTEST CLIENT PASS.
Note: MP pair initially timed out with the previous 109 MB .exe inside
the project folder and a pre-existing save; identical code passed in a
clean copy, and the canonical pair passed after moving the old .exe out
and clearing the test save. Re-export exit 0, final lines
"[ 74% ] savepack" / "[ DONE ] savepack" (export.log). New LakeSong.exe:
109,336,072 bytes, PE32+ x86-64 GUI for MS Windows, SHA-256
03c4d32fc6c125d097f365ee5b610b7414d463062f2df41b95e996c88b54586e.

Still unverified: running the new .exe on Windows, menu buttons and
built-in speech in the exported build, partner playtest, separate-network
joining. Export success is not Windows runtime verification.

## Join cancel + LAN PIN discovery + memory leak check — 2026-12-14

User reports: Join Game -> Join had no way to cancel; LakeSong took a
huge chunk of RAM. LAN multiplayer wanted with one instance per computer.

Join cancel: join screen and connecting/searching states always offer
Cancel Join.; Escape cancels from anywhere on the join screen including
with address/PIN field focused (_input before GUI). Cancel aborts the
pending peer/search socket, returns to the main menu focused on
Join Game., speaks/logs "Join cancelled." Timeout (20 s) and connection
failure return the same way with spoken reason. No stuck connecting
screen.

LAN PIN discovery: host binds "*" (all interfaces, verified listening
*:47770), generates a 6-digit PIN, speaks/logs LAN address + port +
digit-spaced PIN at hosting and in status readout (T). Host broadcasts
"LAKESONG1|<pin>|<port>" UDP broadcast to 255.255.255.255:47771 once per
second until partner auth succeeds, hosting ends, or cancel. Join with
PIN. binds UDP 47771, searches, matches PIN, connects to discovered
host; wrong-PIN host and no-host timeouts speak guidance and return to
menu. Manual Join by Address. (IP/port/PIN) remains secondary. Host
validates presented PIN before admitting (pending-auth 5 s deadline);
discovery match alone is not auth. Note: PIN travels in the LAN
broadcast, so PIN is a joining convenience/check, not secrecy from LAN
sniffers.

Evidence: import exit 0; --check-only exit 0 core/audio/main; self-test
exit 0, SELFTEST RESULT: 90 passed, 0 failed (join cancel/timeout/
failure/Escape, PIN format/codec/validation, cancel during search,
manual fallback). Two-process localhost MP from a clean client copy
(editor project lock blocks a second editor instance on the same project
folder; exported builds do not have that lock): host exit 0 MPTEST HOST
PASS, client exit 0 MPTEST CLIENT PASS, with PIN auth ok=true. Wrong PIN
live test: host present_pin ok=false, client never entered. Discovery
live test in this sandbox: client bind err=0 on UDP 47771, broadcast not
received (UDP blocked in sandbox, as with earlier ENet failure), MPTEST
timeout. LAN discovery therefore NOT confirmed; in-person LAN test by
user+partner remains required. Firewall: allow private-network UDP
47771 + TCP 47770.

Memory leak check (-- --leaktest, standing pre-delivery route: 300 panel/
menu/speech cycles, 150 state rebuilds, 60 cooking+chat cycles, 50
discovery start/stop+search-cancel cycles, chat/speech/audio phases;
Performance object/resource/node/orphan counts + static/video memory).
Before repair: baseline objects 3230, static_mem 43,384,466; state
rebuilds drove static_mem to 72,587,188 (+18.5 MB over rebuild cycles);
final static_mem 73,000,212. Root causes: every state change recreated
all interactable/placed/campfire nodes with fresh meshes/materials;
chat log unbounded; TTS voice list fetched per utterance; Forward+
renderer, 4x MSAA, 4-split shadows.
Repairs: cached meshes/materials, diff-based visual refresh (unchanged
nodes kept), campfire visual rebuilt only on state change, chat capped
at 100 lines, TTS voices cached, HUD text only on change, Engine.max_fps
60, Compatibility renderer, 2x MSAA, single-split shadows.
After repair headless: baseline objects 2527, static_mem 36,200,251;
state rebuild cycles flat at 46,952,493 across all three cycles;
discovery cycles flat (objects 2807 -> 2806); orphans 0 throughout;
final static_mem 47,512,765. Audio playback objects are transient and
free after playback (3007 -> 2828 after 2 s). Announcement log capped
at 50 throughout.
Rendered (Xvfb, editor binary, software rendering): video_mem flat after
warmup, 71,699,213 before renderer change -> 57,012,029 after (-20%);
baseline video_mem 66,497,685 -> 41,101,125. Peak RSS sampled externally
749,152 KB before / 772,440 KB after — dominated by editor binary +
llvmpipe software rendering in this sandbox, not representative of the
exported .exe on Windows; single-instance Windows RAM remains to be
confirmed by user testing. Screenshots re-rendered after renderer change
and inspected: clearing view essentially unchanged.
Limits: Linux headless/rendered checks cannot prove Windows RAM, TTS, or
LAN behavior. No unbounded growth found after repair in tested routes.

Re-export exit 0, final lines "[ 74% ] savepack" / "[ DONE ] savepack"
(export.log). New LakeSong.exe: 109,348,376 bytes, PE32+ x86-64 GUI for
MS Windows, SHA-256
7607d7923636d83cd0d4821e637f008b34e1f314c229aecff0c7a56e89fefe49.
Backups: lakesong-pre-join-cancel-fix-2026-12-14.zip (920,269 bytes,
20 files, verified openable) before edits;
lakesong-join-cancel-lan-pin-leak-fix-2026-12-14.zip after edits
(source/docs; .exe not inside).
Still unverified: running the new .exe on Windows, Windows RAM footprint,
built-in speech, in-person LAN discovery/PIN join, partner playtest.

## Facing-loop fix — 2026-12-14

User report: loops "facing camp-" while soup is cooking.
Root cause: _update_faced embedded fire.describe() in the campfire
faced label; during cooking describe() contains the seconds-left
countdown, so the label changed every second and re-announced
"Facing campfire. Soup cooking..." with interrupting speech,
truncating itself each second. Same-pattern audit found "Blocked."
announced every frame while pushing into an obstacle (verbose level).
Fixes: faced speech keyed on target identity with a stable label
("campfire"), only on movement/turn/interaction change, suppressed
while any panel owns focus; announce() drops identical text inside a
4 s cooldown (direct speak() for focused buttons/readouts unaffected);
cooking progress is one non-interrupting halfway note plus start and
ready events (was every 15 s interrupting).
Evidence: import exit 0; --check-only exit 0 core/audio/main; self-test
exit 0, SELFTEST RESULT: 94 passed, 0 failed, including simulated full
60 s cook facing campfire with per-tick panel/HUD refresh:
COOKSPEAK facing=1 progress=1 ready=1, log exactly ["Facing
campfire.", "Soup cooking. About 30 seconds left.", "The puffball
mushroom soup is ready. 4 servings."]; identical-announcement dedupe
and no-facing-speech-with-panel-open checks pass. Leak test exit 0:
objects 2527 baseline, state rebuilds flat static_mem 46,969,108
across cycles, orphans 0 throughout, final static_mem 47,529,368, log
capped at 50. Two-process localhost MP (clean client copy,
LAKESONG_MP_PIN set): host exit 0 MPTEST HOST PASS, client exit 0
MPTEST CLIENT PASS, PIN auth ok=true.
Re-export exit 0, final lines "[ 74% ] savepack" / "[ DONE ] savepack".
New LakeSong.exe: 109,350,008 bytes, PE32+ x86-64 GUI for MS Windows,
SHA-256 9c36d2f177952d371657e9fed92e4d2cbdbab0fa7ea42a6b79083c2a3b93f165.
Backups: lakesong-pre-facing-loop-fix-2026-12-14.zip (1,003,997 bytes,
23 files, verified openable) before edits;
lakesong-facing-loop-fix-2026-12-14.zip after edits (source/docs;
.exe not inside).
Still unverified: Windows TTS behavior/RAM, in-person LAN
discovery/PIN join, partner playtest.

## Speech toggle vs stop-current fix — 2026-12-14

User report: "Stop speech setting does not stop speech permanently when
toggled. If it's intended to temporarily stop the narration, then make
it into a keybind. If it's intended to be a toggled setting, make it
into a toggled setting."
Audit: Options "Stop speech." button and K key both called a temporary
tts_stop(); no persistent speech on/off setting existed. The button in
Options read as a setting but behaved as a momentary interrupt.
Fixes, clearly separated:
- Persistent Options toggle "Speech: On." / "Speech: Off."
  (speech_enabled, saved in lakesong_settings.cfg, restored on launch).
  Off immediately stops current TTS and clears the queue
  (DisplayServer.tts_stop), and speak() then records text to the
  announcement log/HUD label only — no built-in utterance for menus,
  facing, events, readouts, or Test speech until turned On. Turning
  Off logs/shows "Speech off." without speaking it; turning On speaks
  "Speech on."
- Temporary keybind K, labelled "Stop current speech (K)." in Options
  and help: interrupts current utterance/queue only, setting unchanged;
  next announcement speaks normally when Speech is On, stays silent
  when Off. K works in menus/panels/in game, except while typing in a
  text field (chat/address/port/PIN keep the letter K).
- Ambiguous "Stop speech." label removed everywhere (code, help, README).
Evidence: import exit 0; --check-only exit 0 core/audio/main; self-test
exit 0, SELFTEST RESULT: 109 passed, 0 failed (15 new speech-control
checks: toggle/stop-current labels present, ambiguous label absent,
test speech speaks when On, Off not spoken but logged/shown, Off blocks
speak/announce/test-speech, Off persists across settings reload, K
while Off stays Off and silent, On announced, K while On keeps setting
and next announcement speaks; SPEECHCTL spoken_count=91 enabled=true).
Utterance acceptance counted in speak() before the headless return, so
headless evidence covers the gate, not audible Windows TTS.
Leak test exit 0: baseline objects 2530, state-rebuild cycles flat
static_mem 47,049,968 across all three cycles, orphans 0 throughout,
final static_mem 47,610,372, log capped at 50. Two-process localhost MP
(clean client copy, LAKESONG_MP_PIN set): host exit 0 MPTEST HOST PASS,
client exit 0 MPTEST CLIENT PASS, PIN auth ok=true.
Re-export exit 0, final lines "[ 74% ] savepack" / "[ DONE ] savepack".
New LakeSong.exe: 109,352,088 bytes, 2026-12-14 13:32 CST, PE32+
x86-64 GUI for MS Windows, SHA-256
dc92dc5aa84aaf98eac886235db1d7b6049b84487c9f6f36edcf0b72656ec8c0.
Backups: lakesong-pre-speech-toggle-fix-2026-12-14.zip (1,005,826
bytes, 23 files, verified openable) before edits;
lakesong-speech-toggle-fix-2026-12-14.zip after edits (source/docs;
.exe not inside).
Still unverified: Windows TTS behavior/RAM, in-person LAN
discovery/PIN join, partner playtest.

## Boiling progress sound — 2026-12-14

User direction: ticking countdown treated like a loading sound; boiling
water gradually getting faster as closer to done, stopping when complete.
Implementation: one reused positional AudioStreamPlayer3D at the campfire
plays a 4-second seamless procedural loop (filtered-noise wash plus
deterministic bubble chirps synthesized in code; no recorded/generated
audio assets). Pitch scale rises smoothly 0.72 -> 1.70 with cooking
progress, so effective bubble rate rises 5.04 -> 8.47 (halfway) ->
11.85 bubbles/second near done; volume scale rises 0.55 -> 1.0 under the
existing sound-volume setting, with inverse-distance attenuation.
_sync_cooking_sound() is the single idempotent gate, called every frame
and on state refresh/multiplayer sync; only real transitions start/stop,
so refreshes and state broadcasts cannot stack duplicate loops. Clients
count down locally between host broadcasts to drive the rate; completion
and cancellation still come from host state. Stops on complete, empty
pot, remove pot, fire burn-out, menu exit, disconnect return, and tree
exit. Speech Off and Stop current speech (K) do not silence it. Sparse
halfway/ready speech unchanged; no spoken countdown loop. Help entry
describes the boiling speedup.
Evidence: import exit 0; --check-only exit 0 core/audio/main; self-test
exit 0, SELFTEST RESULT: 124 passed, 0 failed (15 new boiling checks:
rate/pitch/volume monotonic, loop mode, help text, starts once across 30
refresh/sync cycles, campfire position, pitch rises with progress,
Speech Off + K do not stop it, stops on complete/empty/remove/fire-out/
menu/disconnect; BOIL rate_start=5.04 rate_mid=8.47 rate_near=11.85
pitch_start=0.72 pitch_mid=1.21 starts=6 stops=6 active=false).
Leak test exit 0: baseline objects 2537, state rebuilds flat static_mem
47,376,827 across cycles, cooking cycles boiling starts/stops
20/20 -> 40/40 -> 60/60 with audio_children fixed at 11, orphans 0
throughout, final static_mem 48,383,915, log capped at 50.
Two-process localhost MP (clean client copy, LAKESONG_MP_PIN set): host
exit 0 MPTEST HOST PASS, client exit 0 MPTEST CLIENT PASS, PIN auth
ok=true.
Re-export exit 0, final lines "[ 74% ] savepack" / "[ DONE ] savepack".
New LakeSong.exe: 109,372,568 bytes, 2026-12-14 13:35 CST, PE32+
x86-64 GUI for MS Windows, SHA-256
9baab1d990eefd4f8de8b59d09a6c5da8fe85e2e89d54595a649d3b8b9ef1477.
Backups: lakesong-pre-boiling-sound-2026-12-14.zip (1,008,304 bytes,
23 files, verified openable) before edits;
lakesong-boiling-sound-2026-12-14.zip after edits (source/docs;
.exe not inside).
Still unverified: Windows audibility of the boiling loop, Windows
TTS/RAM, in-person LAN discovery/PIN join, partner playtest.

## Focus-loss / rapid Enter fix — 2026-12-14

User report: hitting Enter too fast deselects the entire menu and the
menu must be clicked to re-access it; then keyboard access to the menu
was lost entirely. Treated as a keyboard-access softlock.
Root cause: inventory/campfire/log panel rebuilds queue-freed the
focused button, and deferred focus restore could re-focus the dying
button with the same text; when it freed a frame later, focus became
null with no keyboard recovery. Rapid Enter could also activate the
dying button again or chain into the next entry after a transition.
Fixes:
- Rebuilds mark removed controls dying (disabled, unfocusable,
  mouse-ignored, excluded from entry lists) and restore focus
  synchronously to the live replacement entry, preserving the same
  entry or nearest index, never jumping to the top unexpectedly.
- Focus guard every frame: while a menu/panel is open, null/invalid/
  outside-panel focus recovers to the intended entry, spoken once.
  Any key press (arrows, Tab, Enter, Escape, H, or any other key)
  recovers focus immediately in _input before GUI handling; an Enter/
  Space recovery press does not also activate. No panel at menu level
  restores the main menu. Initial/return menu focus is guaranteed
  (launch, show_menu, join cancel/timeout/failure, help/options back).
- Rapid Enter lock: 180 ms after any activation that changes the open
  panel or focused entry, plus same-entry debounce and re-entry/dying/
  disabled guards. Rapid Enter/Escape after Resume/Close/chat submit
  does not reopen chat/pause. Deliberate presses after the lock work.
- Escape works from every panel including text fields (join cancel,
  options back, help back, in-game close). H opens help from the main
  menu and Escape returns to the menu focused. PIN/address fields
  submit on Enter with the same lock.
Evidence: import exit 0; --check-only exit 0 core/audio/main; self-test
exit 0, SELFTEST RESULT: 152 passed, 0 failed (28 new focus checks:
null-focus injection in menu, join, options, pause, campfire,
inventory, chat, help, GPS, and log panels recovered by any key and
by the frame guard to the intended entry; menu focus guaranteed from
null; Enter recovery without activation then Enter activates; H/Escape
help round trip; real arrow dispatch and arrow-from-null recovery;
20x rapid Enter bursts in menu-to-options, options toggle, join
cancel, inventory craft (exactly one craft), campfire build/light (no
chaining), help, GPS, clear log (exactly once), and pause Resume, with
focus valid inside the panel after every burst and after dying buttons
freed; rapid Enter/Escape after Resume/close does not reopen chat/
pause, deliberate Enter/Escape after the lock works;
FOCUSGUARD recoveries=23).
Leak test exit 0: baseline objects 2537, state rebuilds flat
static_mem 47,597,317 across cycles, orphans 0 throughout, final
static_mem 48,604,261, log capped at 50. Two-process localhost MP
(clean client copy, LAKESONG_MP_PIN set): host exit 0 MPTEST HOST PASS,
client exit 0 MPTEST CLIENT PASS, PIN auth ok=true.
Re-export exit 0, final lines "[ 74% ] savepack" / "[ DONE ] savepack".
New LakeSong.exe: 109,384,552 bytes, 2026-12-14 13:43 CST, PE32+
x86-64 GUI for MS Windows, SHA-256
3d0f329ce1f114187d8da1abf21246b3393fff29e760f41017097161c093b21f.
Backups: lakesong-pre-focus-loss-fix-2026-12-14.zip (1,012,064 bytes,
23 files, verified openable) before edits;
lakesong-focus-loss-fix-2026-12-14.zip after edits (source/docs;
.exe not inside).
Still unverified: Windows focus behavior, Windows TTS/RAM, in-person
LAN discovery/PIN join, partner playtest.

## Escape/H key-scope and keybind audit — 2026-12-14

User rule: Escape should only close menus and open the menu that has
Save and Exit. H should only apply to the help menu. Correction:
no keybind confusion is the priority; each key has one clear purpose,
context differences only where standard/unambiguous, help list matches
actual bindings exactly, focus recovery adds no hidden side effects
beyond the key's stated purpose. Button labels secondary, only where
a label states a keybind.

Keybind audit (one purpose each):
- W/A/S/D move; Q/Left and E/Right turn (documented pair); Up/Down look
  in game, move menu selection in menus; Left/Right adjust a focused
  slider in menus.
- Space jump in game, activate selected item in menus. Enter opens chat
  in game, activates selected item in menus, submits text fields.
  Tab moves menu selection, sonar scan in game; N also sonar (documented
  pair). Arrows/Tab/Enter/Space context differences are standard.
- F interact/gather/open campfire menu. R place block. X remove placed
  block. V change selected block. G GPS panel. M spoken map. J
  announcement log. L repeat last announcement. K stop current speech
  (temporary; types K in text fields). I inventory/crafting. T status.
  C camp direction. P partner direction. B partner beacon on/off.
- Escape only: closes the open menu one level (join cancel, options
  back to its origin entry, help back to prior panel/entry, inventory,
  campfire, GPS, log, chat, pause resume); in game with no menu open,
  opens pause menu with Resume (Escape), Options, Save game, Save and
  exit to menu; at main menu, no-op with focus kept. Escape never does
  anything else, including from text fields and after focus loss.
- H only: toggles help open/closed from main menu, in game, and over
  any open panel, returning to the prior panel and entry on close;
  types the letter H in text fields; does nothing else, including
  after focus loss (recovery press opens/closes help only).
- Focus recovery: next key first restores selection, then does only
  that key's stated job; Enter/Space recovery does not also activate.
- Keybind-labelled buttons state their key and do exactly the same
  action: Help (H), Cancel Join (Escape), Resume (Escape), Close help
  (H or Escape), Close chat/GPS/announcement log/campfire menu/
  inventory (Escape), Stop current speech (K), Back to main/pause menu
  (Escape). Ambiguous bare Exit/Back/Close labels removed; main menu
  uses Exit game, pause uses Save game and Save and exit to menu.
  Duplicate join Back button (same action as Cancel Join) removed.

Evidence: import exit 0; --check-only exit 0 core/audio/main; self-test
exit 0, SELFTEST RESULT: 176 passed, 0 failed (24 new key-scope checks:
Escape main-menu no-op, H open/close return entry, options one-level
return, join H/Escape/text-field H, Escape closes inventory/campfire/
GPS/log/chat/pause, H returns to prior panel/entry, pause-options
one-level return, Escape in game opens Save/Exit pause focused, H in
game, focus-lost Escape/H no extra side effects, keybind labels present,
ambiguous labels absent, help list names every bound key;
KEYSCOPE pause_labels=["Resume (Escape).", "Options.", "Save game.",
"Save and exit to menu."]).
Leak test exit 0: baseline objects 2543, state rebuilds flat
static_mem 47,868,528 across cycles, orphans 0 throughout, final
static_mem 48,875,472, log capped at 50. Two-process localhost MP
(clean client copy, LAKESONG_MP_PIN set): host exit 0 MPTEST HOST PASS,
client exit 0 MPTEST CLIENT PASS, PIN auth ok=true.
Re-export exit 0, final lines "[ 74% ] savepack" / "[ DONE ] savepack".
New LakeSong.exe: 109,389,992 bytes, 2026-12-14 13:46 CST, PE32+
x86-64 GUI for MS Windows, SHA-256
49c594adc6c4938d610068179bcbb0abc7e7f99961726729239645beb6227124.
Backups: lakesong-pre-key-scope-fix-2026-12-14.zip (1,018,509 bytes,
23 files, verified openable) before edits;
lakesong-key-scope-fix-2026-12-14.zip after edits (source/docs;
.exe not inside).
Still unverified: Windows focus/key behavior, Windows TTS/RAM,
in-person LAN discovery/PIN join, partner playtest.

## Rock clipping / stuck + gather crash investigation — 2026-12-14

User reports: got stuck clipping in the rocks; game crashed not long
after gathering firewood after getting stuck; crash not replicable.

Root cause (stuck): movement used a point player with a 0.75 blocked
radius around tree/stone centres and no escape once inside that
radius — every move staying inside was refused, so the player wedged.
Terrain collision also used floor() cells while voxel cubes are
centred on integer coordinates, putting collision half a block away
from the rendered rock/terrain. Placed blocks and berry bushes had
no horizontal collision at all; campfire ring had none either.

Fix: player cylinder (radius 0.35, height 1.7) against oriented-box
solids for rocks (steppable), trunks, bushes, campfire, placed
blocks (steppable), and steep terrain cells; cell lookup matches
rendered voxel centres; substepped movement (0.05 steps) with axis
sliding at any approach angle/speed/frame rate; moves that reduce
existing penetration are always allowed; automatic depenetration to
nearest free space (on top of the solid or sideways within 4 m),
spoken once with a 4 s announce cooldown, checked every frame and
on save load, state sync, and state change. Saved player position is
now restored on host continue (validated/clamped) and depenetrated.
Placing a block inside a rock/trunk/bush/campfire/steep cell is
refused with the occupier named, inventory kept.

Crash investigation: gather path audited (node removal/rebuild, faced
target invalidation — now cleared after gather, inventory/state
broadcast, audio/TTS, rapid/repeat F, gathering while overlapping,
last node, autosave flush). No crash reproduced. One real leak found
by the new gather/movement soak: resetting world data leaked a full
set of visual holder nodes per save-load/new-game cycle (+192 nodes
per cycle); holders are now freed before reset. Hardening: crash log
ring buffer (last 40 action names only; no chat text, PIN, or
addresses) flushed to user://lakesong_crash_log.txt on gather/state
changes, clean-exit marker written on exit, previous unclean session
detected at launch, location stated in help.

Evidence: import exit 0; --check-only exit 0 core/audio/main;
self-test exit 0, SELFTEST RESULT: 195 passed, 0 failed (19 new
checks: rock approaches 192/192 across 8 stones x 8 angles x 3 step
sizes with escape route in some direction, jump/land on/near every
rock, tree/bush/campfire solid with slide escape, forced-overlap
depenetration from rock/campfire/placed block spoken, sync placed
block onto player, place-block-inside-rock refusal, save/load inside
rock recovery, gather every node repeatedly, used-up/last node,
rapid F firewood bounded, crash log flushed without PIN/chat,
2000-step movement/gather/menu soak, orphans 0).
Leak test exit 0: gather/movement soak cycles flat at objects 2579,
nodes 546, orphans 0, static_mem ~48.33 MB across 3 cycles; final
objects 2617, nodes 546, orphans 0, log capped at 50.
Two-process localhost MP (clean client copy, PIN set): host exit 0
MPTEST HOST PASS, client exit 0 MPTEST CLIENT PASS, PIN auth ok=true.
Re-export exit 0, final lines "[ 74% ] savepack" / "[ DONE ] savepack".
New LakeSong.exe: 109,405,304 bytes, 2026-12-14 14:00 CST, PE32+
x86-64 GUI for MS Windows, SHA-256
5cfa5905593ec4c25e8d9792a5630ec99b0fa414cd18e4d32df4f5b09fe144e9.
Backups: lakesong-pre-rock-clipping-fix-2026-12-14.zip (1,022,148
bytes, 23 files, verified openable) before edits;
lakesong-rock-clipping-fix-2026-12-14.zip after edits (source/docs;
.exe not inside).
Still unverified: Windows collision/crash behavior, Windows TTS/RAM,
in-person LAN discovery/PIN join, partner playtest. The reported
crash remains unreproduced; if it recurs, lakesong_crash_log.txt in
the user folder holds the last actions before the close.

## v2026.12.14.2 exit-leak + updater-pause repair (2026-12-14)

Reproduced with `--headless --verbose -- --selftest`: exit 0 but
`WARNING: 2 ObjectDB instances were leaked at exit`, leaked
AudioStreamWAV + AudioStreamPlaybackWAV (refcount 1 each), orphan
StringName Master. Root cause: a player still playing at quit; the
audio server holds its playback past ObjectDB cleanup. Stopping in
`_exit_tree` alone did not fix it (verified, same 2 leaks).

Fix: `LakeAudio.shutdown()` stops all players/boiling and nulls
streams + clears stream cache; single `_quit_clean(code)` exit route
(menu Exit, window close via auto_accept_quit=false +
NOTIFICATION_WM_CLOSE_REQUEST, MP/selftest/leaktest/shots) calls
shutdown, waits 2 frames + 0.05s, then quits. New selftest check:
audio shutdown clears players and streams for clean exit.

Evidence (Godot 4.7.2 standard):
- Import exit 0, 0 script/parse errors.
- --check-only exit 0 on core/audio/main.
- Verbose selftest exit 0: SELFTEST RESULT 196 passed, 0 failed;
  no leaked instances, no orphan StringName in exit log.
- Verbose leaktest exit 0: LEAKTEST DONE, orphans=0 throughout,
  gather/movement soak flat objects=2579 nodes=546, final
  objects=2617 static_mem=48456911, no leaked instances at exit.
- Localhost MP PIN: host exit 0 MPTEST HOST PASS, client exit 0
  MPTEST CLIENT PASS, present_pin ok=true, no leaked instances.
- Export exit 0, final lines savepack / [ DONE ] savepack.
- LakeSong.exe 109,406,928 bytes, 2026-12-14 14:27 CST,
  SHA-256 9bcf9d5c2cfb4de96c3931e9d4e338b304c7977e323109a39a3e427d426c63f7.

Updater: bat pauses only on nonzero exit or -CheckOnly; success
closes cleanly. Ps1 launches game with stdout/stderr redirected to
lakesong-launch.log / lakesong-launch-error.log beside the exe, so
Godot console output no longer interleaves; errors are preserved
in the error log, not hidden. Hash verify, dated backup,
replace-after-verify, failure-untouched behavior unchanged.
Windows updater run of v2 remains unverified until run on Windows;
v1 no-update path was verified by user screenshot 2026-12-14.

## v2026.12.14.3 updater self-update + progress output (2026-12-14)

Updater-only release. LakeSong.exe unchanged from v2026.12.14.2:
109,406,928 bytes, SHA-256
9bcf9d5c2cfb4de96c3931e9d4e338b304c7977e323109a39a3e427d426c63f7.
No game code changes.

Evidence prompting the fix: user Windows screenshots showed the
v2026.12.14.1 -> v2026.12.14.2 update succeeding (download verified,
previous version backed up as LakeSong-backup-2026-12-14-143325.exe,
updated, launched), but with blue PowerShell "Writing web request"
progress bars and pause text interleaved with Godot output, and the
updater files themselves did not self-update.

Fix:
- $ProgressPreference = 'SilentlyContinue' suppresses PowerShell
  progress bars; updater prints clear text lines only.
- Self-update: each run except -CheckOnly downloads the latest
  LakeSong-Updater.zip, clears stale staging, extracts to a staging
  folder, verifies LakeSong-Updater.bat/.ps1 exist, are nonempty,
  and contain expected updater markers, detects already-current
  updater by SHA-256, and stages verified files as
  LakeSong-Updater.bat.new / LakeSong-Updater.ps1.new. The .bat
  swaps both .new files in (ps1 first, bat last) on its final line
  after the .ps1 exits, then exits without reading further lines
  from the replaced .bat. Self-update failure removes staging,
  leaves current updater files untouched, reports plainly, and the
  game update still proceeds.
- One-time manual step: updater versions before v2026.12.14.3
  cannot self-update. Extract LakeSong-Updater.bat and
  LakeSong-Updater.ps1 from the v2026.12.14.3 LakeSong-Windows.zip
  (or LakeSong-Updater.zip) over the old updater files once; from
  v2026.12.14.3 onward self-update is automatic.
- Unchanged: exe SHA-256 verification, dated exe backup,
  replace-after-verify, failure leaves exe untouched, pause only on
  failure or -CheckOnly, game output redirected to
  lakesong-launch.log / lakesong-launch-error.log.

Static checks (no PowerShell on the Linux build machine, so script
execution is not verified here): 27 passed, 0 failed, covering
progress suppression, updater zip URL, CheckOnly skip, .new staging,
Expand-Archive, nonempty and content-sanity verification,
already-current detection, non-fatal failure text, stale-staging
cleanup, exe hash verify, dated backup, replace-after-verify order,
failure-untouched text, launch-log redirect, bat pause conditions,
both-.new swap with ps1 before bat, swap+exit on the single final
bat line, manifest version/size/hash matching the unchanged exe,
and ps1 brace/paren balance.
Windows execution of the v2026.12.14.3 updater (progress
suppression, self-update staging/swap, clean console close) remains
unverified until run on Windows after the one-time manual updater
extraction.

## Custom keybind settings + profiles (2026-12-14, unreleased)

Partner conflict check before editing: GitHub list_commits for
Valvalvalvalvalvalvl1/LakeSong-releases showed latest commit
7e49c169b61a0f5356449cbc35169f559efcba3e "Add hidden Godot note to
README" (2026-12-14 15:00 CST); no partner/newer commits. Nothing was
uploaded in this change; publication waits for successful tests,
parent review, and a fresh partner-commit check.

Architecture (separate nodes moving forward): KeybindSettings node
(scripts/settings/keybind_settings.gd) owns binding data, reserved
keys, swap-on-conflict, settings persistence, and device profiles
(user://lakesong_keybind_profiles.json). KeybindSettingsPanel scene
(scenes/menus/keybind_settings_panel.tscn) with
scripts/menus/keybind_settings_panel.gd owns the menu, capture state,
and profile controls. Main instantiates/connects both, routes panel
visibility and capture keys, and queries bindings for dispatch,
held-key polling, help text, and key-labelled buttons. Existing
menus/assets largely remain in scripts/main.gd (monolith, not
refactored in this change); every menu/script touched or added here
follows separate-node organization. No new assets; no generated media.

Design: 26 rebindable actions. Reserved: Escape (menu close / Save
and Exit pause), Enter (menu activation/text submit; assignable back
to Chat), Space (menu activation; assignable back to Jump), Tab
(menu navigation + fixed sonar alternate). Modifiers/invalid keys
refused with spoken reason. Conflict swaps bindings; no action is
left unbound. Arrows navigate menus and perform assigned actions in
game; Left/Right remain fixed turn alternates. Escape cancels capture
only; Escape in panel returns to Options entry. "Save keybind
settings." saves named profiles on device; load/overwrite/delete and
reset-to-defaults (profiles kept) included. Invalid/duplicate/
reserved saved bindings sanitize to safe defaults.

Backup before editing: backups/lakesong-pre-custom-keybinds-2026-12-14.zip,
1,036,933 bytes, 26 entries, contents verified (testzip None),
SHA-256 be3539f41a00cf83a6d4dea1091d7f5d958671f825696196e563c9144ffbdfd9,
2026-12-14 15:11 CST.

Evidence (Godot 4.7.2 standard, Linux):
- Import: `godot --headless --path . --import` exit 0; generated
  .uid files for both new scripts.
- Script checks: `--check-only --script` on scripts/main.gd,
  scripts/settings/keybind_settings.gd, and
  scripts/menus/keybind_settings_panel.gd, each exit 0.
- Self-test: `timeout 180 godot --headless --verbose --path . --
  --selftest` exit 0, final line "SELFTEST RESULT: 222 passed,
  0 failed", plus "KEYBINDS actions=26 profiles_restored=true
  help=H interact=F". New checks cover separate node/scene/script
  presence, defaults, panel open/focus, capture assign + refocus,
  actual dispatch on new key and not old key, polling mapping,
  swap conflict, reserved Tab refusal, Escape cancels capture,
  dynamic help/labels, empty profile name refusal, profile
  save/load/overwrite/delete, persistence reload, invalid-data
  sanitize, reset keeps profiles, null-focus recovery, rapid Enter,
  Escape returns to Options entry. Device settings/profiles were
  snapshotted and restored byte-for-byte by the test.
- Leak test: `timeout 240 godot --headless --verbose --path . --
  --leaktest` exit 0. keybind_panel_cycles after 60 panel rebuilds:
  objects=2705 nodes=593 orphans=0. Final: objects=2746 nodes=593
  orphans=0, "LEAKTEST DONE", no leaked-instance lines. RSS is not
  measurable in this sandbox (rss_kb=-1); object/node/orphan counts
  are the leak evidence.
- Localhost MP: direct connection with test PIN env set, host exit 0
  "MPTEST HOST PASS", client exit 0 "MPTEST CLIENT PASS". LAN PIN
  discovery timed out in the sandbox (UDP broadcast blocked, as
  previously recorded); in-person LAN remains unverified.
- Rendered path: `xvfb-run godot --path . --resolution 1280x800 --
  --keybind-shot` exit 0, "KEYBIND SHOT err=0 size=(1280, 720)
  panel_visible=true focus=Move forward: W." Screenshot inspected:
  title, instructions, focused first action, scrollbar visible.
  Headless/Xvfb audio errors are environment-only (no audio device).
- Export: `godot --headless --path . --export-release
  "Windows Desktop" ./LakeSong.exe` exit 0; export log packs
  keybind_settings_panel.gdc, keybind_settings.gdc, and the panel
  scene remap. LakeSong.exe 109,430,296 bytes, SHA-256
  6218fda02781c85cc728a519cc4499b7c9c83af651b5f7d081382e52616d4a25,
  PE32+ x86-64 GUI. Manifest/updater still name previous release;
  version bump and manifest hash update are publication steps.

Unverified: Windows .exe run, built-in speech audibility and keybind
capture on Windows, partner playtest/blind playability, in-person LAN
joining, space-version custom keybind parity (not implemented).

## v2026.12.14.4 release preparation (2026-12-14, local only)

Prepared locally; nothing uploaded. Publication waits for successful
tests, parent review, and a fresh partner-commit check. User rule:
do not upload changes to the repository until all tests are
successful.

Changes in this release: custom keybinds for 26 actions with
swap-on-conflict; reserved Escape/Enter/Space/Tab; "Save keybind
settings." named profiles on device with load/overwrite/delete and
reset-to-defaults keeping profiles; separate Godot nodes
KeybindSettings (scripts/settings/keybind_settings.gd) and
KeybindSettingsPanel (scenes/menus/keybind_settings_panel.tscn +
scripts/menus/keybind_settings_panel.gd), per the separate-nodes
architecture rule moving forward.

Manifest updater/lakesong-version.json bumped to v2026.12.14.4,
date 2026-12-14, LakeSong.exe size 109430296, SHA-256
6218fda02781c85cc728a519cc4499b7c9c83af651b5f7d081382e52616d4a25.
Updater .bat/.ps1 contain no hardcoded version/hash (only the
historical v2026.12.14.3 self-update note); self-update and
progress-bar suppression unchanged. LakeSong-Updater.zip contains
only LakeSong-Updater.bat and LakeSong-Updater.ps1 (no manifest),
so it is unchanged.

Prior evidence for this build: self-test 222 passed, 0 failed;
leak test exit 0, orphans 0; localhost MP pass; export exit 0.
Release-prep rerun evidence is appended below after the rerun.

Unverified: Windows .exe run, built-in speech audibility and
keybind capture on Windows, partner playtest/blind playability,
in-person LAN joining, space-version custom keybind parity.

Release-prep rerun (2026-12-14, Godot 4.7.2 standard Linux,
after manifest/docs/zip updates; nothing uploaded):
- `Godot_v4.7.2-stable_linux.x86_64 --headless --path . --import`
  exit 0.
- `--headless --path . --check-only --script` on scripts/main.gd,
  scripts/core.gd, scripts/audio.gd,
  scripts/settings/keybind_settings.gd, and
  scripts/menus/keybind_settings_panel.gd: each exit 0.
- `timeout 180 Godot --headless --verbose --path . -- --selftest`
  exit 0. Final lines include "KEYBINDS actions=26
  profiles_restored=true help=H interact=F" and
  "SELFTEST RESULT: 222 passed, 0 failed". No leaked-instance lines.
- `timeout 240 Godot --headless --verbose --path . -- --leaktest`
  exit 0. keybind_panel_cycles objects=2705 nodes=593 orphans=0;
  final objects=2746 nodes=593 orphans=0; "LEAKTEST DONE".
  RSS not measurable in sandbox (rss_kb=-1).
- Zip verification: LakeSong-source.zip 35 entries, testzip None,
  no .exe/backups/saves/settings/profiles/PINs/logs/personal files;
  manifest inside is v2026.12.14.4 with matching exe size/hash;
  README inside contains the v2026.12.14.4 section and the hidden
  sauce comment. LakeSong-Windows.zip 3 entries (LakeSong.exe,
  LakeSong-Updater.bat, LakeSong-Updater.ps1, same level), exe
  inside 109,430,296 bytes, SHA-256
  6218fda02781c85cc728a519cc4499b7c9c83af651b5f7d081382e52616d4a25.
  LakeSong-Updater.zip 2 entries (.bat/.ps1 only), contents match
  updater/ files byte-for-byte.

## Monolith refactor + GitHub naming audit (2026-12-14, local only)

Partner-commit check before editing: latest commit d16169c
(v2026.12.14.4), no partner/newer commits. Backups with verified
contents: lakesong-pre-monolith-refactor-2026-12-14.zip,
lakesong-refactor-stage1-menus-2026-12-14.zip,
lakesong-refactor-stage2-world-2026-12-14.zip,
lakesong-refactor-stage3-systems-2026-12-14.zip,
lakesong-refactor-stage3-complete-2026-12-14.zip (backups/ folder).

Stages, each followed by self-test before continuing:
1. Menus: MenuSystem node/script + 10 panel scenes/scripts.
   Self-test 222 passed, 0 failed.
2. World/assets: WorldSystem node/script + 17 asset scripts.
   Self-test 222 passed, 0 failed (one HALF/SIZE constant parse
   failure fixed before the passing run).
3. Systems: SpeechSystem, NetworkSystem, InputSystem, TestRunner
   nodes/scripts; thin main wrappers then removed so main.gd is a
   425-line coordinator (was 4,545). Self-test 225 passed, 0 failed
   after adding system/menu/asset node checks. One intermittent
   pre-existing failure ("depenetrate from rock spoken", announcement
   cooldown timing) was made deterministic in the test by resetting
   the cooldown before the forced-overlap check; no game behavior
   changed. Input engine callbacks renamed in InputSystem
   (handle_input/handle_unhandled_input/tick_process) so main's
   _input/_unhandled_input/_process are the only engine entry points.

Final verification (Godot 4.7.2 standard, Linux):
- Import exit 0; --check-only exit 0 for every scripts/**/*.gd.
- Self-test exit 0: SELFTEST RESULT: 225 passed, 0 failed,
  KEYBINDS actions=26 profiles_restored=true, 0 SCRIPT ERROR lines.
- Leak test exit 0: LEAKTEST DONE, final orphans=0 nodes=609,
  gather/movement soak flat objects=2768 nodes=609. RSS
  unmeasurable in sandbox (rss_kb=-1).
- Localhost MP with LAKESONG_MP_PIN shared by both processes:
  host exit 0 MPTEST HOST PASS, client exit 0 MPTEST CLIENT PASS.
  (Without the shared PIN both correctly fail PIN auth.)
- Windows export exit 0. LakeSong.exe 109508096 bytes, SHA-256 145161a40b0d7ba96520186648442704970377895c90ee19a00820b8a4247427,
  PE32+ x86-64 GUI. Manifest prepared as v2026.12.14.5 with
  matching size/hash; not published.
- Naming audit: no spaces, reserved Windows names, case collisions,
  or non-snake_case Godot paths. Standard in docs/github-naming.md.
  main.tscn moved to scenes/main.tscn, project.godot updated.

Unverified: Windows .exe run/speech/key capture, partner playtest,
in-person LAN joining, space-version keybind parity.

## v2026.12.14.6 updater GUI (2026-12-14, prepared locally, not published)

Updater-only; LakeSong.exe unchanged from v2026.12.14.5
(109508096 bytes, SHA-256
145161a40b0d7ba96520186648442704970377895c90ee19a00820b8a4247427).
Manifest bumped to v2026.12.14.6 with same size/hash.
- LakeSong-Updater.vbs (preferred, no cmd/console window) and
  LakeSong-Updater.bat (compatibility, hidden-console start,
  brief cmd flash inherent) launch a dark green WinForms
  "LakeSong Updater" window: Checking for Updates /
  Downloading Updates / Updating to the most recent version /
  Launching LakeSong, marquee progress while checking/updating,
  determinate percent + MB while downloading (HttpClient stream,
  TLS 1.2, redirects followed), Cancel. button, error window
  with Close. button and log path, no "Press any key".
  AccessibleName/Description on form, labels, progress, buttons;
  status/detail are text, not color alone.
- Blind-accessibility hardening, guidance Princeton OIT Write
  Accessible Code
  (https://oit.princeton.edu/services/digital-accessibility/write-accessible-code):
  native ProgressBar replaces custom-drawn progress panels;
  name/role/value on status, version, progress (percent + MB),
  detail, Cancel/Close; status transitions announced once via
  UI Automation notification when available (accessible
  name/description fallback), download milestones only at
  0/25/50/75/100 percent, progress never steals focus;
  Alt+C/Alt+L access keys, Escape cancel/close, logical Tab
  order, initial focus Cancel, error/cancel focus Close with
  specific error text and log path; cancel-disabled state
  explained in status and button description; resizable
  DPI-autoscaling window, wrapping detail text, high-contrast
  text. No WCAG certification claimed. NVDA/JAWS/Narrator
  Windows testing with the partner still required.
- Preserved: manifest fetch, SHA compare, download only if
  differs, SHA-256 verify before dated backup and replace,
  launch with lakesong-launch.log / lakesong-launch-error.log,
  cancel/failure removes partial download and leaves current
  exe untouched.
- Self-update stages .bat/.ps1/.vbs as .new after content
  checks; hidden helper waits for updater PID exit, then swaps.
  Staging failure leaves current updater untouched, game update
  proceeds. One-time manual extraction of .bat/.ps1/.vbs still
  required for pre-v2026.12.14.3 installed updaters.
- Evidence: static checks 53 passed 0 failed after blind-
  accessibility hardening (native controls, name/role/value,
  milestone announcements, access keys, focus management,
  DPI/resizable, status strings, HttpClient progress math,
  hash-backup-replace order, cancel cleanup, self-update
  staging/helper, hidden launchers, CRLF/BOM, manifest/exe
  hash). No pwsh/powershell in sandbox, so PowerShell syntax
  parse and Windows screen-reader execution could not be run;
  rigorous static checks only.
- Game untouched: Godot self-test exit 0, SELFTEST RESULT:
  225 passed, 0 failed, 0 SCRIPT ERROR lines; leak test exit 0,
  LEAKTEST DONE, final orphans=0 nodes=609.
- Unverified: Windows GUI rendering/progress/cancel,
  NVDA/JAWS/Narrator screen-reader behavior, updater
  self-update swap on Windows, partner playtest, in-person LAN,
  space custom-keybind parity. User confirmation gate: preview
  screenshot shown before committing; nothing uploaded.

## v2026.12.14.6 game Princeton accessibility + Win98 updater (2026-12-14, prepared locally, not published)

Guidance: Princeton OIT Write Accessible Code
(https://oit.princeton.edu/services/digital-accessibility/write-accessible-code)
applied to the game as well as the updater. Release-notes draft:
docs/release-notes-v2026.12.14.6.md includes the link. No WCAG
certification claimed.

Game audit findings fixed (previously compliant: native Godot
controls, accessibility_support=1, panel titles, selected-item
speech only, focus guard/return, Escape/H scope, specific join
errors, speech stop/on-off, camera motion toggle, scrolling
panels):
- AccessKit accessibility_name/description were unset everywhere.
  Now set on panel headings/landmarks, scroll regions, every
  button (name synced with dynamic text), sliders (name + value
  + adjustment instructions), text fields (label + instructions
  + current value spoken on focus), speech toggle state, HUD,
  announcement label (live polite), join status (live polite),
  chat log. Inventory have/need, campfire state, help entries,
  and keybind action/key ride on button names.
- Slider focus spoke name only; now name + value, and adjustment
  speaks name + new value. Percent formatting for speech/sound
  volume and text size.
- No explicit visible focus style or Tab chain; now bright
  3px focus outline on buttons and a logical focus_next/previous
  chain contained in each panel, synced on show/rebuild.
- No text size setting; now persisted Options Text size slider
  80-160 percent scaling UI content, panels scroll not clip.
- PIN/address/profile errors now state what failed, what to do,
  and that nothing changed. Help gained an accessibility entry.

Updater Win98 restyle: 520x300 centered, never fullscreen,
maximum 760x520 cap, palette
https://www.color-hex.com/color-palette/1054902 (#008689 teal,
#ffd700 gold, #3fb0da sky, #dd6541 orange error accent,
#8ec582 segmented green loading blocks on sunken white
track), teal-to-sky title gradient, kept light gray #C0C0C0
body/status/detail and gray raised Cancel/Close/title
buttons, black Tahoma text, white/black/gray bevels.
Native ProgressBar name/role/value, milestone announcements,
Alt+C/Alt+L, Escape, focus management, DPI autoscale retained.
Custom title strip is decorative paint; minimize/maximize/close
are native Buttons with accessible names; maximize toggles to
the capped size, never fullscreen.

Evidence:
- Partner check before editing: latest commit still
  80a8e24eb7871a6f7a0c67a7c37f077149be6e52, no partner commits.
- Backups verified: lakesong-pre-princeton-game-accessibility-
  2026-12-14.zip and lakesong-pre-updater-win98-2026-12-14.zip
  in backups/, plus final backup below.
- Import exit 0; check-only exit 0 for main, menu_system,
  menu_panel, keybind_settings_panel, speech_system,
  network_system, keybind_settings, test_runner.
- Self-test exit 0: SELFTEST RESULT: 237 passed, 0 failed
  (225 prior + 12 Princeton checks: AccessKit enabled, panel
  headings, every focusable name/role/value, visible focus +
  Tab chain, form labels/instructions, live regions, text size
  slider present/focus speech/UI scaling, PIN/profile specific
  errors, help accessibility entry). 0 SCRIPT ERROR lines.
- Leak test exit 0: LEAKTEST DONE, final orphans=0, nodes=612.
- Localhost MP with shared LAKESONG_MP_PIN: host exit 0 MPTEST
  HOST PASS, client exit 0 MPTEST CLIENT PASS.
- Updater static checks 29 passed 0 failed (palette, 520x300,
  max cap, not maximized, centered, green Blocks, white track,
  gradient, gold buttons, Tahoma, native progress, accessible
  names/descriptions, Alt+C/Alt+L, milestones, error accent,
  DPI, BOM/CRLF, brace/paren balance, statuses).
- Windows export exit 0. New LakeSong.exe 109516336 bytes,
  SHA-256 31f9b8fe2add385a7e7d2521ab07ee7ab461ec75587de5e022a7ee85c23cd46a,
  PE32+ x86-64 GUI. Manifest v2026.12.14.6 matching size/hash.
  Packages rebuilt, zips testzip None, SHA256SUMS 8/8 verified.
- Unverified: Windows exe run, AccessKit/NVDA/JAWS/Narrator
  behavior, built-in speech audibility, Win98 updater rendering/
  progress/cancel/self-update on Windows, partner playtest/blind
  playability, in-person LAN, space custom-keybind parity.
  Nothing committed/published; user design confirmation pending.


## v2026.12.14.7 updater self-install (2026-12-14, prepared locally)

Problem verified by user screenshots: old pre-v3 cmd updater
downloaded and launched v2026.12.14.6, but the Win98 popup did not
occur because that updater only downloads LakeSong.exe and cannot
self-update. Fix: LakeSong.exe embeds the Win98 updater payload
(exact bytes, scripts/systems/updater_payload.gd base64 constants
plus updater_payload/*.txt copies, export include_filter
updater_payload/*) and UpdaterInstallerSystem
(scripts/systems/updater_installer_system.gd) installs/updates
LakeSong-Updater.bat/.ps1/.vbs beside the executable on exported
Windows startup. Staged .new + SHA-256 verify + dated .old backup
rename swap; locked files stay staged with hidden swap helper
retry and next-launch retry; failures announced specifically,
logged to lakesong-updater-install.log, old updater untouched
where possible, game continues. Skipped in editor/headless/tests.
README Honest status stale 222 corrected to 244.

Evidence:
- Partner check before editing: latest commit
  808b01e4ece2af4f10e78ab8cea9cd6d158e0520, no newer commits.
- Backup verified: lakesong-pre-updater-selfinstall-2026-12-14.zip
  1119423 bytes, 114 entries, testzip None, SHA-256
  c3bfa20afc8d8ec216ff2254face04442e08b46911fa2ab5322ae41c00dbdc11.
- Import exit 0; check-only exit 0 for main.gd,
  updater_installer_system.gd, updater_payload.gd, test_runner.gd.
- Self-test exit 0: SELFTEST RESULT: 244 passed, 0 failed
  (237 prior + 7 updater-installer temp-dir checks), 0 SCRIPT
  ERROR lines.
- Leak test exit 0, LEAKTEST DONE, orphans=0 at every sample.
  Baseline objects=2582 nodes=541 static_mem=42425768; after
  panel/menu/speech rebuild cycles objects flat 2844 nodes=605;
  state rebuild cycles objects flat 2844 static_mem flat
  53393778; gather/movement soak objects flat 2923 nodes=613;
  final objects=2961 nodes=613 orphans=0 static_mem=54387614
  video_mem=0. RSS unmeasurable in sandbox (rss_kb=-1, no
  /proc/self/status VmRSS in headless run); no leak regression.
- Localhost MP with shared LAKESONG_MP_PIN: host exit 0 MPTEST
  HOST PASS, client exit 0 MPTEST CLIENT PASS. (Without PIN both
  correctly fail PIN authentication/timeout.)
- Windows export exit 0. LakeSong.exe 109596848 bytes, SHA-256
  fd6cf34167bf902ae1b71203d5ddd5535c8865bedee2e2f4cce9b847289e8aea,
  PE32+ x86-64 GUI. Export log stores updater_payload/*.txt and
  compiled updater_installer_system/updater_payload scripts;
  exact payload bytes of all three updater files verified present
  inside LakeSong.exe.
- Unverified: Windows v7 launch, updater self-install beside the
  real F:\LakeSong executable while old cmd pause window is open,
  Win98 popup on next vbs double-click, AccessKit/NVDA/JAWS/
  Narrator, speech audibility, partner playtest, in-person LAN.
  Prepared locally; parent publishes after tests.

## v0.8.0 version link and What's new (2026-12-14, Build 8, prepared locally)

User screenshots verified v2026.12.14.7 updated through the old
updater, previous version backed up as
F:\LakeSong\LakeSong-backup-2026-12-14-164253.exe, main menu
rendered, and announcement "Updater updated." shown. New feature
before final Win98 updater test: current version/build bottom
right of main menu as a keyboard-navigable link opening
"What's new in this update."

Implementation:
- VersionInfo separate node/script
  scripts/systems/version_info.gd is single source for VERSION
  0.8.0, BUILD 8, TAG v0.8.0, display/accessible text, and four
  What's new entries (v0.8.0 changes only plus SemVer adoption;
  no Win98 popup success claim).
- WhatsNewPanel separate scene/node/script
  scenes/menus/whats_new_panel.tscn +
  scripts/menus/whats_new_panel.gd. Entries selectable one at a
  time; Close what's new (Escape). returns focus to link.
- Version link is a native Button anchored bottom-right of
  MainMenuPanel, after centered entries in panel entry order:
  New Game, Join Game, Options, Help, Exit game, Version link.
  Announcement label width reduced to 820 so bottom-left text
  region does not overlap bottom-right link. Text size content
  scaling applies. Accessible name "Version 0.8.0 · Build 8.";
  description states link-button role, version/build value, and
  Enter/Space action. Bright 3px focus style retained.
- Escape in What's new closes one level to main menu link. H
  from What's new opens help only; Escape from help returns to
  What's new. Focus guard/null-focus recovery returns intended
  link without skipping.

Evidence:
- Pre-edit backup verified:
  backups/lakesong-pre-v0.8.0-version-link-2026-12-14.zip,
  1160243 bytes, 122 entries, testzip None, SHA-256
  110981c5e2b7347d953fe0b98a10bed0ccedf7970b55759c457dcf4e643fec40,
  mtime 2026-12-14T22:47:10.830874 local sandbox time.
- Partner conflict check: not performed in this local work;
  parent must check repository commits/branches before publish.
  Nothing published/uploaded.
- Import: Godot 4.7.2 standard --headless --path . --import
  exit 0. New script UID files generated for version_info.gd and
  whats_new_panel.gd.
- Script checks exit 0: scripts/main.gd,
  scripts/menus/menu_system.gd,
  scripts/menus/whats_new_panel.gd,
  scripts/systems/version_info.gd,
  scripts/systems/input_system.gd,
  scripts/tests/test_runner.gd.
- Self-test exit 0: SELFTEST RESULT: 292 passed, 0 failed.
  VERSIONLINK text=Version 0.8.0 · Build 8. entries=["New Game.",
  "Join Game.", "Options.", "Help (H).", "Exit game.",
  "Version 0.8.0 · Build 8."] owner=Version 0.8.0 · Build 8.
  whats_new=4. Simulated/asserted: bottom-right anchors and no
  announcement overlap; menu order; accessible name/role/value
  and focus style; content; Down Exit->link with selected
  speech; Up link->Exit; Tab Exit->link; Shift+Tab link->Exit;
  Tab link->New Game wrap; Shift+Tab New Game->link wrap;
  null-focus key recovery and frame guard recovery to link;
  Enter opens focused first entry with title/version speech;
  heading/entries/Close accessibility; Escape returns link
  focus/speech; Space opens; Close returns link; mouse pressed
  signal opens; H opens help; Escape help->What's new; Escape
  What's new->link. FOCUSGUARD recoveries=30 owner=New Game.
  panel_visible=true at final menu restore.
- Leak test exit 0, LEAKTEST DONE, orphans=0 every sample,
  rss_kb=-1 every sample (RSS unmeasurable in sandbox).
  Baseline objects=2640 resources=56 nodes=562 static_mem=
  43004149 video_mem=0. Panel/menu/speech cycles objects flat
  2902 nodes=626 static_mem 52916707/53402603/53853363.
  State rebuild objects flat 2902 static_mem flat 53859043.
  Cooking/chat nodes=634 boiling starts=stops 20/40/60.
  Gather/movement objects 2980/2981/2981 nodes=634.
  Final objects=3019 resources=56 nodes=634 orphans=0
  static_mem=54849727 video_mem=0 audio_children=11.
  No orphan/leak regression; Windows RAM unverified.
- Localhost MP shared LAKESONG_MP_PIN, clean client copy:
  host exit 0 MPTEST HOST PASS chat and gather received
  dry_grass=1; client exit 0 MPTEST CLIENT PASS inventory
  synced dry_grass=1.
- Windows export exit 0, PE32+ x86-64 GUI. LakeSong.exe
  109656664 bytes, SHA-256 c431ab38e9362b7de956280c5737acc9abef5e37506656e9a67b1537107b7f81.
  Export log stores whats_new_panel scene/scripts,
  version_info script, and updater_payload/*.txt. Exact bytes
  of LakeSong-Updater.bat/.ps1/.vbs verified present inside exe;
  updater payload unchanged hashes bat
  2eeb9f42d5c480a9ac089dab0218ae707e4e29c7e83895fcc92156b24c7bcd11,
  ps1 5a527354c5997d7348148b0b030862581daf1f0d84e65324a118b7e3c521b05e,
  vbs 2be0e8070e3743469bd8268e5b5c948ff29f423fe78fbdac589ec6105430a20a.
- Manifest updater/lakesong-version.json version v0.8.0,
  size 109656664, sha256 c431ab38e9362b7de956280c5737acc9abef5e37506656e9a67b1537107b7f81,
  file SHA-256 a3e8ce8801ace99bf25e9432cebe6a74cf663cb894c04c33a86abef5b55f4a14.
- Packages: LakeSong-Windows.zip 38343628 bytes, 4 entries,
  testzip None, SHA-256
  91f34df0f584f03690a238973511b94fa04bb9cd1b9bfc619b50c7fece83d516;
  updater/LakeSong-Updater.zip unchanged 11086 bytes, 3 entries,
  contents exact, SHA-256
  e287379c394000b091aa99efe7e984a9c6c1ef5f41a77b398c90c0be768dce74;
  LakeSong-source.zip 126 entries, testzip None.
- Extracted LakeSong-source.zip alone in clean folder: import
  exit 0; self-test exit 0, 292 passed, 0 failed, VERSIONLINK
  route line present.
- Unverified: v0.8.0 Windows rendering, built-in speech
  audibility, AccessKit/NVDA/JAWS/Narrator, partner
  playtest/blind playability, in-person LAN, Windows RAM/exit,
  final Win98 updater popup test after v7->v0.8.0 update.
  Prepared locally only; parent checks partner commits and
  publishes only after tests.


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


## v0.8.1 updater download stall repair (2026-12-14, Build 9, local only)

- Input evidence: video of old v2026.12.14.7 Win98 updater
  checking self-update, staging `.new` files, finding v0.8.0,
  then Downloading 0% / 0.0 of 104.6 MB with temporary exe at
  0 bytes for about 90 seconds. No Godot prompt appeared because
  the running script was the old `.ps1`; prompt-first code was in
  the staged new `.ps1` only.
- Root cause in code: `Download-File` waited on HttpClient tasks
  with a 30-minute whole-client timeout and no no-byte deadline;
  progress detail changed only on whole-percent changes; the file
  stream was not flushed during the copy. A stalled header/body
  read could therefore sit at 0% / 0 bytes indefinitely.
- Repair: 30-second stall deadline for headers and each body
  read, reset only by received bytes; cancellation token/request
  abort on stall or user cancel; up to 3 attempts with clear
  retry status and 2s/5s cancel-responsive delays; HttpClient
  handler follows redirects (max 10), TLS 1.2, User-Agent
  `LakeSong-Updater`, identity encoding, no-cache, infinite
  whole-client timeout replaced by stall deadlines; third attempt
  HttpWebRequest fallback with same streaming behavior; no
  PowerShell web cmdlet/blue progress bar.
- File/progress: share-read FileStream, Flush after every chunk,
  Flush(true) at completion, progress every 250 ms showing bytes,
  MB, one-decimal percent below 1%, elapsed seconds, and attempt;
  sparse accessible milestones preserved. Cancel checked every
  25 ms while waiting; partial file deleted on cancel/failure.
  Expected/total size validated. Prompt-first Godot prompt,
  checkbox, LakeSong-Godot source update/backup, and integrity
  check/repair preserved.
- Static tests exit 0: STATIC RESULT: 25 passed, 0 failed
  (stall, attempts, deadlines, abort, retry status, fallback,
  cancel, flush, share-read, byte progress, redirects, TLS,
  User-Agent, dispose, no blue progress, integrity, prompt order,
  checkbox, exact payloads).
- Godot import exit 0. Script checks exit 0 for version_info.gd,
  updater_payload.gd, test_runner.gd, and main.gd.
- Self-test exit 0: SELFTEST RESULT: 292 passed, 0 failed.
  VERSIONLINK text=Version 0.8.1 · Build 9. whats_new=4.
  READABILITY scales=0.8,1.0,1.2,1.4,1.6 detail=.
  AUDIO peak_min=0.241 player_playing=true volume_db=-1.94.
- Leak test exit 0, LEAKTEST DONE, orphans=0 at all 20 samples,
  rss_kb=-1 every sample (RSS unmeasurable in sandbox). Baseline
  objects=2768 nodes=597 static_mem=44750908. Panel cycles
  objects flat 3030 nodes=661. State rebuild objects flat 3029
  static_mem flat 55587880. Final objects=3146 nodes=669
  static_mem=56578652 video_mem=0 audio_children=12.
- Localhost multiplayer direct with shared PIN: host exit 0
  MPTEST HOST PASS chat and gather received dry_grass=1; client
  exit 0 MPTEST CLIENT PASS inventory synced dry_grass=1;
  present_pin ok=true.
- Windows export exit 0, PE32+ x86-64 GUI. LakeSong.exe
  109672232 bytes, SHA-256 70cbd74e81c5e63b1767cf850b53f62cd022cdad18b5588b5cc40254e4663bcb. Exact
  LakeSong-Updater.bat/.ps1/.vbs payload bytes verified inside
  the exported exe.
- Prepared locally only; not published. Unverified: Windows
  execution of new updater against GitHub, real stall/retry on
  user network, Godot prompt, source download/extract, integrity
  repair, audio/speech, AccessKit/NVDA/JAWS/Narrator, partner
  playtest/blind playability, in-person LAN, Windows RAM/exit.
- Extracted LakeSong-source.zip alone in a clean folder: source
  hash list verified 140/140, import exit 0, self-test exit 0
  with 292 passed, 0 failed. SHA256SUMS verified 8/8. Packages
  contain LakeSong.exe plus updater .bat/.ps1/.vbs in Windows
  zip (4 entries), updater zip (3 entries), and source zip
  (142 entries), all testzip None.


## v0.8.2 updater layout/restore, changelog link, Speech Voice removal, announcement revert (2026-12-14, Build 10, local only)

- Input evidence: maximized/capped updater screenshot at about
  760x520 showed status/progress at top, Cancel bottom-right, a
  vast empty gray middle, and thin stray lines. User added that
  the updater would not un-minimize, requested a plain-text
  all-changes-since-last-update link in What's new, selected
  reverting the bottom announcement bar to previous iterations,
  and clarified only the Speech Voice button froze the game and
  jumped memory use by a reported 5-20%; the rest of speech was
  not the cause.
- Backups before edits, contents verified with testzip None:
  `backups/lakesong-pre-v0.8.2-updater-maximized-layout-2026-12-14.zip`
  2134138 bytes, 142 entries, SHA-256
  129bbba02b69963603a18c239948cb702a2e4557255aa6ae357f0c989f1b1bf3;
  `backups/lakesong-pre-v0.8.2-speech-removal-announcement-revert-2026-12-14.zip`
  2146235 bytes, 143 entries, SHA-256
  24a2b87be152f4ce08ab6590410cc961a4d9725af0e60ee9f0641f42b413300f.
  The second backup name predates the correction narrowing speech
  removal to the Speech Voice button only.
- Updater layout root cause: content controls were top-anchored
  at absolute positions while Cancel/Close were bottom-right
  anchored, so capped-maximum extra height became empty middle;
  custom paint did not reliably invalidate on resize. Repair:
  root/content/prompt TableLayoutPanels with percent rows,
  dock-fill controls, ResizeRedraw, and full resize invalidation.
  Static geometry: 440x280 content rows 34.6/21.6/32.4/84.2/43.2;
  520x300 rows 37.8/23.6/35.4/92.0/47.2; 760x520 rows
  73.0/45.6/68.4/177.8/91.2. Prompt rows also distribute at all
  three sizes. Palette/kept parts, accessibility, keyboard,
  prompt-first, retry, and integrity behavior preserved in code.
- Minimize root cause: FormBorderStyle None removes native
  minimize/system-menu styles despite MinimizeBox. Repair:
  WinForms subclass adds WS_MINIMIZEBOX/WS_SYSMENU and handles
  SC_MINIMIZE/SC_RESTORE; taskbar visibility preserved; download
  message pumping continues while minimized; restore shows,
  activates, invalidates, announces once, and returns focus to
  Cancel/Close or prompt Download. Static tests only; Windows
  taskbar/Alt-Tab execution unverified.
- Static updater tests exit 0: STATIC RESULT: 35 passed, 0
  failed (table dock/percent rows, no old absolute content
  locations, resize redraw/invalidate, native minimize styles,
  system-command restore, taskbar, restore focus, download
  continues, prompt-first/checkbox, retry/integrity, palette,
  geometry at 440x280/520x300/760x520, updater previous-version
  record).
- Plain-text changelog: What's new link entry is keyboard
  focusable after the brief entries and before Close, with
  accessible name/description, Enter/Space activation through
  normal button routes, focus return, and success/error
  announcement. Bundled plain groups cover v0.8.0, v0.8.1, and
  v0.8.2. Previous version comes from updater record beside exe
  when valid/older, otherwise settings last-launched/previous.
  Skipped versions group chronologically; unknown previous shows
  current only; same version states no new additions and lists
  current for reference. Document is written to the user folder
  and opened through the OS shell. Self-test covers skipped,
  since-v0.8.0, same, unknown, plain-content banned references,
  tracking, mock open, mock error, link accessibility, Enter
  open, error announcement, and focus return.
- Speech Voice removal only: Options Speech Voice button,
  voice-list enumeration/selection code, and speech-voice setting
  removed; old setting sanitized on load/save. Built-in TTS,
  Speech On/Off, speech rate/volume, Test speech, announcement
  log/live region, and Stop current speech (K) remain. Speech
  passes an empty voice identifier to use the default system
  voice. Static grep of game scripts for voice enumeration finds
  no tts_get_voices calls; remaining speech_voice_id references
  are only old-setting sanitization and its self-test. Self-test
  verifies Options has no Speech voice button, keeps Speech
  rate/volume/Test speech/Speech On/Stop current speech, speech
  count increments in the headless harness when On, blocks when
  Off, and K remains temporary. Windows default-voice audibility
  and freeze/memory improvement remain unverified until user test.
- Announcement revert: large dark bottom-left backing panel
  removed. Earlier plain bottom-left shadow-text label restored,
  width reserved clear of the version link, wrapping enabled,
  height grows upward for wrapped lines, hidden under non-main
  panels, visible on main menu/gameplay. Screenshots rendered
  exit 0 and inspected: menu.png and menu_160.png show plain
  "New Game." announcement bottom-left and Version 0.8.2 Build 10
  bottom-right with no overlap/bar; help.png shows announcement
  hidden under help; clearing.png gameplay shows plain
  announcement; options_ingame.png shows Speech rate/volume and
  no Speech Voice button in the visible Options route. Linux
  Xvfb run logged missing libspeechd/synth errors because this
  machine has no Linux TTS library; that is not Windows evidence.
- Godot import exit 0. Script checks exit 0 for main.gd,
  menu_system.gd, speech_system.gd, version_info.gd,
  updater_payload.gd, test_runner.gd, input_system.gd, and
  keybind_settings.gd.
- Self-test exit 0: SELFTEST RESULT: 307 passed, 0 failed.
  VERSIONLINK text=Version 0.8.2 · Build 10. whats_new=11.
  SPEECHCTL spoken_count=94 enabled=true. READABILITY
  scales=0.8,1.0,1.2,1.4,1.6 detail=. ANNOUNCE
  rect=[P: (18.0, 656.0), S: (820.0, 52.0)] parent=CanvasLayer
  shadow=(0.0, 0.0, 0.0, 0.75) clip=false.
- Leak test exit 0, LEAKTEST DONE, orphans=0 at all 20 samples,
  rss_kb=-1 every sample (RSS unmeasurable in sandbox). Baseline
  objects=2775 nodes=597 static_mem=45490183. Panel/menu/speech
  cycles objects 3036-3037 nodes=661. State rebuild objects
  3036-3037 static_mem about 56353k. Speech-only sample
  objects=3214 nodes=671 static_mem=57468573 orphans=0. Final
  objects=3155 nodes=671 static_mem=57349025 video_mem=0
  audio_children=12. No voice enumeration occurs at startup or in
  Options; Windows RAM and the reported 5-20% jump remain
  unverified on the user machine.
- Localhost multiplayer direct with shared PIN and clean client
  copy: host exit 0, MPTEST HOST PASS chat and gather received
  dry_grass=1, present_pin ok=true; client exit 0, MPTEST CLIENT
  PASS inventory synced dry_grass=1. Discovery broadcast first
  put_packet err=1 in sandbox; PIN discovery/in-person LAN not
  claimed.
- Windows export exit 0, PE32+ x86-64 GUI. LakeSong.exe
  109694472 bytes, SHA-256
  f2788736c7c187f538d1ae62f52f66b5603f94e459d712f935ffa788fcc35ce3.
  Exact LakeSong-Updater.bat (873 bytes), LakeSong-Updater.ps1
  (72329 bytes), and LakeSong-Updater.vbs (718 bytes) payload
  bytes verified inside the exported exe, one exact occurrence
  each.
- Prepared locally only; not published. Unverified: Windows
  updater maximized layout, minimize/taskbar/Alt-Tab/prompt
  restore, download while minimized, default-voice speech and
  freeze/memory result, changelog document opening, announcement
  visual comfort, audio, AccessKit/NVDA/JAWS/Narrator, partner
  playtest/blind playability, in-person LAN, Windows RAM/exit.

- Package evidence: LakeSong-Windows.zip 38401541 bytes, 4
  entries, SHA-256
  372589500d9e716eb22209a4e43efb30d55eb9d26962c71b44f9019d4a94fb2e;
  updater/LakeSong-Updater.zip 20288 bytes, 3 entries, SHA-256
  f3bf091be668a19f93247d01b56e0b43cc26cd40a10c1b817a3909fd5e6474ef;
  updater/lakesong-version.json 599 bytes, version v0.8.2,
  SHA-256 eea8bda94ecb722ffe6bddf7d059248697eaf58f6d3d4c4529ac93f57ef6287a.
  LakeSong-source.zip has 143 entries, testzip None. Extracted
  source zip alone in a clean folder: source hash list verified
  141/141, import exit 0, self-test exit 0 with 307 passed, 0
  failed. SHA256SUMS verified 8/8.


## v0.9.0 Build 11 local repair/feature evidence (2026-12-14)

- Backup before edits:
  backups/lakesong-pre-v0.8.3-block-jug-announcements-2026-12-14.zip,
  2194351 bytes, 143 entries, contents verified, SHA-256
  8bea90bcfd930af137543c0db147dd06af1133ba7f8a2476e0f914e6c503271e.
  Name predates the Check for Updates feature changing SemVer from
  planned v0.8.3 to v0.9.0.
- Root causes: faced_cell used floor(feet+0.1), placing the block
  centre at terrain-centre height, so the cube was embedded and
  only its top face showed. Stone used the same path. Gameplay
  state order already announced success first; duplicate press
  dispatch before key release could immediately run the action a
  second time and overwrite success with already full/occupied.
- Repairs: faced cell uses containing-cell x/z and centre one metre
  above terrain; old saved/synced embedded blocks migrate above
  terrain. PlacedBlockAsset is a separate Node3D holder with full
  cube child, procedural wood grain or stone facets/cracks, cached
  meshes/materials. Faced speech and sonar name wooden/stone
  blocks. Collision/support/depenetration retained. Interact,
  Place, and Remove track press until release, with expiry for a
  missed release.
- Check for Updates: small button above version link, order Exit
  game -> Check for Updates -> version link, accessible
  name/description, selected-item speech, text scaling, panel fit
  adjusted so 160% menu does not overlap it. Activation calls
  UpdaterInstallerSystem.check_for_updates: install/repair embedded
  updater beside exe, verify bat/ps1/vbs exact bytes, launch
  LakeSong-Updater.vbs with wscript.exe, announce checking, exit
  through _quit_clean. Failure stays in game, specific
  announcement, focus return, lakesong-updater-install.log.
  Editor/headless mocks verify repair, vbs path, announcement,
  mocked quit, failure stay/focus/log.
- Self-test exit 0: SELFTEST RESULT: 352 passed, 0 failed.
  VERSIONLINK text=Version 0.9.0 · Build 11. entries include Check
  for Updates before version; whats_new=11. SPEECHCTL
  spoken_count=121 enabled=true. Coverage includes jug first/second,
  pot first/second, craft firestarter/torch/jug/wooden/stone,
  gather first/second, wooden/stone place first/second/no
  inventory, duplicate press/release, visual node/cube/grain/facet,
  faced/sonar, collision/support/depenetration, removal
  return/second refusal, old save/sync migration, Check for
  Updates order/accessibility/no-overlap/mock success/failure.
- Screenshots exit 0, 11 PNGs. Inspected blocks.png: wooden block
  left and stone block right side by side on grass, both full
  thickness, wood grain and stone facets visible. menu.png and
  menu_160.png: Check for Updates above Version 0.9.0 Build 11,
  no overlap with panel, announcement, or version link. Xvfb
  missing libspeechd/synth errors are Linux TTS absence, not
  Windows evidence.
- Leak test exit 0, LEAKTEST DONE, orphans=0 at all 23 samples,
  rss_kb=-1 (RSS unmeasurable in sandbox). Baseline objects=2782
  nodes=600 static_mem=45732216. Final objects=3183 nodes=672
  static_mem=59593852 video_mem=0 audio_children=12.
  Placed-block cycles: objects/static_mem identical across cycles
  0-2 after finite mesh/material cache warmup.
- Multiplayer localhost, separate project/user copies, shared PIN:
  host MPTEST HOST PASS chat and gather received dry_grass=1
  blocks={0,1,0: plank_block, 1,1,0: stone_block}; client MPTEST
  CLIENT PASS inventory synced dry_grass=1 with same blocks.
  Discovery broadcast err=1 in sandbox; PIN discovery/in-person
  LAN not claimed.
- Windows export exit 0, PE32+ x86-64 GUI. LakeSong.exe 109738856
  bytes, SHA-256
  cb0ca4f0153ac8f74a6089fca8fe912b71ea29c9728df22d2106dbce4404f2d9.
  Exact updater bat/ps1/vbs payload bytes verified inside exe, one
  occurrence each.
- Package evidence: LakeSong-Windows.zip 38443995 bytes, 4
  entries, SHA-256
  ad60e297c8a9ef7627910cf675b7efc805ecf545715371c02d4a74804f072e4d;
  updater/LakeSong-Updater.zip 20288 bytes, 3 entries, SHA-256
  f3bf091be668a19f93247d01b56e0b43cc26cd40a10c1b817a3909fd5e6474ef;
  updater/lakesong-version.json version v0.9.0. LakeSong-source.zip
  146 entries, testzip None. Extracted source zip alone: source
  hash list 144/144, import exit 0, self-test 355/0. SHA256SUMS
  verified 8/8.
- Prepared locally only; not published. Unverified: Windows Check
  for Updates launch/exit/replacement, Windows block rendering,
  speech/audio, AccessKit/NVDA/JAWS/Narrator, partner
  playtest/blind playability, in-person LAN, Windows RAM/exit.

## v0.9.0 GUI launch/changelog/source/160% repair (2026-12-14, local only)

- Backup before edits:
  backups/lakesong-pre-v0.9.0-gui-launch-changelog-source-160-2026-12-14.zip,
  273528 bytes, 120 entries, testzip None, SHA-256
  706397e8ddc7063cfc1d93006489878df9a6544638c2e3998fbbdd7adfc0b93c.
- Windows evidence: v0.8.2 .vbs/.bat GUI did not visibly launch,
  no PowerShell process, empty error log; .ps1 70.6 KB and .bat
  873 bytes were correct. Console mode worked, found v0.8.2
  already current, then downloaded/backed up/reinstalled Godot
  source unnecessarily and launched game. Earlier GUI downloader
  started minimized and restore worked.
- Diagnosis: .bat used start /min and .vbs used Shell.Run style
  0; minimized/hidden process show-state can be inherited by the
  first WinForms window. Launchers also lacked -STA. GUI
  construction errors had no dedicated updater log/message path.
  No single-instance/mutex code was present. Prompt/settings code
  was not the silent-exit cause, but prompt shared show-state risk.
- Repair: launchers use powershell -STA, normal show-state, no
  start /min, no Shell.Run style 0; console remains hidden by
  -WindowStyle Hidden. Form/prompt force WindowState Normal,
  ShowInTaskbar, centered working-area location, Visible/Show,
  SW_SHOWNORMAL, SetForegroundWindow, Activate/BringToFront, and
  log title/visible/state/bounds/taskbar to lakesong-updater.log.
  Trap/startup/update errors append updater and launch-error logs
  and show MessageBox/terminal state. Restore uses same force path.
- Previous version: root cause was handoff only from an existing
  lakesong-version.json, which older updaters could leave absent,
  plus game settings without a prior launch record. Updater now
  captures prior version before overwrite from manifest, updater
  settings, previous record, Godot user settings, installed source
  manifest/version_info; writes txt + settings handoff. Game reads
  txt and updater settings. Unknown previous version now lists
  full changelog all versions in plain Added/Improved/Removed/
  Fixed/Restored entries; self-test covers unknown full history
  and updater-settings handoff.
- Godot source: root cause was Install-GodotSource always
  downloading/reinstalling installed source, and integrity parser
  expecting object hash entries while source-file-hashes.json uses
  plain SHA strings. Manifest now carries source_version and
  source_hash_list_sha256. Exact installed source is verified
  locally and skipped with no download/backup/reinstall; missing,
  corrupt, outdated, or edited source still repairs through
  verified staged download and dated backup.
- 160%: panel cap/margins and adaptive bottom buttons/announcement
  repaired. Readability self-test requires >=20 logical-unit side
  margins at 80/100/120/140/160%. Screenshots exit 0; inspected
  options_160.png and menu_160.png: panels inside viewport with
  clear margins, vertical scroll, bottom buttons/announcement
  inside viewport. Linux Xvfb synth errors are sandbox TTS absence.
- Evidence: import exit 0; script checks exit 0 for main,
  menu_system, version_info, updater_payload, test_runner;
  self-test exit 0, SELFTEST RESULT: 355 passed, 0 failed,
  whats_new=11, READABILITY detail empty. Leak exit 0,
  LEAKTEST DONE, orphans=0 at all 23 samples, rss_kb=-1;
  baseline objects=2798 nodes=604 static_mem=46062503; final
  objects=3199 nodes=676 static_mem=59926027 video_mem=0
  audio_children=12; placed-block cycles flat. Localhost MP shared
  PIN: host/client PASS, dry_grass=1, wooden/stone blocks synced;
  discovery broadcast err=1 in sandbox, in-person LAN not claimed.
- Final export exit 0, PE32+ x86-64 GUI. LakeSong.exe
  109738856 bytes, SHA-256 cb0ca4f0153ac8f74a6089fca8fe912b71ea29c9728df22d2106dbce4404f2d9; exact updater payload
  bytes occur once each inside exe. LakeSong-Windows.zip
  38443995 bytes, 4 entries, SHA-256 ad60e297c8a9ef7627910cf675b7efc805ecf545715371c02d4a74804f072e4d.
  updater/LakeSong-Updater.zip 20288 bytes, 3 entries,
  SHA-256 f3bf091be668a19f93247d01b56e0b43cc26cd40a10c1b817a3909fd5e6474ef. Source/manifest/checksum evidence verified
  after packaging; extracted source import/self-test required.
- Unverified: Windows repaired GUI/prompt launch and foreground,
  taskbar/minimize/restore/maximize, source-current skip,
  previous handoff, Check for Updates, speech/audio, AccessKit/
  NVDA/JAWS/Narrator, partner playtest, in-person LAN, RAM/exit.

## v0.9.1 Build 12 ResizeRedraw GUI startup repair (2026-12-14, local only)

- Partner conflict check before edits: GitHub main
  db21e5d2952c1b3af0aa4c47553797957501fa3a, 0 open PRs, no
  partner/newer/conflicting work found.
- Backup before edits:
  backups/lakesong-pre-v0.9.1-resizeredraw-gui-2026-12-14.zip,
  282792 bytes, 120 entries, testzip None, SHA-256
  2006a24d26d3c500d512c695625f15e6208e8fc92fa8452e1b157395a8fa5c02.
  Contains updater/LakeSong-Updater.ps1 and roadmap; verified.
- Windows failure evidence: uploaded lakesong-updater.log shows
  "Updater start. GuiMode=True Console=False CheckOnly=False
  Apartment=STA" then "ERROR The property 'ResizeRedraw' cannot
  be found on this object." Screenshot shows the visible error
  MessageBox, so normal visible launch and error reporting worked
  while WinForms construction failed.
- Root cause/audit: Control.ResizeRedraw and
  Control.DoubleBuffered are protected. Direct assignments were
  Form ResizeRedraw/DoubleBuffered, TitlePanel ResizeRedraw,
  ProgressTrack ResizeRedraw, ResizeGrip ResizeRedraw, and
  prompt ResizeRedraw/DoubleBuffered. Assigned-property audit
  found no other known protected WinForms members. CreateParams
  and WndProc are only inside the C# LakeSongUpdaterForm subclass.
  No PowerShell 7-only syntax/cmdlets found.
- Repair: LakeSongUpdaterForm and LakeSongUpdaterPanel set
  ControlStyles.ResizeRedraw | OptimizedDoubleBuffer |
  AllPaintingInWmPaint through SetStyle in constructors and call
  UpdateStyles. Main form/prompt use the form subclass; title,
  error accent, progress track, and resize grip use the panel
  subclass. Direct protected assignments removed.
- Static updater audit: 18 passed, 0 failed, including regression
  forbidding direct .ResizeRedraw/.DoubleBuffered assignment,
  subclass SetStyle, prompt/form/panel types, visible/taskbar/
  foreground code, prompt-first, source-current skip, previous/
  full changelog, accessible native controls, protected-property
  allowlist, PowerShell 5.1 syntax, and exact payload copies.
- Godot import exit 0. Script checks exit 0 for main, menu_system,
  version_info, updater_payload, and test_runner.
- Self-test exit 0: SELFTEST RESULT: 355 passed, 0 failed.
  VERSIONLINK text=Version 0.9.1 · Build 12. whats_new=4.
- Leak test exit 0, LEAKTEST DONE, orphans=0 at all 23 samples,
  rss_kb=-1 (RSS unmeasurable in sandbox). Baseline objects=2770
  nodes=597 static_mem=45811407. Final objects=3171 nodes=669
  static_mem=59683883 video_mem=0 audio_children=12.
  Placed-block cycles flat at objects=3171,
  static_mem=59683703 across cycles 0-2.
- Localhost multiplayer with shared PIN: host present_pin ok=true,
  MPTEST HOST PASS; MPTEST CLIENT PASS; dry_grass=1 and wooden/
  stone blocks synced. In-person LAN/PIN discovery not claimed.
- Windows export exit 0, PE32+ x86-64 GUI. LakeSong.exe
  109740024 bytes, SHA-256
  4a487f3423f67793cecbdc97e256afe2fb4b94a12989214f671bec08829d113e.
  Exact LakeSong-Updater.bat (1010 bytes), LakeSong-Updater.ps1
  (83538 bytes), and LakeSong-Updater.vbs (1374 bytes) payload
  bytes verified inside exe, one occurrence each.
- Prepared locally only; not committed or published. Unverified:
  Windows GUI/prompt construction/rendering, foreground/taskbar,
  minimize/restore/maximize, source-current skip, previous-version
  handoff, Check for Updates, speech/audio, AccessKit/NVDA/JAWS/
  Narrator, partner playtest, in-person LAN, Windows RAM/exit.

## v0.9.2 Build 13 Options return/focus/leak audit (2026-12-14, first candidate; superseded)

- Partner conflict check before edits: GitHub main
  2f91a22df56cdd1be07125a49869bd29eb28227f, Latest v0.9.1,
  0 open PRs, no partner/newer/conflicting work found.
- Backup before edits:
  backups/lakesong-pre-v0.9.2-options-return-focus-2026-12-14.zip,
  2595524 bytes, 148 entries, timestamp
  2026-12-14T19:33:15-06:00, testzip None, required files present
  and byte-identical to pre-edit canonical files, SHA-256
  dfface14e2c4e22ff594ae89985a77d3ca62ee1183c74613817766597b6de167.
- Windows evidence: v0.9.1 Test speech worked; Options at 160%
  traversed to Back to main menu (Escape).; main menu announced
  "New Game."; game reported unresponsive; Task Manager Godot
  about 177 MB, low CPU. Exact post-return input sequence and
  foreground state were not established.
- Reproduction before repair, rendered Linux/Xvfb and headless
  synthetic Input.parse_input_event at 1280x720, 160% text:
  main Options -> Test speech -> Back left MainMenuPanel visible,
  focus owner Options., announcement New Game.; Down moved to
  Help (H)., proving focus/announcement disagreement. Main Options
  Escape repeated it. Pause Options Back/Escape left focus Options.
  with announcement Resume (Escape).. Arrows/Tab worked in Linux;
  complete Windows unresponsiveness was not reproduced. Linux TTS
  synth errors are sandbox speech absence, not Windows evidence.
- Root cause: non-atomic return. show_panel focused/spoke the
  destination default, then _close_options silently refocused the
  remembered Options. entry. Related softlock states: first-visible
  panel list order could mask the intended panel; hidden full-screen
  panels had no explicit mouse-ignore state; hidden controls could
  record intended focus and speak; activation_in_progress had no
  watchdog if a callable aborted. Any of those can leave activation
  blocked or input routed to the wrong panel.
- Repair: explicit active_panel normalization to exactly one
  visible/input-active panel before keyboard/mouse/focus/activation;
  hidden panels mouse-ignore, focus released, hidden focus/speech/
  activation rejected; atomic preferred-entry show_panel transitions
  for Options/Help/What's new/Keybinds/Join/show-menu/return-menu;
  intended entry focused and announced once; activation watchdog
  1000 ms; audio shutdown late-call player-pool guard. Separate
  menu/system nodes, selected-item speech, Escape/H scope preserved;
  no Speech Voice button/voice enumeration.
- Import exit 0. Script checks exit 0: scripts/main.gd,
  scripts/menus/menu_system.gd, scripts/systems/input_system.gd,
  scripts/systems/network_system.gd,
  scripts/systems/version_info.gd, scripts/audio.gd,
  scripts/tests/test_runner.gd.
- Self-test exit 0: SELFTEST RESULT: 364 passed, 0 failed.
  VERSIONLINK text=Version 0.9.2 · Build 13. whats_new=5.
  OPTIONSRETURN active=MainMenuPanel owner=Options. spoken=Options.
  New checks cover main/pause Back and Escape, Test speech, arrows,
  Tab/Shift+Tab, Enter/Space, stale multiple-visible panels, hidden
  button activation, and activation watchdog.
- Leak test exit 0: LEAKTEST RESULT failures=0 []; LEAKTEST DONE.
  26 samples, orphans=0 at every sample. Baseline rss_kb=663328
  hwm_kb=914856 objects=2775 resources=56 nodes=598
  static_mem=46136077. Options route: 3x100 iterations, each main
  Back/Escape and pause Back/Escape = 1200 returns, Test speech and
  Test sound/ping/music cues, periodic help/inventory/campfire/log/
  keybind rebuilds. options_return_0 rss_kb=722348 objects=3038
  resources=56 nodes=662 static_mem=56700421;
  options_return_2 rss_kb=722348 objects=3038 resources=56
  nodes=662 static_mem=56706929. Slope over 200 iterations/800
  returns: objects/resources/nodes/RSS/signal_connections/
  audio_streams/mat_cache/mesh_cache/timers/tweens delta=0;
  static_mem delta=6508 bytes (3254 per 100 iterations).
  Final rss_kb=722476 hwm_kb=914856 objects=3176 resources=56
  nodes=670 orphans=0 static_mem=59759473 video/texture/buffer=0
  in headless rendering, log=50, chat_lines=100, crash_lines=40,
  audio_children=12, audio_players=10, audio_streams=24,
  mat_cache=37, mesh_cache=29, signal_connections=2993, timers=1,
  tweens=0. Linux editor/headless RSS/HWM and static_max are
  sandbox measurements, not Windows RAM proof. No exit leak warning
  appeared in self-test/leak logs.
- Screenshots exit 0, 13 PNGs. menu_return and menu_return_160:
  panel=MainMenuPanel owner=Options. spoken=Options.
  announce_visible=true; inspected focus outline, announcement,
  Check for Updates, Version 0.9.2 Build 13. Xvfb V-Sync/audio/TTS
  errors are sandbox limits.
- Rendered mouse route exit 0 at 160%: before owner=Options.
  spoken=Options.; hover Join Game. spoke Join Game.; click opened
  JoinPanel owner=Join with PIN. spoken=Join with PIN.
- Localhost multiplayer, clean client copy and separate homes,
  shared PIN: host exit 0, client exit 0, present_pin ok=true,
  MPTEST HOST PASS, MPTEST CLIENT PASS, dry_grass=1 and wooden/
  stone blocks synced. Discovery broadcast err=1 in sandbox;
  in-person LAN/PIN discovery not claimed.
- First-candidate Windows export exit 0, PE32+ x86-64 GUI. LakeSong.exe
  109752136 bytes, SHA-256 465e08c5b8d2792008f65c236e33c5a870d19f4fb0345056adca62e31eee2974. Exact
  LakeSong-Updater.bat (1010 bytes), LakeSong-Updater.ps1
  (83538 bytes), and LakeSong-Updater.vbs (1374 bytes) payload
  bytes verified inside exe, one occurrence each.
- Windows publication gate: local candidate .exe tested on Windows
  before publication; Task Manager memory after warm-up, repeated
  Options/main-menu cycles, and several minutes idle; continued
  growth or unresponsive return blocks publication; GitHub release
  only after local evidence and Windows candidate result pass.
- First candidate was superseded by the retention/freeze candidate
  below after the Windows Announcement amount freeze report.


## v0.9.2 backup retention + Announcement amount freeze audit (2026-12-14)

- Partner check before edit: main 2f91a22df56cdd1be07125a49869bd29eb28227f,
  Latest v0.9.1, 0 open PRs, no partner/newer/conflicting work.
- Pre-edit backup backups/lakesong-pre-v0.9.2-backup-retention-2026-12-14.zip,
  2026-12-14 19:45:19 CST, 2929935 bytes, 155 entries, testzip None,
  every entry byte-identical to canonical file, SHA-256
  4cc3d41ca5fd8112e2583c1c53b8aa5f838e4826b02bd1a1bbe6b70457a8cef1.
- Retention: first update prompt before Godot-files prompt/download/
  replacement; Keep latest 1 / 3 / manual; about 110 MB each;
  Defer/Escape/X no save/no deletion/asks next update; persisted
  backup_retention preserving unknown/existing settings;
  -ChooseBackupRetention changes later; console equivalent;
  CheckOnly/noninteractive safe defer. Prune only after successful
  verified backup-creating update, exact dated game/source names,
  parent/reparse checks, failure logged without rollback. Logs
  rotate 256 KiB + one .1; stale exact temp/staging cleanup;
  updater .old keep latest one per file.
- Static retention audit exit 0: STATIC RETENTION AUDIT 32 passed,
  0 failed. Includes prompt/settings/prune/log/protected-property/
  PS5.1 checks and temp-folder simulation keep 1/3/manual,
  unrelated/current/save preservation, invalid setting handling.
  No PowerShell runtime in sandbox at that stage; Windows prompt
  behavior was verified later, while actual pruning remains
  unverified.
- Freeze sequence: Main menu -> Options -> arrows + Enter on
  Announcement amount.; read normal; music continued; window
  could not move/close, Alt+Tab no effect, Task Manager close;
  177.1-177.2 MB, CPU near 0. Exact main-thread block not
  reproduced in Linux. Audit found rapid focus TTS stop/speak
  pairs, settings save on every apply, per-frame recursive focus
  recording, and UI sound per focus as blocking/thrash risks.
  Repair preserves working speech/music/audio: 120 ms latest-only
  TTS coalescing, native DisplayServer interrupt single call,
  explicit stop only for Stop speech/Speech Off, 80 ms UI-move
  coalescing, 300 ms settings-save debounce, unchanged-focus
  guard cache, capped long-frame/slow-TTS/window-focus log.
- Regression: announcement amount enter cycles speech settings
  focus PASS (minimal/normal/verbose synthetic Enter, focus kept,
  last_spoken exact, debounced settings file verified).
- Import/script checks exit 0. Self-test exit 0: 365 passed,
  0 failed, whats_new=6. Leak exit 0, 26 samples orphans=0,
  options_return_0 objects=3049 rss_kb=1095496 static=57112106;
  options_return_2 objects=3050 rss_kb=1095496 static=57120194;
  final objects=3180 nodes=671 orphans=0 static=60155070;
  LEAKTEST RESULT failures=0 []; LEAKTEST DONE.
- Shots exit 0; menu_return/menu_return_160 owner/spoken Options.
  Localhost MP host/client exit 0, present_pin ok=true, PASS/PASS.
- Export exit 0 PE32+ x86-64 GUI, 109785800 bytes, SHA-256
  9986dca8aceaa360dcaaa09ba99634d191b29737bdcd4932ededdb68ed0d74dc;
  exact updater payloads once each, ps1 98116 bytes.
- At that stage publication was blocked pending Windows candidate
  gate/user authorization; both were completed later.


## v0.9.2 publication finalization (2026-12-14)

- Partner/conflict check before finalization edits: GitHub main
  2f91a22df56cdd1be07125a49869bd29eb28227f, Latest v0.9.1,
  0 open PRs, no partner/newer/conflicting work found.
- Backup before finalization edits:
  backups/lakesong-pre-v0.9.2-publication-finalize-2026-12-14-202936.zip,
  3012438 bytes, 7 entries, contents verified with unzip -t,
  SHA-256 6465857f553488065fbff752aa1db9d3ce22c178be4a929630466aa33831ee33.
- Final executable: LakeSong.exe, 109785800 bytes, SHA-256
  9986dca8aceaa360dcaaa09ba99634d191b29737bdcd4932ededdb68ed0d74dc,
  byte-identical to candidate
  LakeSong-0.9.2-13-C02-retention-freeze-1.exe.
- Windows evidence: Announcement amount freeze reported fixed;
  Task Manager after cycles showed Godot Engine 155.6 MB; video
  showed responsive Options/Announcement amount cycles, Godot
  Engine memory samples 185.3, 187.0, 187.7, 192.5, 190.1, and
  187.1 MB, normal exit, and process gone after exit. Retention
  prompt video verified prompt order, deferral reappearance,
  Keep latest 3 backups each. saved choice, and third-run prompt
  suppression.
- Publication was authorized by the user on 2026-12-14 after the
  Windows candidate evidence. This finalization step did not
  commit or publish.
- Still unverified: actual backup pruning after a successful
  backup-creating update, AccessKit/NVDA/JAWS/Narrator, partner
  playtest/blind playability, and in-person LAN.


## v0.9.3 Build 14 updater race audit (2026-12-14, local candidate)

- Partner/conflict check: GitHub main
  3f79fa0cd98a635984878dd02cdc30b1e093c454, Latest v0.9.2,
  0 open PRs, no partner/newer/conflicting work found.
- Pre-edit backup:
  backups/lakesong-pre-v0.9.3-updater-race-2026-12-14-204727.zip,
  41777171 bytes, 137 entries, unzip -t no errors, SHA-256
  abecedebbd8c1737255f226aada58f526e5ba610291dc80e136b94376f4cbd41.
- Windows evidence supplied: installed v0.9.1 Check for Updates
  launched updater, checking/downloading v0.9.2; updater window
  disappeared/behind Explorer around 17.5 percent; second
  LakeSong-Updater.vbs launch showed retention prompt, Keep latest
  3 backups each. selected, second updater downloaded same v0.9.2
  concurrently; race ended Update failed "Cannot create a file
  when that file already exists", current LakeSong.exe untouched,
  log F:\LakeSong\lakesong-updater.log, many backups remained and
  pruning was not reached.
- Root cause: no single-instance lock; fixed temp/manifest/package/
  source/checksum/staging names; second-resolution backup names;
  non-atomic settings/manifest/previous-version writes; shared
  logs/launch logs; fixed .new staging and force-overwrite swap
  helper. Either updater could delete/truncate/create files owned
  by the other.
- Repair: folder-hash named mutex, abandoned-mutex recovery,
  second-launch wake event + clear already-running announcement +
  exit before prompts/download/deletion; active prompt/updater
  restored normal/taskbar/foreground on wake; taskbar flash on
  status transition when not foreground. Run-unique temps,
  attempt-unique CreateNew downloads, unique staging directories,
  unique dated backups without overwrite, retention patterns accept
  old and unique names, atomic text writes, sharing/retry log
  appends, launch-log fallback, 24-hour exact stale-temp cleanup
  without deleting legacy fixed temps, mutex-protected no-force
  swap helper, unique game-installer staging preserving different
  existing .new sentinel as pending.
- Exit-log assessment: unreferenced static string/Pages in use is
  separate from updater race; file-exists line is consistent with
  shared launch-log/process collision. Safe fixes: clear pending
  speech, stop native Windows TTS in quit route, stop discovery/
  join peers, close crash-log handles, retain audio shutdown.
  Exact Windows cause unverified.
- Static race audit exit 0: STATIC RACE AUDIT 27 passed, 0 failed.
  Covers mutex scope/abandoned recovery, second-launch order/no
  work, wake/timer/flash, retention-before-Godot order, unique
  temps/attempts/staging/backups, atomic writes, log sharing,
  stale cleanup, prune patterns, helper, launch logs, protected
  WinForms properties, installer sentinel/helper, exact payloads,
  and simulations for lock refusal, 1000 unique run IDs, keep-3
  pruning, 50 atomic replaces, 20 log appends.
- Godot 4.7.2 standard import exit 0; script checks exit 0 for
  main, menu_system, version_info, updater_payload,
  updater_installer_system, speech_system, test_runner.
- Self-test exit 0: VERSIONLINK text=Version 0.9.3 · Build 14.
  whats_new=5; OPTIONSRETURN active=MainMenuPanel owner=Options.
  spoken=Options.; SELFTEST RESULT: 367 passed, 0 failed.
- Leak test rendered Xvfb exit 0: LEAKTEST RESULT failures=0 [];
  LEAKTEST DONE; orphans=0 at all samples; 1200 Options returns;
  options_return_0 objects=3026 rss_kb=2204176 static=66097481;
  options_return_2 objects=3026 rss_kb=2204176 static=66103521;
  slope objects/resources/nodes/RSS/signals/audio streams/caches
  delta 0, static +6040 bytes over 200 iterations; final
  objects=3166 nodes=670 orphans=0 static=72487192. Linux RSS is
  sandbox evidence, not Windows RAM proof.
- Localhost multiplayer shared PIN: host exit 0, present_pin
  ok=true, MPTEST HOST PASS; client exit 0, MPTEST CLIENT PASS;
  dry_grass=1 and wooden/stone blocks synced. Sandbox discovery
  broadcast err=1; in-person LAN not claimed.
- Export exit 0, PE32+ x86-64 GUI. Candidate
  candidate/LakeSong-0.9.3-14-C03-updater-race-2.exe byte-identical
  to LakeSong.exe, 109814072 bytes, SHA-256
  bbf42b1fe6f56beb3bfea00d816912b2611a863965144bbe9012a9bbbba99567.
  Exact updater payload bytes occur once each inside exe
  (bat 1010, ps1 111372, vbs 1374 bytes).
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
