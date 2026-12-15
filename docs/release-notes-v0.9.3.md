# LakeSong v0.9.3

Build 14. Local candidate only; not committed or published.

What's new in this update:

- Fixed two updaters running at the same time.
- Opening the updater again brings the running updater forward.
- Update files no longer collide during download or backup.
- Backup cleanup can finish after a successful update.

Windows v0.9.2 update evidence: Check for Updates launched the
updater and began downloading v0.9.2. The updater window then
disappeared or went behind Explorer at about 17.5 percent. Launching
LakeSong-Updater.vbs again showed the retention prompt, Keep latest
3 backups each. was selected, and a second updater downloaded the
same release concurrently. The race ended with "Update failed:
Cannot create a file when that file already exists", the current
LakeSong.exe untouched, and many backups still present because
pruning was never reached.

Diagnosis: the updater had no single-instance protection. Both
processes used the same fixed download, manifest, updater-package,
source, checksum, and staging names; second-resolution backup
names; non-atomic settings/manifest/previous-version writes; and
shared log/launch-log paths. Either process could delete, truncate,
or try to create a file the other process already owned.

Repair: a named mutex scoped by a hash of the install folder allows
only one updater per folder. Abandoned mutex recovery handles a
killed or crashed updater without a stale lock file. A second
launch signals the running updater, announces "LakeSong Updater is
already running for this folder" in an accessible native dialog or
console text, and exits before prompts, checking, downloading,
replacement, settings writes, or deletion. The running prompt or
updater window is restored normal, taskbar-visible, and foreground;
status transitions flash the taskbar button if Explorer or another
window is foreground, without repeatedly stealing focus.

Collision safety: every run has a unique run ID. Download,
manifest, updater-package, source, and checksum temp files are
run-unique; each download attempt is unique and created with
CreateNew. Updater and Godot-source staging directories are unique.
Game, Godot-source, and updater rollback backups have unique dated
names and are copied/moved without overwrite. Retention pruning
accepts both old exact dated names and new unique dated names.
Settings, previous-version, and manifest writes use unique
same-folder temp files plus replace/move. Log appends use sharing
and bounded retry; launch logs fall back to a run-unique path if a
previous game still holds the preferred log. Stale cleanup only
removes exact LakeSong temp patterns older than 24 hours and never
deletes legacy fixed temp names a legacy updater could still use.
Updater self-update staging never overwrites a different existing
.new file, and the swap helper acquires the same mutex and swaps
without force-overwrite. The in-game updater installer likewise
uses unique staging, preserves a different existing .new sentinel
as pending, and its helper moves without overwrite.

Retention prompt order and choices, Godot-files prompt and exact
"Do not mention this again." checkbox, integrity/source-current
skip, Win98 updater-only styling, accessibility announcements,
speech, music, and audio are preserved. No Speech Voice button or
voice enumeration returns.

Exit-log audit: Godot unreferenced static string / Pages in use and
"Cannot create a file when that file already exists" in the launch
error log were assessed as separate from the updater race, with
the file-exists line consistent with shared launch-log/process
collision. The game exit route now clears pending coalesced speech,
stops native Windows TTS before teardown, stops discovery/join
peers, closes crash-log file handles, and retains audio shutdown.
Exact Windows exit-log cause remains unverified until candidate
testing.

Use **Godot 4.7.2 standard** for LakeSong-Godot editing files
(GDScript; no .NET/Mono required). Accessibility guidance:
Princeton OIT Write Accessible Code,
https://oit.princeton.edu/services/digital-accessibility/write-accessible-code
Win98 updater palette:
https://www.color-hex.com/color-palette/1054902
No WCAG certification is claimed.

Test evidence: partner conflict check main
3f79fa0cd98a635984878dd02cdc30b1e093c454, Latest v0.9.2, 0 open
PRs. Pre-edit backup
backups/lakesong-pre-v0.9.3-updater-race-2026-12-14-204727.zip,
41777171 bytes, 137 entries, contents verified, SHA-256
abecedebbd8c1737255f226aada58f526e5ba610291dc80e136b94376f4cbd41.
Static race audit 27 passed, 0 failed, including lock, wake,
unique-path, atomic-write, prune-pattern, helper, payload, and
simulation checks. Godot import/script checks exit 0. Self-test
367 passed, 0 failed, whats_new=5. Leak test exit 0, failures=0,
orphans=0 at all samples, 1200 Options returns, post-warmup
Options-return objects/resources/nodes/RSS/signals/caches delta 0
and static memory +6040 bytes over 200 iterations. Localhost
multiplayer host/client PASS with shared PIN. Windows export exit
0, PE32+ x86-64 GUI. Candidate
LakeSong-0.9.3-14-C03-updater-race-2.exe is byte-identical to
LakeSong.exe: 109814072 bytes, SHA-256
bbf42b1fe6f56beb3bfea00d816912b2611a863965144bbe9012a9bbbba99567.
Exact updater payload bytes occur once each inside the exe.

Windows publication gate: test this local candidate .exe on
Windows before publication. Record Task Manager memory after
warm-up, after repeated Options/main-menu cycles, and after
several minutes idle. Continued growth or an unresponsive return
blocks publication. GitHub release only after local evidence and
the Windows candidate result both pass.

Unverified: Windows candidate single-instance/wake/foreground
behavior, completed update and actual backup pruning,
AccessKit/NVDA/JAWS/Narrator, partner playtest/blind playability,
in-person LAN, and exact Windows exit-log behavior. Sandbox
results are not Windows proof.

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
