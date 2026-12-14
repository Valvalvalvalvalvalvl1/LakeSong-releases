extends Node
## Updater installer system: LakeSong.exe carries the current Win98
## updater (LakeSong-Updater.bat/.ps1/.vbs) embedded as exact bytes
## (scripts/systems/updater_payload.gd, plain copies in
## updater_payload/). On exported Windows startup the game compares
## the updater files beside the executable with the embedded payload
## and installs/updates any that are missing or different, so the
## updater is one of the things that updates: an old pre-v3 updater
## only has to download the new LakeSong.exe once, the game then
## installs the Win98 updater on launch, and the next double-click
## of LakeSong-Updater.vbs shows the small Win98 popup with no cmd
## window and no manual extraction.
##
## Safety: never overwrite in place. New bytes go to "<name>.new",
## are read back and hash-verified, the old file is renamed to a
## dated ".old-<stamp>" backup, then ".new" is renamed into place.
## Renaming (not overwriting) means a still-running old cmd/PowerShell
## keeps reading its own renamed file unchanged. If a rename fails
## because a file is locked, the verified ".new" stays staged, a
## hidden swap helper retries after the old updater exits, and the
## next launch retries as well. Any failure leaves the old updater
## untouched where possible, is logged, and never stops the game.
## Separate Godot node; host is the LakeSong coordinator.

const Payload := preload("res://scripts/systems/updater_payload.gd")

var host: Node
# Test injection: names treated as locked (rename refused).
var simulate_locked: Array = []
# Real Windows runs may spawn the staged swap helper; tests may not.
var allow_helper := false

const LOG_NAME := "lakesong-updater-install.log"


func payload_bytes(file_name: String) -> PackedByteArray:
	return Marshalls.base64_to_raw(str(Payload.PAYLOADS[file_name]))


func payload_sha256(file_name: String) -> String:
	return str(Payload.PAYLOAD_SHA256[file_name])


func _sha256_hex(bytes: PackedByteArray) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(bytes)
	return ctx.finish().hex_encode()


func _read_bytes(path: String) -> PackedByteArray:
	if not FileAccess.file_exists(path):
		return PackedByteArray()
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return PackedByteArray()
	var bytes := f.get_buffer(f.get_length())
	f.close()
	return bytes


func _write_bytes(path: String, bytes: PackedByteArray) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(bytes)
	f.flush()
	f.close()
	return true


func _log(dir_path: String, line: String) -> void:
	var path := dir_path.path_join(LOG_NAME)
	var existing := ""
	if FileAccess.file_exists(path):
		var rf := FileAccess.open(path, FileAccess.READ)
		if rf:
			existing = rf.get_as_text()
			rf.close()
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(existing)
		f.store_string("%s %s\n" % [Time.get_datetime_string_from_system(), line])
		f.flush()
		f.close()


func _stamp() -> String:
	var t := Time.get_datetime_dict_from_system()
	return "%04d%02d%02d-%02d%02d%02d" % [t.year, t.month, t.day, t.hour, t.minute, t.second]


# Install/update updater files in dir_path (default: beside the
# executable). Returns {ok, changed, pending, installed, current,
# failed, message}. Never crashes; failures are reported, and the
# old updater is left untouched where possible.
func install_if_needed(dir_override: String = "") -> Dictionary:
	var dir_path := dir_override
	if dir_path == "":
		dir_path = OS.get_executable_path().get_base_dir()
	var result := {
		"ok": true, "changed": false, "pending": false,
		"installed": [], "current": [], "failed": [], "message": "",
	}
	var pending_swaps: Array = []  # {new_path, dest_path, backup_path}
	for file_name in Payload.PAYLOADS.keys():
		var dest := dir_path.path_join(file_name)
		var wanted := payload_bytes(file_name)
		if _sha256_hex(wanted) != payload_sha256(file_name):
			result.failed.append(file_name)
			_log(dir_path, "payload hash mismatch for %s; skipped" % file_name)
			continue
		if FileAccess.file_exists(dest) and _read_bytes(dest) == wanted:
			result.current.append(file_name)
			continue
		# Stage verified new bytes beside the destination.
		var new_path := dest + ".new"
		if not _write_bytes(new_path, wanted) or _read_bytes(new_path) != wanted \
				or _sha256_hex(_read_bytes(new_path)) != payload_sha256(file_name):
			result.failed.append(file_name)
			DirAccess.remove_absolute(new_path)
			_log(dir_path, "could not stage verified %s; old updater untouched" % file_name)
			continue
		var backup_path := ""
		if FileAccess.file_exists(dest):
			backup_path = dest + ".old-" + _stamp()
			if file_name in simulate_locked \
					or DirAccess.rename_absolute(dest, backup_path) != OK:
				# Locked (old updater still running) or rename refused:
				# keep verified .new staged for helper/next launch.
				result.pending = true
				pending_swaps.append({
					"new_path": new_path, "dest_path": dest,
					"backup_path": backup_path,
				})
				_log(dir_path, "%s locked; verified update staged as %s" % [file_name, new_path.get_file()])
				continue
		if DirAccess.rename_absolute(new_path, dest) != OK:
			# Roll the old file back; never leave a missing updater.
			if backup_path != "" and FileAccess.file_exists(backup_path):
				DirAccess.rename_absolute(backup_path, dest)
			result.pending = true
			pending_swaps.append({
				"new_path": new_path, "dest_path": dest,
				"backup_path": backup_path,
			})
			_log(dir_path, "could not move %s into place; staged for retry" % file_name)
			continue
		result.installed.append(file_name)
		result.changed = true
		_log(dir_path, "installed %s%s" % [file_name,
			" (old backed up as %s)" % backup_path.get_file() if backup_path != "" else ""])
	if result.pending and allow_helper and OS.get_name() == "Windows":
		_spawn_swap_helper(pending_swaps)
	if not result.failed.is_empty():
		result.ok = false
		result.message = "Updater update failed for %s. The game will continue; the old updater was left untouched. Details are in %s." % [
			", ".join(result.failed), LOG_NAME]
	elif result.pending:
		result.message = "Updater update will finish after the old updater window closes, or on next launch."
	elif result.changed:
		result.message = "Updater updated."
	else:
		result.message = "Updater already current."
	return result


# Hidden helper that retries the staged rename swap until the old
# updater process exits and releases its files, then deletes
# itself. Written under user:// so nothing extra sits beside the exe.
func _spawn_swap_helper(swaps: Array) -> void:
	var lines: Array[String] = ["@echo off", "set /a tries=0", ":retry"]
	for swap in swaps:
		lines.append("if exist \"%s\" (" % swap.new_path)
		lines.append("  if exist \"%s\" move /y \"%s\" \"%s\" >nul 2>&1" % [
			swap.dest_path, swap.dest_path, swap.backup_path])
		lines.append("  move /y \"%s\" \"%s\" >nul 2>&1" % [swap.new_path, swap.dest_path])
		lines.append(")")
	lines.append("set /a tries+=1")
	var checks: Array[String] = []
	for swap in swaps:
		checks.append("if exist \"%s\" goto wait" % swap.new_path)
	lines.append_array(checks)
	lines.append("goto done")
	lines.append(":wait")
	lines.append("if %tries% GEQ 600 goto done")
	lines.append("timeout /t 1 /nobreak >nul")
	lines.append("goto retry")
	lines.append(":done")
	lines.append("del \"%~f0\"")
	var helper_path := ProjectSettings.globalize_path("user://lakesong-updater-swap.bat")
	var f := FileAccess.open(helper_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string("\r\n".join(lines) + "\r\n")
	f.flush()
	f.close()
	OS.create_process("cmd.exe", ["/c", "start", "/min", "", helper_path])
