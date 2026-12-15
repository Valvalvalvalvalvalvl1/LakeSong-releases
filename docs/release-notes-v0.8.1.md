# LakeSong v0.8.1

Build 9. Prepared locally only; not published.
LakeSong.exe: 109672232 bytes, SHA-256 70cbd74e81c5e63b1767cf850b53f62cd022cdad18b5588b5cc40254e4663bcb.

What's new in this update:

- Updater downloads no longer stall at 0 bytes.
- No bytes for 30 seconds aborts that attempt and retries, up to
  3 attempts, with clear retry status.
- Progress shows bytes, percent, elapsed time, and attempt, even
  below 1%. Temporary file is flushed as chunks arrive.
- Cancel stays responsive and deletes the partial download.
- Godot-files prompt-first behavior and missing/corrupt file
  check/repair are preserved.

Updater detail: attempts 1-2 use HttpClient with redirects,
TLS 1.2, LakeSong-Updater User-Agent, identity encoding, and
no-cache. Attempt 3 falls back to HttpWebRequest streaming. No
PowerShell web cmdlet/blue progress bar is used. Use
**Godot 4.7.2 standard** for LakeSong-Godot editing files
(GDScript; no .NET/Mono required).

Accessibility guidance remains Princeton OIT Write Accessible
Code: https://oit.princeton.edu/services/digital-accessibility/write-accessible-code
Win98 updater palette: https://www.color-hex.com/color-palette/1054902
The Win98 style applies only to the updater window; the game
window remains a normal Godot window. No WCAG certification is
claimed.

Test evidence: static updater checks 25/0; import/script checks
exit 0; self-test 292/0; leak test exit 0 with orphans 0 at all
20 samples and RSS unmeasurable in sandbox; localhost MP
host/client PASS with shared PIN; Windows export exit 0; exact
updater payload bytes verified inside LakeSong.exe.

Unverified: Windows execution of the new updater against GitHub,
real stall/retry behavior, Godot prompt/source/integrity routes,
audio/speech, AccessKit/NVDA/JAWS/Narrator, partner playtest,
in-person LAN, and Windows RAM/exit. An already-running old
updater does not gain this repair until the new updater executes.
