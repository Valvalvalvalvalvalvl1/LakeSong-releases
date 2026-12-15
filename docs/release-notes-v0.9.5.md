# LakeSong v0.9.5 (Build 16) — startup freeze speech isolation

## What's new

- Fixed the window freezing when the game opens.
- Speech now runs separately, so a speech problem cannot freeze the game.
- Startup speaks one combined message instead of two in a row.

## Failure evidence (2026-12-14/15)

Fresh `F:\LakeSong\LakeSong.exe` (published v0.9.4 Build 15) after
SmartScreen "Run anyway": main menu rendered showing Version 0.9.4
Build 15 and "Updater updated.", music continued, window could not
move/minimize/close, Godot Engine 190.0 MB at 0% CPU, user closed
it via Task Manager. Only log in the folder was the updater-install
log (bat/ps1/vbs installed). The v0.9.4 executable had
launched separately and Options worked; installed v0.9.3 worked.
Same signature as the v0.9.2 Options → Announcement amount freeze:
music continued, window immovable, low CPU.

## Root cause

Godot's Windows TTS driver (SAPI) enumerates every installed voice
token inside `process_events()` for each utterance, even when the
voice id is empty, on the game main thread. A hung voice/audio
endpoint therefore blocks the whole window at 0% CPU while the
audio thread keeps music playing. Startup made it worse: the main
menu utterance and "Updater updated." were two back-to-back
utterances, the second interrupting/purging the first about 120 ms
after launch. Confidence: high for the blocking route; which voice
token/endpoint hung on the user's machine is unverified.

## Repair

- Windows speech is isolated in a separate bounded PowerShell
  helper process (`scripts/systems/speech_helper_system.gd`,
  System.Speech, default voice only). The game never calls native
  SAPI on the main thread and has no native fallback on Windows.
- One JSON line per utterance over loopback TCP with a per-launch
  token; latest-utterance-only queue (bounded to 1); text capped at
  500 chars; acknowledgement watchdog kills/restarts only the
  helper (max 3 start attempts, then visual/log announcements).
- Startup is one combined utterance: menu line plus updater result.
- Persisted settings are sanitized at load (speech rate/volume,
  announce amount, brightness, saturation, FOV, text scale).
- Flushed startup breadcrumbs in the bounded crash log:
  settings loaded, UI built, updater install begin/done, menu
  shown, speech helper start/ready/restart/failed.

## Evidence

- Partner/conflict check: main 74e7cc3, Latest v0.9.4, no new
  branches or partner work.
- Pre-edit backup:
  backups/lakesong-pre-v0.9.5-startup-freeze-speech-isolation-2026-12-15-0622.zip
  (412966 bytes, 138 entries, SHA-256
  94fc083f65687d593a49e7be015148b2e2fcf5a9f8fa6bc5bad1854021c99af5,
  unzip -t OK).
- Baseline self-test before edits: 372 passed, 0 failed.
- Godot import exit 0, no script errors. Self-test 378 passed,
  0 failed (6 new v0.9.5 checks: helper routing, bounded latest
  queue, helper script bounds/loopback/token/no enumeration,
  sanitize volume/rate, damaged settings sanitized, one combined
  startup utterance). Leak test exit 0, failures=0, orphans=0.
- Export exit 0. LakeSong.exe, 109859600 bytes, SHA-256
  4ccc78c219ba1bfcc99ad6ec5864f532dd97eedd2944680cc20f26dba83e496b,
  PE32+ x86-64 GUI. Exact updater payloads once each in exe
  (.bat 1504, .ps1 134970, .vbs 2114 bytes); speech helper script
  compiled into the pack (export log savepack entry).

## Windows evidence

- 2026-12-15: v0.9.5 Build 16 works on the user's Windows machine.
  Publication authorized by the user on 2026-12-15.

## Unverified

- Speech audibility/latency detail through the helper, helper
  restart behavior if speech hangs again, and RAM after warm-up
  and idle remain unverified in detail.
- AccessKit/NVDA/JAWS/Narrator, partner playtest/blind playability,
  in-person LAN/PIN, long-session RAM/exit remain unverified.
