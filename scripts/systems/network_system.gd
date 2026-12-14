extends Node
## Network/gameplay system: LAN discovery, PIN auth, host-authoritative actions, chat, save/load.
## Separate Godot node; host is the LakeSong coordinator (scripts/main.gd).
## State remains on the host and is forwarded through the proxies below,
## so behavior is identical to the pre-refactor monolith.

var host: Node

const Core := preload("res://scripts/core.gd")
const SIZE := 36
const HALF := SIZE / 2
const DEFAULT_PORT := 47770
const DISCOVERY_PORT := 47771
const HOST_BIND_ADDRESS := "*"  # all interfaces: LAN-accessible, not localhost-only
const CAMP := Vector3(-5.0, 0.0, 1.0)
const SAVE_PATH := "user://lakesong_save.json"
const JOIN_TIMEOUT_SECONDS := 20.0

var in_game:
	get: return host.in_game
	set(value): host.in_game = value
var is_host:
	get: return host.is_host
	set(value): host.is_host = value
var inv:
	get: return host.inv
	set(value): host.inv = value
var fire:
	get: return host.fire
	set(value): host.fire = value
var interactables:
	get: return host.interactables
	set(value): host.interactables = value
var removed_ids:
	get: return host.removed_ids
	set(value): host.removed_ids = value
var placed:
	get: return host.placed
	set(value): host.placed = value
var hunger:
	get: return host.hunger
	set(value): host.hunger = value
var saved_player_pos:
	get: return host.saved_player_pos
	set(value): host.saved_player_pos = value
var has_saved_player_pos:
	get: return host.has_saved_player_pos
	set(value): host.has_saved_player_pos = value
var player_pos:
	get: return host.player_pos
	set(value): host.player_pos = value
var yaw:
	get: return host.yaw
	set(value): host.yaw = value
var vel_y:
	get: return host.vel_y
	set(value): host.vel_y = value
var audio:
	get: return host.audio
	set(value): host.audio = value
var partner_marker:
	get: return host.partner_marker
	set(value): host.partner_marker = value
var partner_known:
	get: return host.partner_known
	set(value): host.partner_known = value
var my_id:
	get: return host.my_id
	set(value): host.my_id = value
var join_panel:
	get: return host.join_panel
	set(value): host.join_panel = value
var fire_panel:
	get: return host.fire_panel
	set(value): host.fire_panel = value
var inv_panel:
	get: return host.inv_panel
	set(value): host.inv_panel = value
var chat_log:
	get: return host.chat_log
	set(value): host.chat_log = value
var chat_lines:
	get: return host.chat_lines
	set(value): host.chat_lines = value
var chat_input:
	get: return host.chat_input
	set(value): host.chat_input = value
var ip_input:
	get: return host.ip_input
	set(value): host.ip_input = value
var port_input:
	get: return host.port_input
	set(value): host.port_input = value
var join_button:
	get: return host.join_button
	set(value): host.join_button = value
var join_cancel_button:
	get: return host.join_cancel_button
	set(value): host.join_cancel_button = value
var join_status_label:
	get: return host.join_status_label
	set(value): host.join_status_label = value
var connecting:
	get: return host.connecting
	set(value): host.connecting = value
var join_peer:
	get: return host.join_peer
	set(value): host.join_peer = value
var join_time_left:
	get: return host.join_time_left
	set(value): host.join_time_left = value
var pin_input:
	get: return host.pin_input
	set(value): host.pin_input = value
var join_pin_button:
	get: return host.join_pin_button
	set(value): host.join_pin_button = value
var host_pin:
	get: return host.host_pin
	set(value): host.host_pin = value
var join_pin:
	get: return host.join_pin
	set(value): host.join_pin = value
var searching:
	get: return host.searching
	set(value): host.searching = value
var saw_wrong_pin_host:
	get: return host.saw_wrong_pin_host
	set(value): host.saw_wrong_pin_host = value
var discovery_peer:
	get: return host.discovery_peer
	set(value): host.discovery_peer = value
var discovery_broadcasting:
	get: return host.discovery_broadcasting
	set(value): host.discovery_broadcasting = value
var discovery_timer:
	get: return host.discovery_timer
	set(value): host.discovery_timer = value
var pending_auth:
	get: return host.pending_auth
	set(value): host.pending_auth = value
var last_activation_msec:
	get: return host.last_activation_msec
	set(value): host.last_activation_msec = value
var cook_half_announced:
	get: return host.cook_half_announced
	set(value): host.cook_half_announced = value
var mp_test_mode:
	get: return host.mp_test_mode
	set(value): host.mp_test_mode = value
var mp_test_done:
	get: return host.mp_test_done
	set(value): host.mp_test_done = value

func _crash_log(...args: Array):
	return host.callv("_crash_log", args)
func _quit_clean(...args: Array):
	return host.callv("_quit_clean", args)
func _bound_key(...args: Array):
	return host.callv("_bound_key", args)
func _key_name(...args: Array):
	return host.callv("_key_name", args)
func speak(...args: Array):
	return host.speech_system.callv("speak", args)
func announce(...args: Array):
	return host.speech_system.callv("announce", args)
func ground_top(...args: Array):
	return host.world_system.callv("ground_top", args)
func _point_in_obb(...args: Array):
	return host.world_system.callv("_point_in_obb", args)
func _solids_near(...args: Array):
	return host.world_system.callv("_solids_near", args)
func _depenetrate(...args: Array):
	return host.world_system.callv("_depenetrate", args)
func _build_world_data(...args: Array):
	return host.world_system.callv("_build_world_data", args)
func _refresh_interactable_visuals(...args: Array):
	return host.world_system.callv("_refresh_interactable_visuals", args)
func _build_campfire_visual(...args: Array):
	return host.world_system.callv("_build_campfire_visual", args)
func _refresh_placed_visuals(...args: Array):
	return host.world_system.callv("_refresh_placed_visuals", args)
func _focus_entry(...args: Array):
	return host.menu_system.callv("_focus_entry", args)
func hide_panels(...args: Array):
	return host.menu_system.callv("hide_panels", args)
func show_menu(...args: Array):
	return host.menu_system.callv("show_menu", args)
func return_to_menu(...args: Array):
	return host.menu_system.callv("return_to_menu", args)
func _refresh_fire_panel(...args: Array):
	return host.menu_system.callv("_refresh_fire_panel", args)
func _refresh_inv_panel(...args: Array):
	return host.menu_system.callv("_refresh_inv_panel", args)

func generate_pin() -> String:
	var env_pin = OS.get_environment("LAKESONG_MP_PIN")
	if env_pin.length() == 6 and env_pin.is_valid_int():
		return env_pin
	return "%06d" % randi_range(0, 999999)


func spoken_pin(pin: String) -> String:
	var digits: Array[String] = []
	for ch in pin:
		digits.append(ch)
	return " ".join(digits)


func host_lan_address() -> String:
	for addr in IP.get_local_addresses():
		var a = str(addr)
		if a.count(".") != 3:
			continue
		if a.begins_with("192.168.") or a.begins_with("10."):
			return a
		if a.begins_with("172."):
			var second = int(a.split(".")[1])
			if second >= 16 and second <= 31:
				return a
	return ""


func discovery_packet(pin: String, port: int) -> PackedByteArray:
	return ("LAKESONG1|%s|%d" % [pin, port]).to_utf8_buffer()


func decode_discovery_packet(data: PackedByteArray) -> Dictionary:
	var parts = data.get_string_from_utf8().split("|")
	if parts.size() != 3 or parts[0] != "LAKESONG1":
		return {}
	if parts[1].length() != 6 or not parts[1].is_valid_int():
		return {}
	var port = int(parts[2])
	if port <= 0 or port > 65535:
		return {}
	return {"pin": parts[1], "port": port}


func validate_pin(presented: String) -> bool:
	return host_pin != "" and presented == host_pin


func start_discovery_broadcast() -> void:
	stop_discovery()
	discovery_peer = PacketPeerUDP.new()
	discovery_peer.set_broadcast_enabled(true)
	discovery_peer.set_dest_address("255.255.255.255", DISCOVERY_PORT)
	discovery_broadcasting = true
	discovery_timer = 0.0
	var err = discovery_peer.put_packet(discovery_packet(host_pin, DEFAULT_PORT))
	print("DISCOVERY broadcast first put_packet err=", err, " port=", DISCOVERY_PORT)


func stop_discovery() -> void:
	discovery_broadcasting = false
	searching = false
	if discovery_peer:
		discovery_peer.close()
		discovery_peer = null


func _tick_discovery(dt: float) -> void:
	if discovery_broadcasting and discovery_peer:
		discovery_timer += dt
		if discovery_timer >= 1.0:
			discovery_timer = 0.0
			discovery_peer.put_packet(discovery_packet(host_pin, DEFAULT_PORT))
	# Pending PIN auth deadlines on the host.
	for id in pending_auth.keys():
		pending_auth[id] = float(pending_auth[id]) - dt
		if float(pending_auth[id]) <= 0.0:
			pending_auth.erase(id)
			multiplayer.disconnect_peer(int(id))
	if searching and discovery_peer:
		while discovery_peer.get_available_packet_count() > 0:
			var data = discovery_peer.get_packet()
			var host_ip = discovery_peer.get_packet_ip()
			var found = decode_discovery_packet(data)
			if found.is_empty():
				continue
			if str(found["pin"]) == join_pin:
				var port = int(found["port"])
				stop_discovery()
				speak("Host found on the local network. Connecting.")
				start_join(host_ip, port, join_pin)
				return
			saw_wrong_pin_host = true


func start_host(offline_only: bool = false) -> void:
	is_host = true
	my_id = 1
	host_pin = generate_pin()
	_load_save()
	if not offline_only:
		# WebSocket (TCP) transport bound to all interfaces so a partner
		# on the same LAN can join from a second computer. One instance
		# per computer; no second local instance is needed.
		var peer = WebSocketMultiplayerPeer.new()
		var err = peer.create_server(DEFAULT_PORT, HOST_BIND_ADDRESS)
		print("HOST create_server err=", err, " bind=", HOST_BIND_ADDRESS)
		if err == OK:
			multiplayer.multiplayer_peer = peer
			if not multiplayer.peer_connected.is_connected(_on_peer_connected):
				multiplayer.peer_connected.connect(_on_peer_connected)
				multiplayer.peer_disconnected.connect(_on_peer_disconnected)
			start_discovery_broadcast()
			var lan = host_lan_address()
			var where = ("LAN address %s port %d." % [lan, DEFAULT_PORT]) if lan != "" else ("Port %d. LAN address not found; check network connection." % DEFAULT_PORT)
			announce("Hosting on the local network. %s LAN PIN %s. Partner chooses Join Game and enters the PIN. Press T for status to hear the PIN again." % [where, spoken_pin(host_pin)], 0)
		else:
			announce("Could not open port %d. Playing offline." % DEFAULT_PORT, 0)
	_enter_game()


func _set_join_controls_enabled(enabled: bool) -> void:
	if join_button:
		join_button.disabled = not enabled
	if join_pin_button:
		join_pin_button.disabled = not enabled
	if pin_input:
		pin_input.editable = enabled
	if ip_input:
		ip_input.editable = enabled
	if port_input:
		port_input.editable = enabled
	# Cancel Join is never disabled: it is the way out in every state.


func _abort_join_peer() -> void:
	connecting = false
	searching = false
	join_time_left = 0.0
	if discovery_peer and not discovery_broadcasting:
		discovery_peer.close()
		discovery_peer = null
	if join_peer:
		join_peer.close()
		join_peer = null
	if multiplayer.multiplayer_peer and not is_host:
		multiplayer.multiplayer_peer = null
	_set_join_controls_enabled(true)


func cancel_join() -> void:
	_abort_join_peer()
	if join_status_label:
		join_status_label.text = "Enter the host LAN PIN, then choose Join with PIN. Cancel Join or Escape returns to the main menu."
	return_to_menu("Join cancelled.")


func start_pin_search(pin: String) -> void:
	is_host = false
	if pin.length() != 6 or not pin.is_valid_int():
		speak("Enter the 6-digit LAN PIN from the host. Cancel Join or Escape returns to the main menu.")
		audio.play("error")
		return
	_abort_join_peer()
	join_pin = pin
	saw_wrong_pin_host = false
	discovery_peer = PacketPeerUDP.new()
	var err = discovery_peer.bind(DISCOVERY_PORT)
	print("DISCOVERY bind err=", err, " port=", DISCOVERY_PORT)
	if err != OK:
		discovery_peer = null
		speak("Could not search the local network. Check firewall permission, or use Join by Address with the host LAN address, port, and PIN. Cancel Join or Escape returns to the main menu.")
		audio.play("error")
		return
	searching = true
	connecting = true
	join_time_left = JOIN_TIMEOUT_SECONDS
	hide_panels()
	join_panel.visible = true
	_set_join_controls_enabled(false)
	if join_status_label:
		join_status_label.text = "Searching the local network for the host. Choose Cancel Join or press Escape to cancel."
	if join_cancel_button:
		_focus_entry(join_panel, join_cancel_button, true)
	speak("Searching the local network for the host. Cancel Join or Escape cancels.")


func start_join(ip: String, port: int, pin: String = "") -> void:
	is_host = false
	join_pin = pin if pin != "" else join_pin
	if ip == "" or port <= 0 or port > 65535:
		speak("Enter a host address and a port from 1 to 65535. Cancel Join or Escape returns to the main menu.")
		audio.play("error")
		return
	_abort_join_peer()
	var peer = WebSocketMultiplayerPeer.new()
	var err = peer.create_client("ws://%s:%d" % [ip, port])
	print("CLIENT create_client err=", err, " status=", peer.get_connection_status())
	if err != OK:
		speak("Could not start connection to %s port %d. Cancel Join or Escape returns to the main menu." % [ip, port])
		audio.play("error")
		return
	join_peer = peer
	connecting = true
	join_time_left = JOIN_TIMEOUT_SECONDS
	multiplayer.multiplayer_peer = peer
	if not multiplayer.connected_to_server.is_connected(_on_connected):
		multiplayer.connected_to_server.connect(_on_connected)
		multiplayer.connection_failed.connect(_on_connection_failed)
		multiplayer.server_disconnected.connect(_on_server_disconnected)
	# Stay on the join screen while connecting, with Cancel Join focused,
	# so keyboard, mouse, and Escape all have a visible way out.
	hide_panels()
	join_panel.visible = true
	_set_join_controls_enabled(false)
	if join_status_label:
		join_status_label.text = "Connecting to %s port %d. Choose Cancel Join or press Escape to cancel." % [ip, port]
	if join_cancel_button:
		_focus_entry(join_panel, join_cancel_button, true)
	speak("Connecting to %s port %d. Cancel Join or Escape cancels." % [ip, port])


func _tick_join_timeout(dt: float) -> void:
	if not connecting:
		return
	join_time_left -= dt
	if join_time_left <= 0.0:
		var was_searching = searching
		var wrong_pin = saw_wrong_pin_host
		_abort_join_peer()
		audio.play("error")
		if was_searching and wrong_pin:
			return_to_menu("A LakeSong host was found, but the PIN did not match. Check the PIN on the host and try again.")
		elif was_searching:
			return_to_menu("No LakeSong host found on the local network. Check the host is running, both computers share the same network, and firewall permission allows LakeSong. Manual Join by Address remains available.")
		else:
			return_to_menu("Connection timed out. Check address, port, firewall permission, or VPN.")


func _on_connected() -> void:
	if not connecting and mp_test_mode != "client":
		return
	my_id = multiplayer.get_unique_id()
	# Host-side PIN validation: discovery matching alone is not auth.
	var pin = join_pin
	if pin == "":
		pin = OS.get_environment("LAKESONG_MP_PIN")
	speak("Connected. Checking PIN. Cancel Join or Escape cancels.")
	present_pin.rpc_id(1, pin)


@rpc("any_peer", "reliable")
func present_pin(pin: String) -> void:
	if not is_host:
		return
	var sender = multiplayer.get_remote_sender_id()
	print("HOST present_pin from=", sender, " ok=", validate_pin(pin))
	if validate_pin(pin):
		pending_auth.erase(sender)
		stop_discovery()
		announce("Partner connected.", 0)
		audio.play("success")
		auth_result.rpc_id(sender, true)
		broadcast_state()
	else:
		pending_auth.erase(sender)
		auth_result.rpc_id(sender, false)
		multiplayer.disconnect_peer(sender)


@rpc("authority", "reliable")
func auth_result(ok: bool) -> void:
	if ok:
		connecting = false
		join_time_left = 0.0
		_set_join_controls_enabled(true)
		_enter_game()
		request_state.rpc_id(1)
		announce("Connected to host.", 0)
		_mp_client_actions()
	else:
		_abort_join_peer()
		audio.play("error")
		return_to_menu("PIN did not match the host. Check the PIN and try again.")


func _mp_client_actions() -> void:
	if mp_test_mode == "client":
		await get_tree().create_timer(0.6).timeout
		send_chat("MPTEST hello from client")
		for it in interactables:
			if it["kind"] == "dry_grass":
				request_action("gather", {"id": it["id"]})
				break


func _on_connection_failed() -> void:
	if not connecting:
		return  # stale callback after a cancel; menu already restored
	_abort_join_peer()
	audio.play("error")
	return_to_menu("Connection failed. Check address, port, port forwarding, or VPN.")


func _on_server_disconnected() -> void:
	var was_connecting = connecting
	_abort_join_peer()
	partner_known = false
	partner_marker.visible = false
	if was_connecting:
		audio.play("error")
		return_to_menu("Connection failed. The host disconnected before joining finished.")
	else:
		return_to_menu("Disconnected from host.")


func _on_peer_connected(id: int) -> void:
	# Wait for PIN presentation; _tick_discovery enforces the deadline.
	pending_auth[id] = 5.0


func _on_peer_disconnected(id: int) -> void:
	pending_auth.erase(id)
	announce("Partner disconnected. The clearing continues.", 0)
	partner_known = false
	partner_marker.visible = false


func _enter_game() -> void:
	in_game = true
	hide_panels()
	_refresh_interactable_visuals()
	_refresh_placed_visuals()
	_build_campfire_visual()
	if is_host and has_saved_player_pos:
		player_pos = saved_player_pos
	else:
		player_pos = Vector3(-5.0, ground_top(-5.0, 4.0), 4.0)
	yaw = 0.6
	vel_y = 0.0
	_depenetrate()
	_sync_cooking_sound()
	announce("LakeSong. Clearing, camp nearby, lake to the southeast, forest to the west. Press %s for help. %s or Tab scans surroundings." % [_key_name(_bound_key("help")), _key_name(_bound_key("sonar"))], 0)


func save_game_only() -> void:
	if is_host:
		_save_game()
		speak("Game saved.")
	else:
		speak("Only the host can save the game.")


func exit_to_menu() -> void:
	audio.stop_boiling()
	if is_host:
		_save_game()
		speak("Game saved.")
	_abort_join_peer()
	stop_discovery()
	pending_auth.clear()
	multiplayer.multiplayer_peer = null
	partner_known = false
	partner_marker.visible = false
	show_menu()


func request_action(action: String, args: Dictionary = {}) -> void:
	if is_host:
		apply_action(action, args, my_id)
	else:
		action_rpc.rpc_id(1, action, args)


@rpc("any_peer", "reliable")
func action_rpc(action: String, args: Dictionary) -> void:
	if is_host:
		apply_action(action, args, multiplayer.get_remote_sender_id())


@rpc("any_peer", "reliable")
func request_state() -> void:
	if is_host:
		broadcast_state()


func _block_cell_occupied(key: String) -> String:
	# A placed block may not be created inside a rock, trunk, bush,
	# campfire, or steep terrain cell. Returns the occupier label.
	var parts = key.split(",")
	if parts.size() != 3:
		return "invalid space"
	var cell = Vector3(int(parts[0]), int(parts[1]), int(parts[2]))
	if not cell.is_finite() or absf(cell.x) > HALF or absf(cell.z) > HALF or cell.y < -2.0 or cell.y > 12.0:
		return "invalid space"
	for solid in _solids_near(cell):
		if str(solid["label"]) == "placed block":
			continue
		if cell.y + 0.5 <= float(solid["bottom"]) + 0.02 or cell.y - 0.5 >= float(solid["top"]) - 0.02:
			continue
		if _point_in_obb(Vector2(cell.x, cell.z), solid["center"], solid["half"], float(solid["rot"]), 0.25):
			return str(solid["label"])
	return ""


func apply_action(action: String, args: Dictionary, actor: int) -> void:
	_crash_log("action %s actor=%d" % [action, actor], action == "gather")
	var msg = ""
	var ok = true
	match action:
		"gather":
			msg = _do_gather(str(args.get("id", "")))
		"build_fire":
			msg = fire.build(inv)
		"light_fire":
			msg = fire.light(inv, str(args.get("method", "firestarter")))
		"place_pot":
			msg = fire.place_pot(inv)
		"add_puffball":
			msg = fire.add_puffball(inv)
		"add_water":
			msg = fire.add_water(inv)
		"remove_pot":
			msg = fire.remove_pot(inv)
		"empty_pot":
			msg = fire.empty_pot(inv)
		"start_cooking":
			msg = fire.start_cooking()
		"eat_soup":
			msg = fire.eat()
			if msg.begins_with("Ate"):
				if actor == my_id:
					hunger = minf(100.0, hunger + 45.0)
				else:
					hunger_rpc.rpc_id(actor, 45.0)
		"eat_berries":
			if inv.take("berries"):
				msg = "Ate berries."
				if actor == my_id:
					hunger = minf(100.0, hunger + 12.0)
				else:
					hunger_rpc.rpc_id(actor, 12.0)
			else:
				msg = "No berries in the shared inventory."
		"craft_firestarter":
			if inv.has("stone") and inv.has("dry_grass"):
				inv.take("stone")
				inv.take("dry_grass")
				inv.add("firestarter")
				msg = "Crafted one firestarter."
			else:
				msg = "Cannot craft firestarter. Missing: stone 1, have %d; dry grass 1, have %d." % [inv.count("stone"), inv.count("dry_grass")]
		"craft_torch":
			if inv.has("firewood") and inv.has("dry_grass"):
				inv.take("firewood")
				inv.take("dry_grass")
				inv.add("torch")
				msg = "Crafted one torch."
			else:
				msg = "Cannot craft torch. Missing: firewood 1, have %d; dry grass 1, have %d." % [inv.count("firewood"), inv.count("dry_grass")]
		"craft_jug":
			if inv.has("stone", 2):
				inv.take("stone", 2)
				inv.add("jug")
				msg = "Crafted one empty jug."
			else:
				msg = "Cannot craft jug. Missing: stone 2, have %d." % inv.count("stone")
		"craft_planks":
			if inv.take("firewood"):
				inv.add("plank_block", 2)
				msg = "Crafted two wooden blocks from firewood."
			else:
				msg = "Crafting wooden blocks needs firewood."
		"craft_stone_block":
			if inv.take("stone"):
				inv.add("stone_block")
				msg = "Crafted one stone block."
			else:
				msg = "Crafting a stone block needs stone."
		"place_block":
			var key = str(args.get("key", ""))
			var kind = str(args.get("kind", "plank_block"))
			if placed.has(key):
				msg = "That space already has a block."
			elif _block_cell_occupied(key) != "":
				msg = "That space is occupied by the %s." % _block_cell_occupied(key)
			elif inv.take(kind):
				placed[key] = kind
				msg = "Placed %s." % Core.ITEM_NAMES.get(kind, kind)
			else:
				msg = "No %s in the shared inventory." % Core.ITEM_NAMES.get(kind, kind)
		"remove_block":
			var key2 = str(args.get("key", ""))
			if placed.has(key2):
				inv.add(placed[key2])
				placed.erase(key2)
				msg = "Block removed and returned to shared inventory."
			else:
				msg = "No placed block there."
		_:
			msg = "Unknown action."
	ok = not (msg.begins_with("No ") or msg.begins_with("Cannot") or msg.contains("needs") or msg.contains("already") or msg.contains("only"))
	if actor == my_id:
		announce(msg, 0)
		audio.play("success" if ok else "error")
	else:
		feedback_rpc.rpc_id(actor, msg, ok)
		announce(msg, 2)
	_after_state_change()


@rpc("authority", "reliable")
func feedback_rpc(msg: String, ok: bool) -> void:
	announce(msg, 0)
	audio.play("success" if ok else "error")


@rpc("authority", "reliable")
func hunger_rpc(amount: float) -> void:
	hunger = minf(100.0, hunger + amount)


func _do_gather(id: String) -> String:
	if removed_ids.has(id):
		return "That has already been gathered."
	for it in interactables:
		if it["id"] != id:
			continue
		match it["kind"]:
			"tree":
				inv.add("firewood", 2)
				it["amount"] -= 1
				if it["amount"] <= 0:
					removed_ids[id] = true
					return "Gathered firewood. The tree is used up."
				return "Gathered two firewood from the tree."
			"stone":
				inv.add("stone")
				it["amount"] -= 1
				if it["amount"] <= 0:
					removed_ids[id] = true
				return "Gathered stone."
			"dry_grass":
				inv.add("dry_grass")
				removed_ids[id] = true
				return "Gathered dry grass."
			"puffball":
				inv.add("puffball")
				removed_ids[id] = true
				return "Gathered a puffball mushroom."
			"berries":
				inv.add("berries")
				it["amount"] -= 1
				if it["amount"] <= 0:
					removed_ids[id] = true
				return "Gathered berries. Berries can be eaten raw."
			"pot", "jug", "firestarter", "torch":
				inv.add(it["kind"])
				removed_ids[id] = true
				return "Picked up the %s." % it["label"]
			"lake":
				if inv.take("jug"):
					inv.add("jug_water")
					return "Filled the jug at the lake. The jug is full of water."
				if inv.take("pot"):
					inv.add("pot_water")
					return "Filled the cooking pot directly at the lake."
				if inv.has("jug_water") and inv.has("pot_water"):
					return "Jug and pot are already full of water."
				if inv.has("jug_water"):
					return "The jug is already full of water."
				if inv.has("pot_water"):
					return "The pot is already full of water."
				if inv.has("water"):
					return "Water already carried."
				inv.add("water")
				return "Filled up with lake water. A jug or pot can carry more."
	return "Nothing to gather there."


func state_dict() -> Dictionary:
	return {
		"inv": inv.to_dict(), "fire": fire.to_dict(),
		"removed": removed_ids.keys(), "placed": placed.duplicate(),
		"amounts": _amounts_dict(),
	}


func _amounts_dict() -> Dictionary:
	var d = {}
	for it in interactables:
		d[it["id"]] = it["amount"]
	return d


func apply_state(d: Dictionary) -> void:
	var prev_fire_state = fire.state
	inv.from_dict(d.get("inv", {}))
	fire.from_dict(d.get("fire", {}))
	if not is_host and prev_fire_state == "cooking" and fire.state == "done":
		announce("The puffball mushroom soup is ready. %d servings." % fire.servings, 0)
		audio.play("cook_done")
	if fire.state != "cooking":
		cook_half_announced = false
	removed_ids.clear()
	for id in d.get("removed", []):
		removed_ids[id] = true
	placed = d.get("placed", {}).duplicate()
	var amounts: Dictionary = d.get("amounts", {})
	for it in interactables:
		if amounts.has(it["id"]):
			it["amount"] = int(amounts[it["id"]])
	_refresh_interactable_visuals()
	_refresh_placed_visuals()
	_build_campfire_visual()
	if fire_panel.visible:
		_refresh_fire_panel()
	if inv_panel.visible:
		_refresh_inv_panel()
	_sync_cooking_sound()
	if in_game:
		_depenetrate()


func broadcast_state() -> void:
	if is_host and multiplayer.multiplayer_peer:
		state_rpc.rpc(state_dict())


@rpc("authority", "reliable")
func state_rpc(d: Dictionary) -> void:
	apply_state(d)
	if mp_test_mode == "client" and inv.count("dry_grass") > 0 and not mp_test_done:
		mp_test_done = true
		print("MPTEST CLIENT PASS inventory synced dry_grass=%d" % inv.count("dry_grass"))
		_quit_clean(0)


func _after_state_change() -> void:
	_refresh_interactable_visuals()
	_refresh_placed_visuals()
	_build_campfire_visual()
	if fire_panel.visible:
		_refresh_fire_panel()
	if inv_panel.visible:
		_refresh_inv_panel()
	_sync_cooking_sound()
	if in_game:
		_depenetrate()
	broadcast_state()
	if is_host:
		_save_game()


func cooking_progress() -> float:
	if fire.state != "cooking":
		return 0.0
	return clampf(1.0 - fire.cook_left / Core.COOK_SECONDS, 0.0, 1.0)


func _sync_cooking_sound() -> void:
	# Single idempotent gate for the boiling progress loop. Called on
	# every frame and every state refresh/sync; the audio layer only
	# starts/stops on a real transition, so refreshes and multiplayer
	# state broadcasts cannot stack duplicate loops. Speech Off and
	# Stop current speech (K) deliberately do not touch this: it is a
	# sound-volume effect, not narration.
	if audio == null:
		return
	audio.set_boiling(in_game and fire.state == "cooking", cooking_progress(), CAMP + Vector3(0.0, 0.7, 0.0))


func send_chat(text: String) -> void:
	if text.strip_edges() == "":
		return
	if multiplayer.multiplayer_peer:
		chat_rpc.rpc(text, my_id)
	else:
		chat_rpc(text, my_id)


@rpc("any_peer", "call_local", "reliable")
func chat_rpc(text: String, sender: int) -> void:
	print("CHAT rpc received sender=", sender, " text=", text)
	var who = "Host" if sender == 1 else "Partner"
	chat_lines.append("[b]%s:[/b] %s" % [who, text])
	while chat_lines.size() > 100:
		chat_lines.pop_front()
	chat_log.text = "\n".join(chat_lines) + "\n"
	announce("Chat from %s: %s" % [who, text], 0)
	audio.play("chat")
	if mp_test_mode == "host" and text.begins_with("MPTEST"):
		# Wait briefly for the gather request, then verify shared inventory.
		await get_tree().create_timer(1.5).timeout
		if inv.count("dry_grass") > 0:
			print("MPTEST HOST PASS chat and gather received dry_grass=%d" % inv.count("dry_grass"))
			_quit_clean(0)
		else:
			print("MPTEST HOST FAIL gather not received")
			_quit_clean(1)


func _on_chat_submitted(text: String) -> void:
	send_chat(text)
	chat_input.text = ""
	last_activation_msec = Time.get_ticks_msec()
	hide_panels()


func _save_game() -> void:
	var d = state_dict()
	d["player"] = [player_pos.x, player_pos.y, player_pos.z]
	d["hunger"] = hunger
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))
		f.flush()
	_crash_log("autosave")


func _load_save() -> void:
	inv = Core.Inventory.new()
	fire = Core.Campfire.new()
	removed_ids.clear()
	placed.clear()
	hunger = 100.0
	_build_world_data()
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		apply_state(parsed)
		hunger = float(parsed.get("hunger", 100.0))
		has_saved_player_pos = false
		var saved_pos = parsed.get("player", null)
		if saved_pos is Array and saved_pos.size() == 3:
			var candidate = Vector3(float(saved_pos[0]), float(saved_pos[1]), float(saved_pos[2]))
			if candidate.is_finite():
				candidate.x = clampf(candidate.x, -HALF + 1.0, HALF - 1.0)
				candidate.z = clampf(candidate.z, -HALF + 1.0, HALF - 1.0)
				candidate.y = clampf(candidate.y, -0.5, 8.0)
				saved_player_pos = candidate
				has_saved_player_pos = true
				_crash_log("save_loaded player_pos_restored=true")


func _mp_timeout(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
	if not mp_test_done:
		print("MPTEST %s FAIL timeout" % mp_test_mode.to_upper())
		_quit_clean(1)


