extends Node
## World system: terrain data, collision, rendering, and asset-node construction.
## Separate Godot node; host is the LakeSong coordinator (scripts/main.gd).
## State remains on the host and is forwarded through the proxies below,
## so behavior is identical to the pre-refactor monolith.

var host: Node

const TreeAssetScript := preload("res://scripts/world/assets/tree_asset.gd")
const RockAssetScript := preload("res://scripts/world/assets/rock_asset.gd")
const DryGrassAssetScript := preload("res://scripts/world/assets/dry_grass_asset.gd")
const PuffballAssetScript := preload("res://scripts/world/assets/puffball_asset.gd")
const BerryBushAssetScript := preload("res://scripts/world/assets/berry_bush_asset.gd")
const PotAssetScript := preload("res://scripts/world/assets/pot_asset.gd")
const JugAssetScript := preload("res://scripts/world/assets/jug_asset.gd")
const FirestarterAssetScript := preload("res://scripts/world/assets/firestarter_asset.gd")
const TorchAssetScript := preload("res://scripts/world/assets/torch_asset.gd")
const CampfireAssetScript := preload("res://scripts/world/assets/campfire_asset.gd")
const PartnerAssetScript := preload("res://scripts/world/assets/partner_asset.gd")
const LakeAssetScript := preload("res://scripts/world/assets/lake_asset.gd")
const TerrainAssetScript := preload("res://scripts/world/assets/terrain_asset.gd")
const PlacedBlockAssetScript := preload("res://scripts/world/assets/placed_block_asset.gd")
const PlayerCameraAssetScript := preload("res://scripts/world/assets/player_camera_asset.gd")
const SunAssetScript := preload("res://scripts/world/assets/sun_asset.gd")
const WorldEnvironmentAssetScript := preload("res://scripts/world/assets/world_environment_asset.gd")

func _asset_script_for_kind(kind: String) -> Script:
	match kind:
		"tree": return TreeAssetScript
		"stone": return RockAssetScript
		"dry_grass": return DryGrassAssetScript
		"puffball": return PuffballAssetScript
		"berries": return BerryBushAssetScript
		"pot": return PotAssetScript
		"jug": return JugAssetScript
		"firestarter": return FirestarterAssetScript
		"torch": return TorchAssetScript
	return TreeAssetScript


const SIZE := 36
const HALF := SIZE / 2
const CAMP := Vector3(-5.0, 0.0, 1.0)
const LAKE_CENTER := Vector2(10.0, 10.0)
const PLAYER_RADIUS := 0.35
const PLAYER_HEIGHT := 1.7
const STEP_UP := 1.15

var fov:
	get: return host.fov
	set(value): host.fov = value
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
var placed_nodes:
	get: return host.placed_nodes
	set(value): host.placed_nodes = value
var depenetration_count:
	get: return host.depenetration_count
	set(value): host.depenetration_count = value
var last_depenetrate_announce_msec:
	get: return host.last_depenetrate_announce_msec
	set(value): host.last_depenetrate_announce_msec = value
var player_pos:
	get: return host.player_pos
	set(value): host.player_pos = value
var vel_y:
	get: return host.vel_y
	set(value): host.vel_y = value
var camera:
	get: return host.camera
	set(value): host.camera = value
var env:
	get: return host.env
	set(value): host.env = value
var sun:
	get: return host.sun
	set(value): host.sun = value
var fire_light:
	get: return host.fire_light
	set(value): host.fire_light = value
var fire_visual:
	get: return host.fire_visual
	set(value): host.fire_visual = value
var partner_marker:
	get: return host.partner_marker
	set(value): host.partner_marker = value
var _mat_cache:
	get: return host._mat_cache
	set(value): host._mat_cache = value
var _mesh_cache:
	get: return host._mesh_cache
	set(value): host._mesh_cache = value
var _fire_visual_state:
	get: return host._fire_visual_state
	set(value): host._fire_visual_state = value

func _crash_log(...args: Array):
	return host.callv("_crash_log", args)
func announce(...args: Array):
	return host.speech_system.callv("announce", args)

func height_at(x: int, z: int) -> int:
	var d_lake = Vector2(x, z).distance_to(LAKE_CENTER)
	if d_lake < 5.5:
		return -1
	if Vector2(x, z).distance_to(Vector2(11, -11)) < 4.0:
		return 1 if (x + z) % 3 != 0 else 2
	if absi(x) >= HALF - 2 or absi(z) >= HALF - 2:
		return 1
	return 0


func surface_at(x: int, z: int) -> String:
	var d_lake = Vector2(x, z).distance_to(LAKE_CENTER)
	if d_lake < 5.5:
		return "water"
	if d_lake < 7.0:
		return "sand"
	if Vector2(x, z).distance_to(Vector2(11, -11)) < 4.5:
		return "stone"
	if Vector2(x, z).distance_to(Vector2(CAMP.x, CAMP.z)) < 2.5:
		return "dirt"
	return "grass"


func _cell_coord(v: float) -> int:
	# Voxel cubes are centred on integer coordinates, so the cell that
	# visually contains v is round(v), not floor(v). Using floor put
	# collision half a block away from the rendered rock/terrain.
	return floori(v + 0.5)


func ground_top(x: float, z: float) -> float:
	# Support height under the player centre: terrain voxel, placed
	# blocks, and low steppable rocks the centre is over.
	var top = float(height_at(_cell_coord(x), _cell_coord(z))) + 0.5
	for key in placed:
		var p = _key_to_vec(key)
		if absf(x - p.x) <= 0.6 and absf(z - p.z) <= 0.6:
			top = maxf(top, p.y + 0.5)
	for it in interactables:
		if it["kind"] == "stone" and not removed_ids.has(it["id"]):
			var pos: Vector3 = it["pos"]
			if _point_in_obb(Vector2(x, z), Vector2(pos.x, pos.z), Vector2(0.45, 0.45), 0.4, 0.1):
				top = maxf(top, pos.y + 0.4)
	return top


# ---------------------------------------------------------------- collision
# Solids are oriented boxes (footprint + bottom/top). Steppable solids
# (low rocks, placed blocks) let the player step/jump on top instead
# of clipping in; non-steppable solids (trunks, bushes, campfire,
# steep terrain) block and slide. Depenetration guarantees recovery
# if a save load, placed block, or sync ever overlaps the player.


func _point_in_obb(p: Vector2, center: Vector2, half: Vector2, rot: float, grow: float = 0.0) -> bool:
	var local = (p - center).rotated(-rot)
	return absf(local.x) <= half.x + grow and absf(local.y) <= half.y + grow


func _circle_hits_obb(p: Vector2, radius: float, center: Vector2, half: Vector2, rot: float) -> bool:
	var local = (p - center).rotated(-rot)
	var closest = Vector2(clampf(local.x, -half.x, half.x), clampf(local.y, -half.y, half.y))
	return local.distance_to(closest) < radius - 0.002


func _solids_near(pos: Vector3) -> Array:
	var solids: Array = []
	for it in interactables:
		if removed_ids.has(it["id"]):
			continue
		var ip: Vector3 = it["pos"]
		if Vector2(ip.x - pos.x, ip.z - pos.z).length() > 4.0:
			continue
		match it["kind"]:
			"stone":
				solids.append({"label": "stone outcrop", "center": Vector2(ip.x, ip.z), "half": Vector2(0.45, 0.45), "rot": 0.4, "bottom": ip.y - 0.4, "top": ip.y + 0.4, "steppable": true})
			"tree":
				solids.append({"label": "tree", "center": Vector2(ip.x, ip.z), "half": Vector2(0.275, 0.275), "rot": 0.0, "bottom": ip.y - 1.5, "top": ip.y + 1.1, "steppable": false})
			"berries":
				solids.append({"label": "berry bush", "center": Vector2(ip.x, ip.z), "half": Vector2(0.45, 0.45), "rot": 0.0, "bottom": ip.y - 0.4, "top": ip.y + 0.4, "steppable": false})
			"campfire":
				var fire_top = 1.3 if fire.state in ["pot", "cooking", "done"] else 0.85
				solids.append({"label": "campfire", "center": Vector2(CAMP.x, CAMP.z), "half": Vector2(0.85, 0.85), "rot": 0.0, "bottom": 0.5, "top": fire_top, "steppable": false})
	for key in placed:
		var bp = _key_to_vec(key)
		if Vector2(bp.x - pos.x, bp.z - pos.z).length() > 4.0:
			continue
		solids.append({"label": "placed block", "center": Vector2(bp.x, bp.z), "half": Vector2(0.5, 0.5), "rot": 0.0, "bottom": bp.y - 0.5, "top": bp.y + 0.5, "steppable": true})
	# Steep terrain cells around the query point (outcrop steps, lake
	# bank, border ring): cells too high to step onto are solid walls.
	var cx = _cell_coord(pos.x)
	var cz = _cell_coord(pos.z)
	for dx in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			var h = height_at(cx + dx, cz + dz)
			var cell_top = float(h) + 0.5
			if cell_top - pos.y > STEP_UP:
				solids.append({"label": "rocky ground", "center": Vector2(cx + dx, cz + dz), "half": Vector2(0.5, 0.5), "rot": 0.0, "bottom": cell_top - 1.0, "top": cell_top, "steppable": false})
	return solids


func _solid_blocks(solid: Dictionary, p: Vector2, feet: float) -> bool:
	# True when the player cylinder at p/feet intersects this solid in
	# a way movement must refuse. Steppable solids within step height
	# are entered by stepping up (ground_top), never by clipping in.
	if feet >= float(solid["top"]) - 0.02:
		return false  # standing on or above it
	if feet + PLAYER_HEIGHT <= float(solid["bottom"]) + 0.02:
		return false  # entirely below it (head clearance is fine)
	if bool(solid["steppable"]) and float(solid["top"]) - feet <= STEP_UP:
		return false
	return _circle_hits_obb(p, PLAYER_RADIUS, solid["center"], solid["half"], float(solid["rot"]))


func _solid_penetration(solid: Dictionary, p: Vector2, feet: float) -> float:
	if feet >= float(solid["top"]) - 0.02:
		return 0.0
	if feet + PLAYER_HEIGHT <= float(solid["bottom"]) + 0.02:
		return 0.0
	if bool(solid["steppable"]) and float(solid["top"]) - feet <= STEP_UP and not _point_in_obb(p, solid["center"], solid["half"], float(solid["rot"])):
		return 0.0
	var local = (p - Vector2(solid["center"])).rotated(-float(solid["rot"]))
	var half: Vector2 = solid["half"]
	if absf(local.x) <= half.x and absf(local.y) <= half.y:
		return PLAYER_RADIUS + minf(half.x - absf(local.x), half.y - absf(local.y))
	var closest = Vector2(clampf(local.x, -half.x, half.x), clampf(local.y, -half.y, half.y))
	return maxf(0.0, PLAYER_RADIUS - local.distance_to(closest))


func _penetration_depth(pos: Vector3) -> float:
	var depth = 0.0
	for solid in _solids_near(pos):
		depth = maxf(depth, _solid_penetration(solid, Vector2(pos.x, pos.z), pos.y))
	return depth


func _overlapping_solid(pos: Vector3) -> Dictionary:
	# Deep overlap needing recovery: centre inside a solid footprint
	# below its top, or cylinder penetrating deeply. Merely touching
	# a wall or brushing a low rock edge is contact, not overlap, and
	# must never trigger a teleport-clear.
	var p = Vector2(pos.x, pos.z)
	for solid in _solids_near(pos):
		if pos.y >= float(solid["top"]) - 0.02:
			continue
		if pos.y + PLAYER_HEIGHT <= float(solid["bottom"]) + 0.02:
			continue
		if _point_in_obb(p, solid["center"], solid["half"], float(solid["rot"])):
			return solid
		if _solid_penetration(solid, p, pos.y) > 0.18:
			return solid
	return {}


func _position_free(pos: Vector3) -> bool:
	if absf(pos.x) > HALF - 1.0 or absf(pos.z) > HALF - 1.0:
		return false
	return _overlapping_solid(pos).is_empty() and _penetration_depth(pos) <= 0.05


func _depenetrate() -> bool:
	# Automatic recovery from any overlap (save load inside a rock,
	# block placed onto the player, partner sync): nearest free
	# space, spoken once, never a teleport across the map.
	var solid = _overlapping_solid(player_pos)
	if solid.is_empty():
		return false
	var label = str(solid["label"])
	# Standing on top of the same solid is the nearest free space.
	var on_top = Vector3(player_pos.x, float(solid["top"]), player_pos.z)
	if _position_free(on_top):
		player_pos = on_top
		vel_y = 0.0
		depenetration_count += 1
		_crash_log("depenetrate onto %s" % label, true)
		if Time.get_ticks_msec() - last_depenetrate_announce_msec > 4000:
			last_depenetrate_announce_msec = Time.get_ticks_msec()
			announce("Moved clear of the %s." % label, 0)
		return true
	for ring in range(1, 41):
		var r = ring * 0.1
		for i in 16:
			var a = TAU * i / 16.0
			var cand = Vector3(player_pos.x + cos(a) * r, player_pos.y, player_pos.z + sin(a) * r)
			var support = ground_top(cand.x, cand.z)
			if support - player_pos.y > STEP_UP or player_pos.y - support > 2.0:
				continue
			cand.y = support
			if _position_free(cand):
				player_pos = cand
				vel_y = 0.0
				depenetration_count += 1
				_crash_log("depenetrate from %s r=%.1f" % [label, r], true)
				if Time.get_ticks_msec() - last_depenetrate_announce_msec > 4000:
					last_depenetrate_announce_msec = Time.get_ticks_msec()
					announce("Moved clear of the %s." % label, 0)
				return true
	return false


func _key_to_vec(key: String) -> Vector3:
	var parts = key.split(",")
	return Vector3(int(parts[0]), int(parts[1]), int(parts[2]))


func _add_interactable(id: String, kind: String, pos: Vector3, label: String, amount: int = 1) -> void:
	interactables.append({"id": id, "kind": kind, "pos": pos, "label": label,
		"amount": amount, "node": null})


func _build_world_data() -> void:
	# Free existing visual holders first: resetting the data without
	# freeing nodes leaked a full set of holders on every save load /
	# new game cycle (found by gather/movement soak leak sampling).
	for it in interactables:
		if it["node"] != null and is_instance_valid(it["node"]):
			it["node"].queue_free()
	interactables.clear()
	var rng = RandomNumberGenerator.new()
	rng.seed = 20261214
	# Forest edge: west and north tree lines.
	var tree_spots: Array[Vector2] = []
	for i in 14:
		tree_spots.append(Vector2(-9 - rng.randi_range(0, 7), -14 + i * 2 + rng.randi_range(0, 1)))
	for i in 10:
		tree_spots.append(Vector2(-14 + i * 3, -13 - rng.randi_range(0, 3)))
	for i in tree_spots.size():
		var t = tree_spots[i]
		var h = height_at(int(t.x), int(t.y))
		_add_interactable("tree%d" % i, "tree", Vector3(t.x, h + 1.5, t.y), "tree", 3)
	# Stone outcrop nodes.
	for i in 8:
		var x = 9 + rng.randi_range(0, 4)
		var z = -13 + rng.randi_range(0, 4)
		_add_interactable("stone%d" % i, "stone", Vector3(x, height_at(x, z) + 1.0, z), "stone outcrop", 2)
	# Dry grass tufts in the clearing.
	for i in 16:
		var x = rng.randi_range(-8, 6)
		var z = rng.randi_range(-8, 7)
		if surface_at(x, z) != "grass":
			continue
		_add_interactable("grass%d" % i, "dry_grass", Vector3(x, 0.8, z), "dry grass tuft")
	# Puffball mushrooms near the forest edge.
	for i in 10:
		var x = rng.randi_range(-10, -3)
		var z = rng.randi_range(-10, 8)
		if surface_at(x, z) == "water":
			continue
		_add_interactable("puff%d" % i, "puffball", Vector3(x, 0.7, z), "puffball mushroom")
	# Berry bushes.
	for i in 6:
		var x = rng.randi_range(-7, 5)
		var z = rng.randi_range(-9, 6)
		if surface_at(x, z) != "grass":
			continue
		_add_interactable("berry%d" % i, "berries", Vector3(x, 0.9, z), "berry bush", 2)
	# Camp items: pot, jug, firestarter, torch.
	_add_interactable("camp_pot", "pot", CAMP + Vector3(1.5, 0.7, 1.0), "cooking pot")
	_add_interactable("camp_jug", "jug", CAMP + Vector3(2.2, 0.7, 1.0), "empty jug")
	_add_interactable("camp_firestarter", "firestarter", CAMP + Vector3(1.5, 0.7, -1.0), "firestarter")
	_add_interactable("camp_torch", "torch", CAMP + Vector3(2.2, 0.7, 0.0), "torch")
	_add_interactable("campfire", "campfire", CAMP + Vector3(0, 0.6, 0), "campfire site", 999)
	_add_interactable("lake", "lake", Vector3(6.5, 0.4, 7.5), "lake shore", 999)


func _mat(color: Color, rough: float = 0.95) -> StandardMaterial3D:
	# Cached: visual rebuilds must not allocate a new material per node
	# per state change (allocator/RAM growth over a session).
	var key = "%s|%f" % [color, rough]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	_mat_cache[key] = m
	return m


func _multimesh(transforms: Array, mesh: Mesh, mat: Material) -> MultiMeshInstance3D:
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i, transforms[i])
	var inst = MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.material_override = mat
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	inst.set_script(TerrainAssetScript)
	inst.name = "Terrain"
	inst.setup_asset("terrain")
	add_child(inst)
	return inst


func _box(size: Vector3) -> BoxMesh:
	var key = "box|%s" % size
	if _mesh_cache.has(key):
		return _mesh_cache[key]
	var b = BoxMesh.new()
	b.size = size
	_mesh_cache[key] = b
	return b


func _sphere(radius: float, height: float) -> SphereMesh:
	var key = "sphere|%f|%f" % [radius, height]
	if _mesh_cache.has(key):
		return _mesh_cache[key]
	var s = SphereMesh.new()
	s.radius = radius
	s.height = height
	_mesh_cache[key] = s
	return s


func _cylinder(top_radius: float, bottom_radius: float, height: float) -> CylinderMesh:
	var key = "cyl|%f|%f|%f" % [top_radius, bottom_radius, height]
	if _mesh_cache.has(key):
		return _mesh_cache[key]
	var c = CylinderMesh.new()
	c.top_radius = top_radius
	c.bottom_radius = bottom_radius
	c.height = height
	_mesh_cache[key] = c
	return c


func _build_rendering() -> void:
	# Soft daylight, gentle haze, muted palette: visual comfort requirements.
	env = WorldEnvironment.new()
	env.set_script(WorldEnvironmentAssetScript)
	env.name = "WorldEnvironment"
	env.setup_asset("world_environment")
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.25, 0.45, 0.68)
	sky_mat.sky_horizon_color = Color(0.62, 0.72, 0.78)
	sky_mat.ground_bottom_color = Color(0.42, 0.46, 0.38)
	sky_mat.ground_horizon_color = Color(0.72, 0.78, 0.74)
	sky.sky_material = sky_mat
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.5
	e.fog_enabled = true
	e.fog_light_color = Color(0.76, 0.83, 0.86)
	e.fog_density = 0.008
	e.adjustment_enabled = true
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)

	sun = DirectionalLight3D.new()
	sun.set_script(SunAssetScript)
	sun.name = "Sun"
	sun.setup_asset("sun")
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_color = Color(1.0, 0.94, 0.84)
	sun.light_energy = 1.05
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(sun)

	camera = Camera3D.new()
	camera.set_script(PlayerCameraAssetScript)
	camera.name = "PlayerCamera"
	camera.setup_asset("player_camera")
	camera.fov = fov
	camera.far = 120.0
	add_child(camera)

	# Ground voxels grouped by surface, subtle per-instance tint variation.
	var rng = RandomNumberGenerator.new()
	rng.seed = 42
	var by_surface: Dictionary = {"grass": [], "dirt": [], "sand": [], "stone": [], "lakebed": []}
	for x in range(-HALF, HALF):
		for z in range(-HALF, HALF):
			var h = height_at(x, z)
			var s = surface_at(x, z)
			var key = "lakebed" if s == "water" else s
			var t = Transform3D(Basis.IDENTITY, Vector3(x, h, z))
			by_surface[key].append(t)
			if h > 0:
				by_surface["dirt"].append(Transform3D(Basis.IDENTITY, Vector3(x, h - 1, z)))
	var palette = {
		"grass": Color(0.13, 0.3, 0.11), "dirt": Color(0.32, 0.23, 0.15),
		"sand": Color(0.5, 0.42, 0.28), "stone": Color(0.34, 0.35, 0.37),
		"lakebed": Color(0.25, 0.32, 0.24),
	}
	for key in by_surface:
		if by_surface[key].size() > 0:
			_multimesh(by_surface[key], _box(Vector3.ONE), _mat(palette[key]))

	# Water surface: calm, translucent, no flashing.
	var water = MeshInstance3D.new()
	water.set_script(LakeAssetScript)
	water.name = "Lake"
	water.setup_asset("lake")
	var wm = _box(Vector3(10.6, 0.18, 10.6))
	water.mesh = wm
	var wmat = _mat(Color(0.12, 0.36, 0.48, 0.82), 0.25)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.material_override = wmat
	water.position = Vector3(LAKE_CENTER.x, 0.12, LAKE_CENTER.y)
	add_child(water)

	_refresh_interactable_visuals()
	_build_campfire_visual()
	_build_partner_marker()


func _marker(pos: Vector3, size: Vector3, color: Color, shape: String = "box") -> MeshInstance3D:
	var mi = MeshInstance3D.new()
	if shape == "sphere":
		mi.mesh = _sphere(size.x * 0.5, size.y)
	elif shape == "cone":
		mi.mesh = _cylinder(0.02, size.x * 0.5, size.y)
	else:
		mi.mesh = _box(size)
	mi.material_override = _mat(color)
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)
	return mi


func _refresh_interactable_visuals() -> void:
	# Diff-based: keep unchanged nodes. Recreating every node, mesh, and
	# material on each state change churned the allocator and grew RAM.
	for it in interactables:
		if removed_ids.has(it["id"]):
			if it["node"] != null and is_instance_valid(it["node"]):
				it["node"].queue_free()
			it["node"] = null
			continue
		if it["node"] != null and is_instance_valid(it["node"]):
			continue
		var pos: Vector3 = it["pos"]
		var holder = Node3D.new()
		holder.set_script(_asset_script_for_kind(it["kind"]))
		holder.name = str(it["kind"]).capitalize().replace("_", "") + "Asset_" + str(it["id"]).replace(":", "_").replace("-", "_")
		holder.setup_asset(str(it["id"]))
		add_child(holder)
		it["node"] = holder
		match it["kind"]:
			"tree":
				var trunk = MeshInstance3D.new()
				trunk.mesh = _box(Vector3(0.55, 2.6, 0.55))
				trunk.material_override = _mat(Color(0.26, 0.18, 0.12))
				trunk.position = Vector3(pos.x, pos.y - 0.2, pos.z)
				trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				holder.add_child(trunk)
				for off in [Vector3(0, 2.2, 0), Vector3(0.7, 1.7, 0.2), Vector3(-0.7, 1.8, -0.2), Vector3(0.1, 1.6, 0.7)]:
					var leaf = MeshInstance3D.new()
					leaf.mesh = _box(Vector3(1.5, 1.1, 1.5))
					leaf.material_override = _mat(Color(0.1, 0.27, 0.1))
					leaf.position = Vector3(pos.x, pos.y, pos.z) + off
					leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
					holder.add_child(leaf)
			"stone":
				var rock = MeshInstance3D.new()
				rock.mesh = _box(Vector3(0.9, 0.8, 0.9))
				rock.material_override = _mat(Color(0.36, 0.37, 0.39))
				rock.position = pos
				rock.rotation.y = 0.4
				holder.add_child(rock)
			"dry_grass":
				var tuft = MeshInstance3D.new()
				tuft.mesh = _cylinder(0.03, 0.28, 0.55)
				tuft.material_override = _mat(Color(0.55, 0.46, 0.22))
				tuft.position = pos
				holder.add_child(tuft)
			"puffball":
				var puff = MeshInstance3D.new()
				puff.mesh = _sphere(0.24, 0.44)
				puff.material_override = _mat(Color(0.78, 0.74, 0.65))
				puff.position = pos
				holder.add_child(puff)
			"berries":
				var bush = MeshInstance3D.new()
				bush.mesh = _box(Vector3(0.9, 0.8, 0.9))
				bush.material_override = _mat(Color(0.17, 0.36, 0.16))
				bush.position = pos
				holder.add_child(bush)
				for off in [Vector3(0.4, 0.2, 0.3), Vector3(-0.35, 0.35, -0.2), Vector3(0.1, 0.45, 0.42)]:
					var berry = MeshInstance3D.new()
					berry.mesh = _sphere(0.09, 0.18)
					berry.material_override = _mat(Color(0.55, 0.3, 0.45))
					berry.position = pos + off
					holder.add_child(berry)
			"pot":
				var pot = MeshInstance3D.new()
				pot.mesh = _cylinder(0.34, 0.28, 0.45)
				pot.material_override = _mat(Color(0.4, 0.36, 0.34), 0.6)
				pot.position = pos
				holder.add_child(pot)
			"jug":
				var jug = MeshInstance3D.new()
				jug.mesh = _cylinder(0.16, 0.22, 0.42)
				jug.material_override = _mat(Color(0.55, 0.42, 0.34), 0.6)
				jug.position = pos
				holder.add_child(jug)
			"firestarter", "torch":
				var stick = MeshInstance3D.new()
				stick.mesh = _box(Vector3(0.12, 0.7, 0.12))
				stick.material_override = _mat(Color(0.55, 0.42, 0.28) if it["kind"] == "firestarter" else Color(0.62, 0.45, 0.26))
				stick.position = pos
				stick.rotation.z = 0.35
				holder.add_child(stick)


func _build_campfire_visual() -> void:
	if fire_visual and is_instance_valid(fire_visual) and _fire_visual_state == fire.state:
		return
	_fire_visual_state = fire.state
	if fire_visual and is_instance_valid(fire_visual):
		fire_visual.queue_free()
	fire_visual = Node3D.new()
	fire_visual.set_script(CampfireAssetScript)
	fire_visual.name = "Campfire"
	fire_visual.setup_asset("campfire")
	add_child(fire_visual)
	# Stone ring always marks the campfire site.
	for i in 8:
		var a = TAU * i / 8.0
		var stone = MeshInstance3D.new()
		stone.mesh = _box(Vector3(0.32, 0.24, 0.32))
		stone.material_override = _mat(Color(0.35, 0.36, 0.38))
		stone.position = CAMP + Vector3(cos(a) * 0.75, 0.62, sin(a) * 0.75)
		fire_visual.add_child(stone)
	if fire.state != "none":
		for i in 4:
			var log = MeshInstance3D.new()
			log.mesh = _box(Vector3(0.9, 0.18, 0.18))
			log.material_override = _mat(Color(0.25, 0.17, 0.11))
			log.position = CAMP + Vector3(0, 0.62, 0)
			log.rotation.y = i * PI / 4.0
			fire_visual.add_child(log)
	if fire.state in ["lit", "pot", "cooking", "done"]:
		var flame = MeshInstance3D.new()
		flame.mesh = _cylinder(0.05, 0.34, 0.75)
		var fm = _mat(Color(0.92, 0.55, 0.25, 0.85))
		fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		fm.emission_enabled = true
		fm.emission = Color(0.9, 0.45, 0.15)
		fm.emission_energy_multiplier = 1.2
		flame.material_override = fm
		flame.position = CAMP + Vector3(0, 0.95, 0)
		fire_visual.add_child(flame)
		fire_light = OmniLight3D.new()
		fire_light.light_color = Color(1.0, 0.72, 0.45)
		fire_light.light_energy = 1.1
		fire_light.omni_range = 7.0
		fire_light.position = CAMP + Vector3(0, 1.4, 0)
		fire_visual.add_child(fire_light)
	if fire.state in ["pot", "cooking", "done"]:
		var pot = MeshInstance3D.new()
		pot.mesh = _cylinder(0.38, 0.32, 0.5)
		pot.material_override = _mat(Color(0.38, 0.34, 0.32), 0.55)
		pot.position = CAMP + Vector3(0, 1.05, 0)
		fire_visual.add_child(pot)
		if fire.state == "done":
			var soup = MeshInstance3D.new()
			soup.mesh = _cylinder(0.33, 0.33, 0.06)
			soup.material_override = _mat(Color(0.72, 0.6, 0.42), 0.4)
			soup.position = CAMP + Vector3(0, 1.3, 0)
			fire_visual.add_child(soup)


func _build_partner_marker() -> void:
	partner_marker = Node3D.new()
	partner_marker.set_script(PartnerAssetScript)
	partner_marker.name = "Partner"
	partner_marker.setup_asset("partner")
	var body = MeshInstance3D.new()
	body.mesh = _box(Vector3(0.55, 1.1, 0.35))
	body.material_override = _mat(Color(0.35, 0.48, 0.62))
	body.position.y = 0.95
	partner_marker.add_child(body)
	var head = MeshInstance3D.new()
	head.mesh = _box(Vector3(0.42, 0.42, 0.42))
	head.material_override = _mat(Color(0.82, 0.68, 0.55))
	head.position.y = 1.75
	partner_marker.add_child(head)
	var label = Label3D.new()
	label.text = "Partner"
	label.position.y = 2.25
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 64
	label.modulate = Color(0.95, 0.95, 0.9)
	label.outline_size = 8
	partner_marker.add_child(label)
	partner_marker.visible = false
	add_child(partner_marker)


func _refresh_placed_visuals() -> void:
	# Diff-based: only free removed/changed blocks, only create new ones.
	for key in placed_nodes.keys():
		if not placed.has(key) or placed_nodes[key].get_meta("kind", "") != placed[key]:
			if is_instance_valid(placed_nodes[key]):
				placed_nodes[key].queue_free()
			placed_nodes.erase(key)
	for key in placed:
		if placed_nodes.has(key) and is_instance_valid(placed_nodes[key]):
			continue
		var p = _key_to_vec(key)
		var color = Color(0.62, 0.5, 0.36) if placed[key] == "plank_block" else Color(0.57, 0.58, 0.6)
		placed_nodes[key] = _marker(p, Vector3.ONE, color)
		placed_nodes[key].set_script(PlacedBlockAssetScript)
		placed_nodes[key].name = "PlacedBlock_" + key.replace(",", "_").replace("-", "m")
		placed_nodes[key].setup_asset(key)
		placed_nodes[key].set_meta("kind", placed[key])


