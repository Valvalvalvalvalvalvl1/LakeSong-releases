# LakeSong v0.8.2

Build 10. Prepared locally only; not published.

What's new in this update:

- Updater window layout fills its capped maximized size.
- Status, version, progress, detail, and button spacing is
  distributed with table layouts; no vast empty middle or stray
  resize lines.
- Godot-files prompt layout uses the same distributed table
  layout.
- Minimized updater restores from the taskbar or Alt-Tab;
  download continues while minimized.
- Focus returns to Cancel or Close after restore; prompt focus
  returns to Download.
- Added a keyboard-focusable What's new link opening a plain-text
  document with all additions since the last update on this
  device, grouped by version when versions were skipped.
- Removed the Speech Voice button. Speech uses the default
  system voice.
- Removed the large bottom announcement bar; earlier plain
  announcement display restored.
- Prompt-first Godot-files behavior, download stall retry, and
  missing/corrupt file check/repair are preserved.

Updater detail: root/content/prompt TableLayoutPanels use
percent rows at 520x300, minimum, and capped 760x520 sizes.
ResizeRedraw and full invalidation prevent stale bevel/gradient
lines. The borderless Win98 form subclass restores native
WS_MINIMIZEBOX/WS_SYSMENU styles and handles SC_MINIMIZE and
SC_RESTORE, because FormBorderStyle None otherwise removes the
native restore path. Use **Godot 4.7.2 standard** for
LakeSong-Godot editing files (GDScript; no .NET/Mono required).

Plain-text changelog behavior: previous version is recorded by
the updater before exe replacement when available and by game
settings last-launched/previous version otherwise. Entries are
plain Added/Improved/Removed/Fixed/Restored text with no code,
file references, or internal jargon. Unknown previous version
shows current version only; same version states no new additions
and lists current changes for reference.

Speech Voice removal reason: the user reported only the Speech
Voice button froze the game and jumped memory use by 5-20%.
Built-in speech, Speech On/Off, speech rate/volume, Test speech,
and Stop current speech remain. No voice-list enumeration or
voice selection remains in game code; old speech-voice settings
are sanitized.

Accessibility guidance remains Princeton OIT Write Accessible
Code: https://oit.princeton.edu/services/digital-accessibility/write-accessible-code
Win98 updater palette: https://www.color-hex.com/color-palette/1054902
The Win98 style applies only to the updater window; the game
window remains a normal Godot window. No WCAG certification is
claimed.

Test evidence: static updater tests 35 passed, 0 failed; Godot
import/script checks exit 0; self-test 307 passed, 0 failed;
leak test exit 0 with orphans 0 at all 20 samples; localhost
multiplayer host/client PASS; screenshots inspected; Windows
export exit 0, PE32+ x86-64 GUI, exact updater payload bytes in
exe. LakeSong.exe: 109694472 bytes, SHA-256
f2788736c7c187f538d1ae62f52f66b5603f94e459d712f935ffa788fcc35ce3.
Full evidence: TEST_REPORT.md. Windows zip 38401541 bytes, SHA-256 372589500d9e716eb22209a4e43efb30d55eb9d26962c71b44f9019d4a94fb2e; source zip 143 entries, extracted hash list 141/141 and self-test pass.

Unverified: Windows maximized/minimized/restore rendering and
taskbar/Alt-Tab behavior, prompt restore, default-voice speech,
changelog document opening, announcement visual comfort,
audio, AccessKit/NVDA/JAWS/Narrator, partner playtest,
in-person LAN, and Windows RAM/exit.
