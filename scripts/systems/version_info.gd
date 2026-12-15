extends Node
## VersionInfo: single source for LakeSong version, build, brief
## "What's new" entries, and the plain-language on-device changelog.
## Separate Godot node/script per the architecture rule.

const VERSION := "0.8.2"
const BUILD := 10
const TAG := "v0.8.2"
const WHATS_NEW_TITLE := "What's new in this update"
const WHATS_NEW_ENTRIES: Array[String] = [
	"• This is 0.8.2, Build 10. Updater window layout fills its capped size.",
	"• Maximized updater and Godot prompt spacing is distributed, with no stray lines.",
	"• Minimized updater restores from taskbar or Alt-Tab; download continues.",
	"• Focus returns to Cancel or Close after restore. Prompt and repair preserved.",
	"• Added a link below to open all changes since the last update.",
	"• Removed the Speech Voice button. Speech uses the default system voice.",
	"• Removed the large bottom announcement bar; earlier display restored.",
]
# Cumulative plain-language changelog. Future releases add one
# version group here; entries use Added/Improved/Removed/Fixed and
# contain no code, file, or internal references.
const CHANGELOG: Array[Dictionary] = [
	{"version": "0.8.0", "entries": [
		"Added: A version and build link on the main menu.",
		"Added: A What's new list for the most recent update.",
		"Added: Separate volume controls for all sound, music, pings, and effects.",
		"Added: Test buttons for sound, pings, and music.",
		"Added: A choice to download editing files into their own folder.",
		"Added: Checks for missing or damaged files, with repair when needed.",
		"Improved: Menu words are shorter and stay inside their panels at every text size.",
		"Improved: Options can be opened from the pause menu while playing.",
		"Fixed: Game sound now plays.",
	]},
	{"version": "0.8.1", "entries": [
		"Fixed: Updates no longer sit at no progress when a download stalls.",
		"Improved: Stalled downloads try again, up to three attempts.",
		"Improved: Download progress shows amount, percent, time, and attempt.",
		"Improved: Cancelling an update stays responsive and removes the partial download.",
	]},
	{"version": "0.8.2", "entries": [
		"Improved: The updater window fills its larger size with evenly spaced content.",
		"Improved: The editing-files prompt uses the same evenly spaced layout.",
		"Fixed: Stray lines no longer remain after resizing the updater.",
		"Fixed: A minimized updater can be restored from the taskbar or Alt-Tab.",
		"Improved: Downloads continue while the updater is minimized.",
		"Improved: Focus returns to the main button after the updater is restored.",
		"Added: A link to open all changes since the last update as plain text.",
		"Removed: The Speech Voice button. Speech now uses the default system voice.",
		"Removed: The large bottom announcement bar.",
		"Restored: The earlier announcement display.",
	]},
]
const SETTINGS_PATH := "user://lakesong_settings.cfg"
const CHANGELOG_PATH := "user://LakeSong-changes.txt"
const PREVIOUS_VERSION_RECORD := "lakesong-previous-version.txt"

var previous_version := ""
var last_launched_version := ""
var settings_path_override := ""
var updater_record_path_override := ""
var changelog_path_override := ""
var shell_open_override: Callable
var last_changelog_path := ""

func display_text() -> String:
	return "Version %s · Build %d." % [VERSION, BUILD]

func accessible_name() -> String:
	return display_text()

func accessible_description() -> String:
	return "Link button. Current LakeSong version %s, build %d. Press Enter or Space to open What's new in this update." % [VERSION, BUILD]

func whats_new_entries() -> Array[String]:
	return WHATS_NEW_ENTRIES.duplicate()

func _version_parts(value: String) -> Array[int]:
	var clean := value.strip_edges().trim_prefix("v")
	var bits := clean.split(".")
	if bits.size() != 3:
		return []
	var parts: Array[int] = []
	for bit in bits:
		if not bit.is_valid_int() or int(bit) < 0:
			return []
		parts.append(int(bit))
	return parts

func is_valid_version(value: String) -> bool:
	return _version_parts(value).size() == 3

func compare_versions(a: String, b: String) -> int:
	var pa := _version_parts(a)
	var pb := _version_parts(b)
	if pa.is_empty() or pb.is_empty():
		return 0
	for i in 3:
		if pa[i] != pb[i]:
			return -1 if pa[i] < pb[i] else 1
	return 0

func changelog_groups_since(previous: String) -> Array[Dictionary]:
	var groups: Array[Dictionary] = []
	var known := is_valid_version(previous)
	for group in CHANGELOG:
		var group_version := str(group["version"])
		if compare_versions(group_version, VERSION) > 0:
			continue
		if not known:
			# Unknown previous version: current release only.
			if group_version == VERSION:
				groups.append(group)
		elif compare_versions(group_version, previous) > 0:
			groups.append(group)
	return groups

func changelog_text(previous: String = "") -> String:
	var prev := previous if previous != "" else previous_version
	var lines: Array[String] = []
	lines.append("LakeSong changes")
	lines.append("")
	if not is_valid_version(prev):
		lines.append("Previous version unknown. Showing changes in version %s only." % VERSION)
	elif compare_versions(prev, VERSION) >= 0:
		lines.append("Already on version %s. No new additions since the last update." % VERSION)
		lines.append("Changes in this version are listed below for reference.")
	else:
		lines.append("All additions since version %s, up to version %s." % [prev, VERSION])
	lines.append("")
	var groups := changelog_groups_since(prev)
	if groups.is_empty() and is_valid_version(prev) and compare_versions(prev, VERSION) >= 0:
		groups = changelog_groups_since("")
	for group in groups:
		lines.append("Version %s" % str(group["version"]))
		for entry in group["entries"]:
			lines.append("- " + str(entry))
		lines.append("")
	return "\n".join(lines).strip_edges() + "\n"

func _settings_path() -> String:
	return settings_path_override if settings_path_override != "" else SETTINGS_PATH

func _updater_record_path() -> String:
	if updater_record_path_override != "":
		return updater_record_path_override
	return OS.get_executable_path().get_base_dir().path_join(PREVIOUS_VERSION_RECORD)

func record_launch() -> String:
	var cfg := ConfigFile.new()
	cfg.load(_settings_path())
	var stored_last := str(cfg.get_value("version", "last_launched_version", ""))
	var stored_previous := str(cfg.get_value("version", "previous_version", ""))
	var updater_previous := ""
	var record_path := _updater_record_path()
	if FileAccess.file_exists(record_path):
		var f := FileAccess.open(record_path, FileAccess.READ)
		if f:
			updater_previous = f.get_as_text().strip_edges().trim_prefix("v")
			f.close()
	if is_valid_version(updater_previous) and compare_versions(updater_previous, VERSION) < 0:
		previous_version = updater_previous
	elif is_valid_version(stored_last) and compare_versions(stored_last, VERSION) < 0:
		previous_version = stored_last
	elif is_valid_version(stored_previous) and compare_versions(stored_previous, VERSION) < 0:
		previous_version = stored_previous
	else:
		previous_version = ""
	last_launched_version = VERSION
	cfg.set_value("version", "last_launched_version", VERSION)
	cfg.set_value("version", "previous_version", previous_version)
	cfg.save(_settings_path())
	return previous_version

func open_changelog() -> Dictionary:
	var path := changelog_path_override if changelog_path_override != "" else CHANGELOG_PATH
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "path": path, "message": "Could not create the changes document."}
	f.store_string(changelog_text())
	f.flush()
	f.close()
	last_changelog_path = path
	var opened := false
	if shell_open_override.is_valid():
		opened = bool(shell_open_override.call(path))
	else:
		opened = OS.shell_open(ProjectSettings.globalize_path(path)) == OK
	if not opened:
		return {"ok": false, "path": path, "message": "Changes document created, but it could not be opened."}
	return {"ok": true, "path": path, "message": "Opened all changes since the last update."}
