extends Node
## VersionInfo: single source for LakeSong version, build, and the
## brief "What's new in this update" entries shown from the main menu.
## Separate Godot node/script per the architecture rule.

const VERSION := "0.8.1"
const BUILD := 9
const TAG := "v0.8.1"
const WHATS_NEW_TITLE := "What's new in this update"
const WHATS_NEW_ENTRIES: Array[String] = [
	"• This is 0.8.1, Build 9. Updater downloads no longer stall at 0 bytes.",
	"• No bytes for 30 seconds aborts that attempt and retries, up to 3 attempts.",
	"• Progress shows bytes, percent, elapsed time, and attempt, even below 1%.",
	"• Cancel stays responsive. Godot-files prompt and file repair are preserved.",
]

func display_text() -> String:
	return "Version %s · Build %d." % [VERSION, BUILD]

func accessible_name() -> String:
	return display_text()

func accessible_description() -> String:
	return "Link button. Current LakeSong version %s, build %d. Press Enter or Space to open What's new in this update." % [VERSION, BUILD]

func whats_new_entries() -> Array[String]:
	return WHATS_NEW_ENTRIES.duplicate()
