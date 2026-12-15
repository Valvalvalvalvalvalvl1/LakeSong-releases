# LakeSong v0.9.4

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

