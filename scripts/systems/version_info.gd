extends Node
## VersionInfo: single source for LakeSong version, build, and the
## brief "What's new in this update" entries shown from the main menu.
## Separate Godot node/script per the architecture rule.

const VERSION := "0.8.0"
const BUILD := 8
const TAG := "v0.8.0"
const WHATS_NEW_TITLE := "What's new in this update"
const WHATS_NEW_ENTRIES: Array[String] = [
	"• Version/build link is at main-menu bottom right. Select it for What's new.",
	"• Keyboard: Down from Exit game reaches link; Up returns. Tab/Shift+Tab include it.",
	"• Semantic Versioning adopted. Past releases unchanged. This is 0.8.0, Build 8.",
	"• What's new entries are selectable. Escape/Close returns focus to link.",
	"• In game, Escape opens pause; choose Options there. Escape returns; Resume resumes.",
	"• Menu text wraps and scrolls at all text sizes. Announcements do not overlap menus.",
	"• Sound cues are louder and checked. Options has Test sound for Windows verification.",
	"• Audio controls: Universal, Music, Ping, Effects sliders/toggles. Speech stays separate.",
	"• Updater asks first about Godot files for LakeSong-Godot. Godot 4.7.2 standard.",
	"• Updater checks/repairs missing or corrupt game, updater, Godot files.",
]

func display_text() -> String:
	return "Version %s · Build %d." % [VERSION, BUILD]

func accessible_name() -> String:
	return display_text()

func accessible_description() -> String:
	return "Link button. Current LakeSong version %s, build %d. Press Enter or Space to open What's new in this update." % [VERSION, BUILD]

func whats_new_entries() -> Array[String]:
	return WHATS_NEW_ENTRIES.duplicate()
