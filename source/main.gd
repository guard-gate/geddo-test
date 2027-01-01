extends Node3D

# بيت جدو (Grandpa's House) - light horror house for mobile web (Godot 4, Compatibility renderer).
# Everything is built in code from primitives so the download stays tiny.

const WALL_H := 3.5
const KEY_Y := 1.38
const WALL_T := 0.22
const HX := 18.0         # house half width  (x: -13..13)
const HZ := 14.0         # house half depth  (z: -10..10)
const WALK := 2.35
const RUN := 4.5

var player: CharacterBody3D
var cam: Camera3D
var woman: OldWoman
var keys: Array = []
var keys_taken := 0
const KEYS_NEEDED := 5
const MAX_DAYS := 5
var day := 1
var doors: Array = []
var props: Array = []
var hide_spots: Array = []
var traps: Array = []
var cells: Array = []
var hidden := false
var hide_spot := -1
var hide_from := Vector3.ZERO
var player_layers: Array = []
var trapped := 0.0
var battery := 100.0
var torch_on := true
var torch_f := 1.0
var eye_off := 0.0
var torch_lens_mat: StandardMaterial3D = null
var torch_spill: OmniLight3D = null
var noise_t := 0.0
var hud2: Label
const UP_KEY_Y := 4.70
var door_pivot: Node3D
var flash: SpotLight3D

var pad := Vector2.ZERO
var running := false
var joy_id := -1
var joy_center := Vector2.ZERO
var joy_radius := 62.0
var joy_base: Control
var knob: Control

var has_key := false  # true once all keys are collected
var state := "play"
var cam_yaw := 0.0
var cam_pitch := -4.0
var look_id := -1
var look_last := Vector2.ZERO
var message := ""
var message_t := 0.0

var hud: Label
var msg_label: Label
var overlay: Control
var dim_rect: ColorRect
var overlay_title: Label
var overlay_sub: Label
var restart_btn: Button
var ui_root: Control

var snd_amb: AudioStreamPlayer
var snd_step: AudioStreamPlayer
var snd_pick: AudioStreamPlayer
var snd_door: AudioStreamPlayer
var snd_caught: AudioStreamPlayer
var snd_sting: AudioStreamPlayer
var snd_wstep: AudioStreamPlayer3D
var snd_cane: AudioStreamPlayer3D
var cane_t := 0.0
var prev_chase := false
var wstep_t := 0.0
var step_t := 0.0
var dbg_t := 0.0
var hand: Node3D
var bob_t := 0.0
var moving_now := false
var hand_busy := false
const SHOWCASE := false

var font: Font
var mat_wall: StandardMaterial3D
var mat_floor: StandardMaterial3D
var mat_wood: StandardMaterial3D
var mat_dark: StandardMaterial3D
var mat_trim: StandardMaterial3D
var mat_dado: StandardMaterial3D
var mat_gold: StandardMaterial3D
var mat_ceil: StandardMaterial3D
var mat_ground: StandardMaterial3D

var walls_body: StaticBody3D

func _ready() -> void:
	font = load("res://fonts/GeddoArabic.ttf")
	_make_materials()
	_build_house()
	_build_player()
	_build_woman()
	_build_key()
	_build_door()
	_build_doors()
	_build_props()
	_build_furniture()
	_build_hide_spots()
	_build_traps()
	_build_cells()
	_build_ui()
	_build_audio()
	if SHOWCASE:
		woman.position = Vector3(-1.5, 0.0, 0.75)
		woman.rotation.y = PI
		woman.active = false
		player.position = _hp(Vector3(7.5, 0.0, 6.0))
		var key_light := OmniLight3D.new()
		key_light.position = Vector3(-0.9, 2.1, 2.6)
		key_light.light_color = Color(1.0, 0.92, 0.8)
		key_light.light_energy = 1.1
		key_light.omni_range = 7.0
		add_child(key_light)
		var rim := OmniLight3D.new()
		rim.position = Vector3(-2.3, 1.6, -0.6)
		rim.light_color = Color(0.6, 0.7, 1.0)
		rim.light_energy = 0.9
		rim.omni_range = 5.0
		add_child(rim)
	set_message("ابحث عن المفاتيح في بيت جدو", 3.0)
	if not OS.has_feature("web"):
		_count_launch()
	else:
		_install_test_hooks()

var _cb_go: JavaScriptObject = null
var _cb_act: JavaScriptObject = null
var _cb_restart: JavaScriptObject = null
var _cb_look: JavaScriptObject = null
var _cb_freeze: JavaScriptObject = null
var _cb_arm: JavaScriptObject = null
var _cb_bone: JavaScriptObject = null
var _cb_caught: JavaScriptObject = null
var _cb_place: JavaScriptObject = null
var _cb_hide: JavaScriptObject = null
var _cb_noise: JavaScriptObject = null
var _cb_battery: JavaScriptObject = null
var _cb_status: JavaScriptObject = null
var _cb_probe: JavaScriptObject = null
var arm_skel: Skeleton3D = null
var arm_model: Node3D = null
var arm_mat: ShaderMaterial = null
var gp_root: Node3D = null
var gp_body: Node3D = null
var gp_head: Node3D = null
var gp_arm_l: Node3D = null
var gp_arm_r: Node3D = null
var gp_leg_l: Node3D = null
var gp_leg_r: Node3D = null
var gp_t := 0.0
var arm_a_local := Vector3.ZERO
var arm_b_local := Vector3.ZERO

func _install_test_hooks() -> void:
	_cb_go = JavaScriptBridge.create_callback(_hook_go)
	_cb_act = JavaScriptBridge.create_callback(_hook_act)
	_cb_restart = JavaScriptBridge.create_callback(_hook_restart)
	_cb_look = JavaScriptBridge.create_callback(_hook_look)
	_cb_freeze = JavaScriptBridge.create_callback(_hook_freeze)
	_cb_arm = JavaScriptBridge.create_callback(_hook_arm)
	_cb_bone = JavaScriptBridge.create_callback(_hook_bone)
	_cb_caught = JavaScriptBridge.create_callback(_hook_caught)
	var win := JavaScriptBridge.get_interface("window")
	win.__geddoGo = _cb_go
	win.__geddoAct = _cb_act
	win.__geddoRestart = _cb_restart
	win.__geddoLook = _cb_look
	win.__geddoFreeze = _cb_freeze
	win.__geddoArm = _cb_arm
	win.__geddoBone = _cb_bone
	win.__geddoCaught = _cb_caught
	_cb_place = JavaScriptBridge.create_callback(_hook_place)
	win.__geddoPlace = _cb_place
	_cb_hide = JavaScriptBridge.create_callback(_hook_hide)
	win.__geddoHide = _cb_hide
	_cb_noise = JavaScriptBridge.create_callback(_hook_noise)
	win.__geddoNoise = _cb_noise
	_cb_battery = JavaScriptBridge.create_callback(_hook_battery)
	win.__geddoBattery = _cb_battery
	_cb_status = JavaScriptBridge.create_callback(_hook_status)
	win.__geddoStatusHook = _cb_status
	_cb_probe = JavaScriptBridge.create_callback(_hook_probe)
	win.__geddoProbe = _cb_probe
	win.__geddoFreezeFace = _cb_freeze

func _hook_go(args: Array) -> void:
	if args.size() >= 2:
		var yy := 0.0
		if args.size() >= 3:
			yy = float(args[2])
		player.global_position = Vector3(float(args[0]), yy, float(args[1]))
		player.velocity = Vector3.ZERO

func _hook_restart(_args: Array) -> void:
	_restart()

func _hook_arm(args: Array) -> void:
	if arm_model != null and args.size() >= 6:
		arm_model.position = Vector3(float(args[0]), float(args[1]), float(args[2]))
		arm_model.rotation = Vector3(float(args[3]), float(args[4]), float(args[5]))

func _hook_bone(args: Array) -> void:
	if arm_skel == null or args.size() < 3:
		return
	var bi := arm_skel.find_bone(String(args[0]))
	if bi < 0:
		return
	var axis := Vector3.RIGHT
	if int(args[1]) == 1:
		axis = Vector3.UP
	elif int(args[1]) == 2:
		axis = Vector3.BACK
	arm_skel.set_bone_pose_rotation(bi, Quaternion(axis, deg_to_rad(float(args[2]))))

func _hook_freeze(args: Array) -> void:
	if woman != null:
		woman.active = false
		woman.velocity = Vector3.ZERO
		if args.size() >= 2:
			woman.global_position = Vector3(float(args[0]), 0.0, float(args[1]))
		woman.rotation.y = PI

func _hook_look(args: Array) -> void:
	if args.size() >= 2:
		cam_yaw = float(args[0])
		cam_pitch = clampf(float(args[1]), -32.0, 26.0)

func _hook_act(_args: Array) -> void:
	_on_action()

func _hook_caught(_args: Array) -> void:
	_on_caught()

func _hook_place(args: Array) -> void:
	if woman != null and args.size() >= 2:
		woman.global_position = Vector3(float(args[0]), 0.0, float(args[1]))
		woman.velocity = Vector3.ZERO
		woman.active = true
		woman.chasing = false
		woman.has_noise = false

func _hook_hide(_args: Array) -> void:
	_on_hide_pressed()

func _hook_noise(args: Array) -> void:
	if args.size() >= 2:
		make_noise(Vector3(float(args[0]), 0.0, float(args[1])), 1.0)

func _hook_battery(args: Array) -> void:
	if args.size() >= 1:
		battery = float(args[0])


func _cam_inside() -> bool:
	# true when the camera is buried in solid geometry: a buried camera has
	# solid surface within a few centimetres in three or more directions
	if cam == null:
		return false
	var cp := cam.global_position
	var near_hits := 0
	var dirs := [Vector3(0, 0, -1), Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, -1, 0)]
	for d in dirs:
		var q := PhysicsRayQueryParameters3D.create(cp, cp + Vector3(d) * 0.60, 1)
		var h := get_world_3d().direct_space_state.intersect_ray(q)
		if h and Vector3(h["position"]).distance_to(cp) < 0.09:
			near_hits += 1
	return near_hits >= 3

func _hook_probe(_args: Array) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.__geddoInside=%s;window.__geddoCamY=%.2f;" % ["true" if _cam_inside() else "false", cam.global_position.y], true)

func _hook_status(_args: Array) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.__geddoStatus={hidden:%s,trapped:%.2f,battery:%.1f,noise:%s,chase:%s,day:%d,keys:%d};" % ["true" if hidden else "false", trapped, battery, "true" if (woman != null and woman.has_noise) else "false", "true" if (woman != null and woman.chasing) else "false", day, keys_taken], true)

func _count_launch() -> void:
	var path := "user://launch.cfg"
	var cfg := ConfigFile.new()
	if cfg.load(path) == OK and bool(cfg.get_value("m", "sent", false)):
		return
	var http := HTTPRequest.new()
	add_child(http)
	var err := http.request("https://abacus.jasoncameron.dev/hit/mazzix/geddo")
	if err == OK:
		cfg.set_value("m", "sent", true)
		cfg.save(path)

func _make_materials() -> void:
	# one drawn world: flat stylised colours, gentle roughness, no photographs
	mat_wall = StandardMaterial3D.new()
	mat_wall.albedo_color = Color(0.72, 0.70, 0.66)
	mat_wall.albedo_texture = _tex_wall()
	mat_wall.uv1_triplanar = true
	mat_wall.uv1_scale = Vector3(0.85, 0.85, 0.85)
	mat_wall.roughness = 0.92
	mat_floor = StandardMaterial3D.new()
	mat_floor.albedo_color = Color(0.88, 0.85, 0.82)
	mat_floor.albedo_texture = _tex_floor()
	mat_floor.uv1_triplanar = true
	mat_floor.uv1_scale = Vector3(1.5, 1.5, 1.5)
	mat_floor.roughness = 0.72
	mat_wood = StandardMaterial3D.new()
	mat_wood.albedo_color = Color(0.48, 0.31, 0.19)
	mat_wood.roughness = 0.70
	mat_dark = StandardMaterial3D.new()
	mat_dark.albedo_color = Color(0.17, 0.19, 0.24)
	mat_dark.roughness = 0.78
	mat_ceil = StandardMaterial3D.new()
	mat_ceil.albedo_color = Color(0.68, 0.66, 0.62)
	mat_ceil.albedo_texture = _tex_ceil()
	mat_ceil.uv1_triplanar = true
	mat_ceil.uv1_scale = Vector3(0.60, 0.60, 0.60)
	mat_ceil.roughness = 0.96
	mat_ceil.emission_enabled = true
	mat_ceil.emission = Color(0.16, 0.14, 0.11)
	mat_ceil.emission_energy_multiplier = 0.14
	mat_ground = StandardMaterial3D.new()
	mat_ground.albedo_color = Color(0.15, 0.17, 0.15)
	mat_ground.roughness = 1.0
	mat_ground.emission_enabled = true
	mat_ground.emission = Color(0.07, 0.09, 0.08)
	mat_ground.emission_energy_multiplier = 1.0
	mat_trim = StandardMaterial3D.new()
	mat_trim.albedo_color = Color(0.26, 0.17, 0.11)
	mat_trim.roughness = 0.60
	mat_dado = StandardMaterial3D.new()
	mat_dado.albedo_color = Color(0.40, 0.45, 0.40)
	mat_dado.roughness = 0.88
	mat_gold = StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.95, 0.76, 0.22)
	mat_gold.metallic = 0.6
	mat_gold.roughness = 0.35
	mat_gold.emission_enabled = true
	mat_gold.emission = Color(0.95, 0.7, 0.15)
	mat_gold.emission_energy_multiplier = 0.6

func _mesh_box(size: Vector3, pos: Vector3, mat: Material, parent: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

func _solid_box(size: Vector3, pos: Vector3, mat: Material, parent: Node3D) -> MeshInstance3D:
	var mi := _mesh_box(size, pos, mat, parent)
	if parent == self and walls_body != null:
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		cs.position = pos
		walls_body.add_child(cs)
	return mi

func _tex_wall() -> ImageTexture:
	# drawn wallpaper: two soft tones with a small diamond motif, no photographs
	var s := 64
	var img := Image.create(s, s, false, Image.FORMAT_RGB8)
	var base := Color(0.80, 0.74, 0.64)
	var band := Color(0.70, 0.64, 0.54)
	var dot := Color(0.58, 0.51, 0.42)
	for y in s:
		for x in s:
			var c := base
			if (x % 32) < 16:
				c = band
			var dx := absi((x % 32) - 8)
			var dy := absi((y % 32) - 8)
			if dx + dy <= 2:
				c = dot
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)

func _tex_floor() -> ImageTexture:
	# drawn planks: flat tones, dark seams, no photographic grain
	var s := 64
	var img := Image.create(s, s, false, Image.FORMAT_RGB8)
	var a := Color(0.57, 0.41, 0.28)
	var b := Color(0.50, 0.35, 0.23)
	var seam := Color(0.29, 0.19, 0.12)
	for y in s:
		var row := int(y / 16.0)
		for x in s:
			var c := a if row % 2 == 0 else b
			if y % 16 == 0:
				c = seam
			elif (x + row * 23) % 32 == 0:
				c = seam
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)

func _tex_ceil() -> ImageTexture:
	# drawn plaster panels
	var s := 32
	var img := Image.create(s, s, false, Image.FORMAT_RGB8)
	var base := Color(0.80, 0.78, 0.74)
	var line := Color(0.70, 0.68, 0.64)
	for y in s:
		for x in s:
			var c := base
			if y % 16 == 0 or x % 16 == 0:
				c = line
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)

# --- house scale: the old 26 x 20 plan was too tight, so every house coordinate
# is mapped through these helpers at build time. Rooms come out 6 m or wider,
# the halls wider still, and every piece of furniture moves with its wall.
const OX := [-13.0, -9.0, -3.0, 3.0, 8.6, 13.0]
const NX := [-18.0, -12.0, -4.0, 4.0, 11.0, 18.0]
const ZSC := 1.40

func _hx(x: float) -> float:
	for i in range(OX.size() - 1):
		var a: float = OX[i]
		var b: float = OX[i + 1]
		if x <= b or i == OX.size() - 2:
			var t: float = clampf((x - a) / (b - a), 0.0, 1.0)
			return lerpf(NX[i], NX[i + 1], t)
	return NX[NX.size() - 1]

func _hxs(x: float) -> float:
	for i in range(OX.size() - 1):
		var a: float = OX[i]
		var b: float = OX[i + 1]
		if x <= b or i == OX.size() - 2:
			return (NX[i + 1] - NX[i]) / (b - a)
	return 1.0

func _hz(z: float) -> float:
	return z * ZSC

func _hp(p: Vector3) -> Vector3:
	return Vector3(_hx(p.x), p.y, _hz(p.z))

func _hbox(size: Vector3, pos: Vector3, mat: Material, parent: Node3D) -> MeshInstance3D:
	return _mesh_box(Vector3(size.x * _hxs(pos.x), size.y, size.z * ZSC), _hp(pos), mat, parent)

func _hsolid(size: Vector3, pos: Vector3, mat: Material, parent: Node3D) -> MeshInstance3D:
	return _solid_box(Vector3(size.x * _hxs(pos.x), size.y, size.z * ZSC), _hp(pos), mat, parent)

func _wall_at(x1: float, z1: float, x2: float, z2: float, y0: float, mat: Material = null) -> void:
	x1 = _hx(x1)
	x2 = _hx(x2)
	z1 = _hz(z1)
	z2 = _hz(z2)
	var horizontal := absf(x2 - x1) > absf(z2 - z1)
	var size: Vector3
	if horizontal:
		size = Vector3(absf(x2 - x1) + WALL_T, WALL_H, WALL_T)
	else:
		size = Vector3(WALL_T, WALL_H, absf(z2 - z1) + WALL_T)
	var mid := Vector3((x1 + x2) * 0.5, y0 + WALL_H * 0.5, (z1 + z2) * 0.5)
	_mesh_box(size, mid, mat if mat != null else mat_wall, self)
	# wall furniture so a wall is never one blank plane at arm's length:
	# a darker dado panel on the lower third, a skirting board, a picture rail
	# and a cornice at the top. Meshes only, no collision.
	if mat == null:
		var t := WALL_T + 0.03
		var band := Vector3(size.x + 0.02, 1.05, t) if horizontal else Vector3(t, 1.05, size.z + 0.02)
		_mesh_box(band, Vector3(mid.x, y0 + 0.525, mid.z), mat_dado, self)
		var skirt := Vector3(size.x + 0.04, 0.15, WALL_T + 0.05) if horizontal else Vector3(WALL_T + 0.05, 0.15, size.z + 0.04)
		_mesh_box(skirt, Vector3(mid.x, y0 + 0.075, mid.z), mat_trim, self)
		var rail := Vector3(size.x + 0.02, 0.07, WALL_T + 0.045) if horizontal else Vector3(WALL_T + 0.045, 0.07, size.z + 0.02)
		_mesh_box(rail, Vector3(mid.x, y0 + 1.09, mid.z), mat_trim, self)
		var pic := Vector3(size.x + 0.02, 0.06, WALL_T + 0.04) if horizontal else Vector3(WALL_T + 0.04, 0.06, size.z + 0.02)
		_mesh_box(pic, Vector3(mid.x, y0 + 2.20, mid.z), mat_trim, self)
		var crown := Vector3(size.x + 0.03, 0.12, WALL_T + 0.05) if horizontal else Vector3(WALL_T + 0.05, 0.12, size.z + 0.03)
		_mesh_box(crown, Vector3(mid.x, y0 + WALL_H - 0.06, mid.z), mat_trim, self)
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	cs.position = mid
	walls_body.add_child(cs)

func _wall(x1: float, z1: float, x2: float, z2: float) -> void:
	_wall_at(x1, z1, x2, z2, 0.0)

func _build_house() -> void:
	walls_body = StaticBody3D.new()
	walls_body.collision_layer = 1
	walls_body.collision_mask = 0
	add_child(walls_body)

	# floor + ceiling
	_hbox(Vector3(HX * 2, 0.2, HZ * 2), Vector3(0, -0.1, 0), mat_floor, self)
	# ground outside the house so the last metre before the win is not a void
	_hbox(Vector3(64, 0.2, 64), Vector3(0, -0.14, 0), mat_ground, self)
	# a small porch outside the front door
	_mesh_box(Vector3(4.0, 0.2, 2.4), Vector3(_hx(-3.5), -0.1, HZ + 1.2), mat_dark, self)

	# outer walls, with the front door gap on the south wall (x -4.2 .. -2.8)
	_wall(-HX, HZ, -4.2, HZ)
	_wall(-2.8, HZ, HX, HZ)
	_wall(-HX, -HZ, HX, -HZ)
	_wall(-HX, -HZ, -HX, HZ)
	_wall(HX, -HZ, HX, HZ)

	# interior partitions with doorways
	_wall(-3.0, -HZ, -3.0, -1.3)
	_wall(-3.0, 1.3, -3.0, HZ)
	_wall(3.0, -HZ, 3.0, 2.0)
	_wall(3.0, 4.2, 3.0, HZ)
	_wall(-HX, 0.0, -6.6, 0.0)
	_wall(-5.4, 0.0, -3.0, 0.0)
	_wall(3.0, -3.0, 5.6, -3.0)
	_wall(7.4, -3.0, HX, -3.0)
	# centre band split into a north room, a middle hall and a front hall
	_wall(-3.0, -5.5, -0.9, -5.5)
	_wall(0.9, -5.5, 3.0, -5.5)
	_wall(-3.0, 5.2, -1.0, 5.2)
	_wall(0.8, 5.2, 3.0, 5.2)
	# east wing: north-east store room and south-east room
	_wall(8.6, -HZ, 8.6, -6.6)
	_wall(8.6, -5.0, 8.6, -3.0)
	_wall(8.6, 3.5, 8.6, 8.6)
	_wall(8.6, 10.0, 8.6, HZ)
	_wall(3.0, 3.5, 7.0, 3.5)
	_wall(8.4, 3.5, HX, 3.5)
	# west wing: far north-west room and south-west room
	_wall(-9.0, -HZ, -9.0, -6.5)
	_wall(-9.0, -5.0, -9.0, 0.0)
	_wall(-HX, 4.0, -9.4, 4.0)
	_wall(-8.0, 4.0, -3.0, 4.0)

	# furniture / clutter (cheap boxes only)
	_hsolid(Vector3(1.8, 0.75, 0.9), Vector3(-6.6, 0.38, -5.2), mat_wood, self)   # bed
	_hsolid(Vector3(1.6, 0.1, 0.8), Vector3(-6.6, 0.78, -5.2), mat_dark, self)
	_hsolid(Vector3(1.4, 0.8, 0.7), Vector3(-1.0, 0.4, 5.8), mat_wood, self)      # table
	_hsolid(Vector3(0.6, 0.9, 0.6), Vector3(5.2, 0.45, 5.4), mat_wood, self)      # crate
	_hsolid(Vector3(0.9, 1.9, 0.7), Vector3(8.2, 0.95, 0.6), mat_dark, self)      # cupboard
	_hsolid(Vector3(2.0, 1.1, 0.6), Vector3(6.4, 0.55, -6.2), mat_wood, self)     # dresser
	_hsolid(Vector3(0.5, 0.5, 0.5), Vector3(-8.2, 0.25, 3.4), mat_dark, self)
	# props in the corridor so the torch throws real shadows
	_hsolid(Vector3(0.7, 0.9, 0.7), Vector3(-2.1, 0.45, 0.6), mat_wood, self)
	_hsolid(Vector3(0.5, 0.6, 0.5), Vector3(-0.4, 0.30, -1.2), mat_dark, self)
	_hsolid(Vector3(1.1, 0.45, 0.55), Vector3(1.6, 0.22, 1.9), mat_wood, self)
	_hsolid(Vector3(0.35, 1.5, 0.35), Vector3(-2.5, 0.75, -3.6), mat_dark, self)

	# --- kitchen (south-east room)
	var m_cab := StandardMaterial3D.new()
	m_cab.albedo_color = Color(0.80, 0.77, 0.70)
	m_cab.roughness = 0.75
	var m_top := StandardMaterial3D.new()
	m_top.albedo_color = Color(0.52, 0.54, 0.57)
	m_top.roughness = 0.45
	var m_steel := StandardMaterial3D.new()
	m_steel.albedo_color = Color(0.76, 0.78, 0.80)
	m_steel.metallic = 0.35
	m_steel.roughness = 0.35
	var m_stove := StandardMaterial3D.new()
	m_stove.albedo_color = Color(0.16, 0.16, 0.18)
	m_stove.roughness = 0.50
	_hsolid(Vector3(3.4, 0.86, 0.62), Vector3(5.6, 0.43, 4.35), m_cab, self)
	_hsolid(Vector3(3.5, 0.07, 0.68), Vector3(5.6, 0.89, 4.35), m_top, self)
	_hsolid(Vector3(0.9, 0.86, 0.62), Vector3(9.5, 0.43, 4.35), m_cab, self)
	_hsolid(Vector3(0.92, 0.05, 0.64), Vector3(9.5, 0.88, 4.35), m_stove, self)
	for bx in [-0.20, 0.20]:
		for bz in [-0.14, 0.14]:
			_hbox(Vector3(0.20, 0.02, 0.20), Vector3(9.5 + bx, 0.915, 4.35 + bz), m_top, self)
	_hsolid(Vector3(0.95, 1.95, 0.72), Vector3(12.25, 0.98, 4.45), m_steel, self)
	_hsolid(Vector3(0.06, 0.55, 0.06), Vector3(11.86, 1.35, 4.10), m_steel, self)
	# sink
	_hsolid(Vector3(0.62, 0.16, 0.44), Vector3(7.4, 0.83, 4.35), m_steel, self)
	_hsolid(Vector3(0.05, 0.22, 0.05), Vector3(7.4, 1.02, 4.18), m_steel, self)
	# kitchen table + two chairs
	_hsolid(Vector3(1.30, 0.08, 0.85), Vector3(7.6, 0.74, 7.3), mat_wood, self)
	for lx in [-1.0, 1.0]:
		for lz in [-1.0, 1.0]:
			_hsolid(Vector3(0.07, 0.72, 0.07), Vector3(7.6 + lx * 0.55, 0.36, 7.3 + lz * 0.33), mat_wood, self)
	_hsolid(Vector3(0.44, 0.06, 0.44), Vector3(6.4, 0.46, 7.3), mat_wood, self)
	_hsolid(Vector3(0.44, 0.55, 0.06), Vector3(6.4, 0.72, 7.52), mat_wood, self)
	_hsolid(Vector3(0.44, 0.06, 0.44), Vector3(8.8, 0.46, 7.3), mat_wood, self)
	_hsolid(Vector3(0.44, 0.55, 0.06), Vector3(8.8, 0.72, 7.52), mat_wood, self)
	# --- furniture in the new rooms
	_hsolid(Vector3(1.7, 1.05, 0.6), Vector3(11.2, 0.52, -9.2), mat_wood, self)   # key dresser (NE store room)
	_hsolid(Vector3(0.9, 0.5, 0.9), Vector3(11.6, 0.25, -6.0), mat_dark, self)
	_hsolid(Vector3(1.4, 0.85, 0.6), Vector3(10.0, 0.42, -4.2), mat_wood, self)
	_hsolid(Vector3(1.2, 0.9, 0.6), Vector3(11.4, 0.45, 7.5), mat_wood, self)     # SE room
	_hsolid(Vector3(0.7, 0.7, 0.7), Vector3(5.0, 0.35, 8.2), mat_dark, self)
	_hsolid(Vector3(1.8, 1.15, 0.6), Vector3(-11.6, 0.57, -8.6), mat_wood, self)  # far NW room
	_hsolid(Vector3(0.8, 0.8, 0.8), Vector3(-10.4, 0.4, -6.0), mat_dark, self)
	_hsolid(Vector3(1.5, 0.75, 0.9), Vector3(-11.2, 0.37, 7.4), mat_wood, self)   # SW room
	_hsolid(Vector3(0.6, 0.6, 0.6), Vector3(-6.4, 0.3, 8.4), mat_dark, self)
	_hsolid(Vector3(2.2, 1.5, 0.5), Vector3(0.0, 0.75, -9.4), mat_wood, self)     # north room shelves
	_hsolid(Vector3(0.9, 0.9, 0.9), Vector3(-2.0, 0.45, -8.6), mat_dark, self)
	_hsolid(Vector3(1.1, 0.45, 0.55), Vector3(1.9, 0.22, -2.2), mat_wood, self)
	_hsolid(Vector3(0.35, 1.5, 0.35), Vector3(7.6, 0.75, 6.4), mat_dark, self)
	# --- furniture
	# bed (north-west room)
	_hsolid(Vector3(2.0, 0.28, 1.05), Vector3(-7.2, 0.14, -5.0), mat_wood, self)
	_hsolid(Vector3(1.9, 0.22, 0.95), Vector3(-7.2, 0.38, -5.0), mat_dark, self)
	_hsolid(Vector3(0.45, 0.14, 0.70), Vector3(-7.95, 0.50, -5.0), mat_wall, self)
	_hsolid(Vector3(2.0, 0.55, 0.12), Vector3(-7.2, 0.30, -5.60), mat_wood, self)
	# wardrobe
	_hsolid(Vector3(1.15, 2.0, 0.55), Vector3(-8.15, 1.0, 1.6), mat_wood, self)
	_hsolid(Vector3(0.52, 1.85, 0.05), Vector3(-8.15, 1.0, 1.90), mat_dark, self)
	_hsolid(Vector3(0.05, 0.06, 0.04), Vector3(-8.28, 1.05, 1.93), mat_gold, self)
	# dining table + two chairs (front room)
	_hsolid(Vector3(1.5, 0.09, 0.95), Vector3(1.9, 0.74, 4.9), mat_wood, self)
	for lx in [-1.0, 1.0]:
		for lz in [-1.0, 1.0]:
			_hsolid(Vector3(0.09, 0.72, 0.09), Vector3(1.9 + lx * 0.62, 0.36, 4.9 + lz * 0.38), mat_wood, self)
	for cz in [4.05, 5.75]:
		_hsolid(Vector3(0.46, 0.07, 0.46), Vector3(1.9, 0.45, cz), mat_dark, self)
		_hsolid(Vector3(0.46, 0.55, 0.07), Vector3(1.9, 0.72, cz + (0.20 if cz < 5 else -0.20)), mat_dark, self)
	# kitchen counter run (east room)
	_hsolid(Vector3(0.65, 0.9, 2.6), Vector3(8.2, 0.45, 4.2), mat_wood, self)
	_hsolid(Vector3(0.70, 0.07, 2.7), Vector3(8.2, 0.93, 4.2), mat_dark, self)
	# crates and clutter
	_hsolid(Vector3(0.55, 0.55, 0.55), Vector3(5.4, 0.28, 2.6), mat_wood, self)
	_hsolid(Vector3(0.45, 0.45, 0.45), Vector3(5.4, 0.78, 2.62), mat_wood, self)
	_hsolid(Vector3(0.80, 0.06, 1.60), Vector3(-5.4, 0.04, 2.2), mat_dark, self)
	_hsolid(Vector3(0.35, 0.35, 0.35), Vector3(2.6, 0.18, -5.6), mat_dark, self)
	# door frames around the openings
	for fr in [[-3.0, 1.3], [-3.0, -1.3], [3.0, 2.0], [3.0, 4.2]]:
		_hbox(Vector3(0.10, 2.25, 0.10), Vector3(fr[0], 1.12, fr[1] + 0.75), mat_wood, self)
		_hbox(Vector3(0.10, 2.25, 0.10), Vector3(fr[0], 1.12, fr[1] - 0.75), mat_wood, self)
		_hbox(Vector3(0.10, 0.12, 1.60), Vector3(fr[0], 2.20, fr[1]), mat_wood, self)
	# an open interior door leaning against a wall
	_hbox(Vector3(0.06, 2.1, 0.85), Vector3(-3.12, 1.05, 3.4), mat_wood, self)

	# dim room lights (no shadows - cheap)
	var l1 := OmniLight3D.new()
	l1.position = Vector3(0.0, 2.6, 0.0)
	l1.light_color = Color(1.0, 0.82, 0.6)
	l1.light_energy = 0.24
	l1.shadow_enabled = false
	l1.omni_range = 12.0
	add_child(l1)

	for lp in [Vector3(10.6, 2.6, -7.4), Vector3(-10.8, 2.6, -7.6), Vector3(10.6, 2.6, 6.6), Vector3(-10.6, 2.6, 6.6), Vector3(0.0, 2.6, -7.8), Vector3(0.0, 2.6, 7.6)]:
		var lr := OmniLight3D.new()
		lr.position = lp
		lr.light_color = Color(1.0, 0.80, 0.58)
		lr.light_energy = 0.30
		lr.omni_range = 12.0
		lr.shadow_enabled = false
		add_child(lr)

	var moon := OmniLight3D.new()
	moon.position = Vector3(-3.5, 5.0, 11.0)
	moon.light_color = Color(0.55, 0.62, 0.88)
	moon.light_energy = 2.2
	moon.omni_range = 26.0
	moon.shadow_enabled = false
	add_child(moon)

	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.025, 0.03, 0.045)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.45, 0.5, 0.65)
	env.ambient_light_energy = 0.16
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.82
	env.fog_enabled = true
	env.fog_light_color = Color(0.045, 0.055, 0.08)
	env.fog_light_energy = 0.7
	env.fog_density = 0.030
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 1.35
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 0.80
	we.environment = env
	add_child(we)
	_build_upper()

func _build_upper() -> void:
	# first floor slab (which is also the ground ceiling) with a stairwell
	# opening in the front hall, a staircase up into it, and a full upper storey
	var U := 3.65
	# stairwell in the front hall, in the new (already scaled) coordinates
	var sx0 := -3.40
	var sx1 := 2.20
	var sz0 := 12.40
	var sz1 := 13.80
	var zc := (sz0 + sz1) * 0.5
	var pieces := [
		[Vector3(HX * 2.0, 0.10, HZ - sz1), Vector3(0.0, U - 0.10, (sz1 + HZ) * 0.5)],
		[Vector3(sx0 + HX, 0.10, HZ + sz1), Vector3((sx0 - HX) * 0.5, U - 0.10, (sz1 - HZ) * 0.5)],
		[Vector3(HX - sx1, 0.10, HZ + sz1), Vector3((HX + sx1) * 0.5, U - 0.10, (sz1 - HZ) * 0.5)]
	]
	for pc in pieces:
		var size: Vector3 = pc[0]
		var off: Vector3 = pc[1]
		_mesh_box(size, off, mat_ceil, self)
		var sb := StaticBody3D.new()
		sb.collision_layer = 1
		sb.collision_mask = 0
		add_child(sb)
		var scs := CollisionShape3D.new()
		var ssh := BoxShape3D.new()
		ssh.size = size
		scs.shape = ssh
		scs.position = off
		sb.add_child(scs)

	# --- staircase
	var steps := 14
	var run := (sx1 - sx0) / float(steps)
	var rise := U / float(steps)
	for i in steps:
		var top := rise * float(i + 1)
		var cx := sx0 + run * (float(i) + 0.5)
		# solid steps: the player must never be able to walk into the stair volume
		_solid_box(Vector3(run + 0.02, top, sz1 - sz0), Vector3(cx, top * 0.5, zc), mat_wood, self)
		# balustrade on the open side, one solid block per step
		_solid_box(Vector3(run + 0.02, 0.95, 0.10), Vector3(cx, top + 0.475, sz0), mat_wood, self)
	# walkable ramp whose top surface stays above every step top, so the camera
	# rides over the steps instead of sinking into them
	var rx0 := sx0 - 0.60
	var ry1 := U + rise
	var ang := atan2(ry1, sx1 - rx0)
	var rlen := sqrt(pow(sx1 - rx0, 2.0) + ry1 * ry1)
	var rb := StaticBody3D.new()
	rb.collision_layer = 1
	rb.collision_mask = 0
	add_child(rb)
	var rcs := CollisionShape3D.new()
	var rshape := BoxShape3D.new()
	rshape.size = Vector3(rlen, 0.20, sz1 - sz0)
	rcs.shape = rshape
	rcs.position = Vector3((rx0 + sx1) * 0.5, ry1 * 0.5 - 0.11, zc)
	rcs.rotation.z = ang
	rb.add_child(rcs)
	# handrail cap running up the balustrade
	var cap := _mesh_box(Vector3(rlen + 0.30, 0.07, 0.14), Vector3(0.0, 0.0, 0.0), mat_wood, self)
	cap.position = Vector3((sx0 + sx1) * 0.5, U * 0.5 + 0.95, sz0)
	cap.rotation.z = ang
	# newel post at the foot of the stairs
	_mesh_box(Vector3(0.13, 1.10, 0.13), Vector3(sx0 - 0.10, 0.55, sz0), mat_wood, self)

	# --- upper storey walls
	_wall_at(-HX, HZ, HX, HZ, U)
	_wall_at(-HX, -HZ, HX, -HZ, U)
	_wall_at(-HX, -HZ, -HX, HZ, U)
	_wall_at(HX, -HZ, HX, HZ, U)
	# west rooms
	_wall_at(-3.0, -HZ, -3.0, -1.3, U)
	_wall_at(-3.0, 1.3, -3.0, HZ, U)
	_wall_at(-HX, 0.0, -6.6, 0.0, U)
	_wall_at(-5.4, 0.0, -3.0, 0.0, U)
	# east rooms
	_wall_at(3.0, -HZ, 3.0, -3.0, U)
	_wall_at(3.0, 0.0, 3.0, HZ, U)
	_wall_at(3.0, -3.0, 5.6, -3.0, U)
	_wall_at(7.4, -3.0, HX, -3.0, U)
	# upper landing off the stair head
	_wall_at(-3.0, -5.5, -0.9, -5.5, U)
	_wall_at(0.9, -5.5, 3.0, -5.5, U)
	# roof over the first floor
	_mesh_box(Vector3(HX * 2.0, 0.20, HZ * 2.0), Vector3(0.0, U + WALL_H + 0.10, 0.0), mat_ceil, self)

	# --- upper floor furniture
	_hsolid(Vector3(2.0, 0.28, 1.05), Vector3(-7.2, U + 0.14, -5.0), mat_wood, self)
	_hsolid(Vector3(1.9, 0.22, 0.95), Vector3(-7.2, U + 0.38, -5.0), mat_dark, self)
	_hsolid(Vector3(0.45, 0.14, 0.70), Vector3(-7.95, U + 0.50, -5.0), mat_ceil, self)
	_hsolid(Vector3(1.15, 2.0, 0.55), Vector3(-8.15, U + 1.0, 1.6), mat_wood, self)
	_hsolid(Vector3(0.52, 1.85, 0.05), Vector3(-8.15, U + 1.0, 1.90), mat_dark, self)
	_hsolid(Vector3(1.9, 1.0, 0.6), Vector3(11.2, U + 0.50, 7.2), mat_wood, self)
	_hsolid(Vector3(2.2, 1.5, 0.5), Vector3(0.0, U + 0.75, -9.4), mat_wood, self)
	_hsolid(Vector3(0.7, 0.7, 0.7), Vector3(-2.0, U + 0.35, -8.6), mat_dark, self)
	_hsolid(Vector3(0.9, 0.9, 0.9), Vector3(9.4, U + 0.45, 5.6), mat_dark, self)
	_hsolid(Vector3(1.4, 0.85, 0.6), Vector3(4.2, U + 0.42, -6.4), mat_wood, self)
	_hbox(Vector3(3.2, 0.02, 2.2), Vector3(-6.6, U + 0.012, -2.4), mat_dark, self)

	# --- upper lighting
	for lp in [Vector3(-7.0, U + 3.20, -6.0), Vector3(8.0, U + 3.20, 2.0), Vector3(0.0, U + 3.20, -6.0), Vector3(9.6, U + 3.20, -6.6)]:
		var lu := OmniLight3D.new()
		lu.position = _hp(lp)
		lu.light_color = Color(1.0, 0.82, 0.60)
		lu.light_energy = 0.34
		lu.omni_range = 11.0
		lu.shadow_enabled = false
		add_child(lu)

	# plug the sliver of open floor west of the foot of the stairs
	_solid_box(Vector3(0.16, 0.20, sz1 - sz0), Vector3(sx0 - 0.10, U - 0.05, zc), mat_floor, self)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.position = _hp(Vector3(-0.1, 0.0, 8.2))
	player.rotation.y = 0.0
	player.collision_layer = 2
	player.collision_mask = 1
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.15
	cs.shape = cap
	cs.position = Vector3(0, 0.58, 0)
	player.add_child(cs)
	add_child(player)

	cam = Camera3D.new()
	cam.fov = 72.0
	cam.near = 0.05
	cam.far = 40.0
	cam.position = Vector3(-1.5, 1.62, 2.9)
	add_child(cam)
	cam_yaw = 0.0

	# flashlight lives on the camera, like a first-person torch
	flash = SpotLight3D.new()
	flash.position = Vector3(0.10, -0.10, 0.0)
	flash.spot_range = 11.0
	flash.spot_angle = 46.0
	flash.spot_attenuation = 1.4
	flash.shadow_bias = 0.04
	flash.rotation_degrees = Vector3(-1, 0, 0)
	flash.light_color = Color(1.0, 0.94, 0.80)
	flash.light_energy = 6.2
	flash.spot_range = 18.0
	flash.spot_angle = 42.0
	flash.spot_angle_attenuation = 1.1
	flash.shadow_enabled = true
	flash.shadow_bias = 0.04
	flash.shadow_normal_bias = 1.5
	flash.shadow_blur = 1.6
	flash.light_cull_mask = 1
	cam.add_child(flash)

	var fill := OmniLight3D.new()
	fill.position = Vector3(0, 0.0, 0.4)
	fill.light_color = Color(1.0, 0.9, 0.78)
	fill.light_energy = 0.28
	fill.omni_range = 4.0
	cam.add_child(fill)

	_build_hand()

func _seg(a: Vector3, b: Vector3, r: float, mat: Material, parent: Node3D) -> MeshInstance3D:
	var d := b - a
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.radial_segments = 8
	cm.rings = 2
	cm.height = max(d.length() + r * 1.7, r * 2.05)
	mi.mesh = cm
	mi.material_override = mat
	var dir := d.normalized()
	var q := Quaternion(Vector3.UP, dir)
	mi.transform = Transform3D(Basis(q), (a + b) * 0.5)
	parent.add_child(mi)
	return mi

const ARM_SHOULDER_T := Vector3(0.24, -0.08, 0.20)
const ARM_HAND_T := Vector3(0.03, -0.06, -0.22)
const TORCH_OFF := Vector3(0.0, 0.05, 0.0)

func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n as Skeleton3D
	for c in n.get_children():
		var r := _find_skel(c)
		if r != null:
			return r
	return null

const ARM_CUT_CODE := """shader_type spatial;
render_mode cull_disabled;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap;
uniform vec3 skin_col : source_color = vec3(0.62, 0.50, 0.44);
uniform vec3 a_pt = vec3(0.0);
uniform vec3 b_pt = vec3(0.0);
uniform float rad = 0.13;
void fragment() {
	vec3 wp = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 ab = b_pt - a_pt;
	float t = clamp(dot(wp - a_pt, ab) / max(dot(ab, ab), 0.0001), 0.0, 1.0);
	if (distance(wp, a_pt + ab * t) > rad) {
		discard;
	}
	ALBEDO = skin_col * mix(vec3(1.0), texture(albedo_tex, UV).rgb, 0.35);
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = 1.4;
	ROUGHNESS = 0.78;
	METALLIC = 0.0;
	EMISSION = vec3(0.055, 0.040, 0.032);
}
"""

func _limb(a: Vector3, b: Vector3, r: float, mat: Material, parent: Node3D) -> MeshInstance3D:
	var d := b - a
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.radial_segments = 14
	cm.rings = 3
	cm.height = max(d.length() + r * 1.2, r * 2.1)
	mi.mesh = cm
	mi.material_override = mat
	mi.transform = Transform3D(Basis(Quaternion(Vector3.UP, d.normalized())), (a + b) * 0.5)
	mi.layers = 2
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _build_hand() -> void:
	# stylised cartoon arm holding a torch, built in camera space.
	# the portrait frame is narrow, so the fist sits well inside it and the
	# torch runs forward toward the middle of the screen where it reads
	hand = Node3D.new()
	hand.name = "Arm"
	cam.add_child(hand)
	var arm := Node3D.new()
	arm.name = "ArmModel"
	hand.add_child(arm)
	arm_model = arm

	var m_skin := StandardMaterial3D.new()
	m_skin.albedo_color = Color(0.52, 0.34, 0.24)
	m_skin.roughness = 0.62
	var m_sleeve := StandardMaterial3D.new()
	m_sleeve.albedo_color = Color(0.24, 0.30, 0.37)
	m_sleeve.roughness = 0.85
	var m_cuff := StandardMaterial3D.new()
	m_cuff.albedo_color = Color(0.40, 0.46, 0.54)
	m_cuff.roughness = 0.88
	var m_metal := StandardMaterial3D.new()
	m_metal.albedo_color = Color(0.33, 0.34, 0.38)
	m_metal.metallic = 0.30
	m_metal.roughness = 0.40
	var m_bezel := StandardMaterial3D.new()
	m_bezel.albedo_color = Color(0.72, 0.70, 0.64)
	m_bezel.metallic = 0.75
	m_bezel.roughness = 0.22
	var m_lens := StandardMaterial3D.new()
	m_lens.albedo_color = Color(1.0, 0.96, 0.86)
	m_lens.emission_enabled = true
	m_lens.emission = Color(1.0, 0.94, 0.78)
	m_lens.emission_energy_multiplier = 5.0
	torch_lens_mat = m_lens

	var elbow := Vector3(0.26, -0.55, 0.04)
	var wrist := Vector3(0.135, -0.31, -0.245)
	var fist := Vector3(0.078, -0.215, -0.425)
	_limb(elbow, wrist, 0.052, m_skin, arm)
	_limb(elbow, elbow.lerp(wrist, 0.55), 0.078, m_sleeve, arm)
	var cuff := MeshInstance3D.new()
	var ccm := CylinderMesh.new()
	ccm.top_radius = 0.074
	ccm.bottom_radius = 0.070
	ccm.height = 0.055
	ccm.radial_segments = 14
	cuff.mesh = ccm
	cuff.material_override = m_cuff
	cuff.transform = Transform3D(Basis(Quaternion(Vector3.UP, (wrist - elbow).normalized())), elbow.lerp(wrist, 0.55))
	cuff.layers = 2
	cuff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arm.add_child(cuff)

	# fist
	var palm := MeshInstance3D.new()
	var pm := SphereMesh.new()
	pm.radius = 0.058
	pm.height = 0.116
	palm.mesh = pm
	palm.material_override = m_skin
	palm.position = fist
	palm.layers = 2
	palm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arm.add_child(palm)

	# torch, held across the fist and pointing forward
	var d := Vector3(-0.17, 0.13, -0.97).normalized()
	var up := Vector3(0.0, 1.0, 0.0)
	var side := d.cross(up).normalized()
	var tbasis := Basis(Quaternion(Vector3.UP, d))
	var body := MeshInstance3D.new()
	var tcm := CylinderMesh.new()
	tcm.top_radius = 0.042
	tcm.bottom_radius = 0.046
	tcm.height = 0.26
	tcm.radial_segments = 14
	body.mesh = tcm
	body.material_override = m_metal
	body.transform = Transform3D(tbasis, fist + d * 0.095)
	body.layers = 2
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arm.add_child(body)
	var bez := MeshInstance3D.new()
	var bcm := CylinderMesh.new()
	bcm.top_radius = 0.043
	bcm.bottom_radius = 0.040
	bcm.height = 0.055
	bcm.radial_segments = 14
	bez.mesh = bcm
	bez.material_override = m_bezel
	bez.transform = Transform3D(tbasis, fist + d * 0.222)
	bez.layers = 2
	bez.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arm.add_child(bez)
	var lens := MeshInstance3D.new()
	var lcm := CylinderMesh.new()
	lcm.top_radius = 0.036
	lcm.bottom_radius = 0.036
	lcm.height = 0.012
	lcm.radial_segments = 14
	lens.mesh = lcm
	lens.material_override = m_lens
	lens.transform = Transform3D(tbasis, fist + d * 0.250)
	lens.layers = 2
	lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arm.add_child(lens)

	# fingers wrapped over the barrel, thumb hooked under it
	for i in 4:
		var off := -0.026 + float(i) * 0.022
		var a := fist + d * (off + 0.04) + side * 0.058 + up * 0.014
		var b := fist + d * (off + 0.04) - side * 0.028 - up * 0.030
		var fg := _limb(a, b, 0.017, m_skin, arm)
		fg.name = "Finger%d" % i
	var thumb := _limb(fist + d * 0.055 - side * 0.030 - up * 0.030, fist + d * 0.095 + side * 0.030 - up * 0.006, 0.019, m_skin, arm)
	thumb.name = "Thumb"

	# torch lights: hand fill + warm spill into the room
	var glow := OmniLight3D.new()
	glow.position = fist + d * 0.30
	glow.light_color = Color(1.0, 0.88, 0.70)
	glow.light_energy = 1.0
	glow.omni_range = 1.1
	glow.light_cull_mask = 2
	glow.shadow_enabled = false
	arm.add_child(glow)
	var spill := OmniLight3D.new()
	spill.position = fist + d * 0.34
	spill.light_color = Color(1.0, 0.86, 0.66)
	spill.light_energy = 1.2
	spill.omni_range = 2.4
	spill.light_cull_mask = 1
	spill.shadow_enabled = false
	arm.add_child(spill)
	torch_spill = spill
	var fill := OmniLight3D.new()
	fill.position = Vector3(0.34, -0.02, -0.30)
	fill.light_color = Color(1.0, 0.93, 0.86)
	fill.light_energy = 0.55
	fill.omni_range = 1.8
	fill.light_cull_mask = 2
	fill.shadow_enabled = false
	arm.add_child(fill)


func _build_furniture() -> void:
	# room-by-room furniture so the house reads as lived in, not a corridor.
	var m_soft := StandardMaterial3D.new()
	m_soft.albedo_color = Color(0.16, 0.33, 0.34)
	m_soft.roughness = 0.92
	var m_soft2 := StandardMaterial3D.new()
	m_soft2.albedo_color = Color(0.20, 0.24, 0.28)
	m_soft2.roughness = 0.94
	var m_white := StandardMaterial3D.new()
	m_white.albedo_color = Color(0.74, 0.74, 0.72)
	m_white.roughness = 0.55
	var m_rug := StandardMaterial3D.new()
	m_rug.albedo_color = Color(0.44, 0.12, 0.13)
	m_rug.roughness = 0.95
	var m_screen := StandardMaterial3D.new()
	m_screen.albedo_color = Color(0.05, 0.05, 0.06)
	m_screen.roughness = 0.25
	var m_photo := StandardMaterial3D.new()
	m_photo.albedo_color = Color(0.30, 0.33, 0.30)
	m_photo.roughness = 0.95
	var m_glass := StandardMaterial3D.new()
	m_glass.albedo_color = Color(0.10, 0.11, 0.13)
	m_glass.roughness = 0.15
	m_glass.metallic = 0.4

	# ---- kitchen, north centre room (x -3..3, z -10..-5.5)
	_hsolid(Vector3(3.2, 0.90, 0.62), Vector3(-1.0, 0.45, -9.55), mat_wood, self)
	_hsolid(Vector3(0.62, 0.10, 0.66), Vector3(-1.0, 0.95, -9.55), m_white, self)
	_hsolid(Vector3(0.90, 1.85, 0.72), Vector3(3.20, 0.92, -9.55), m_white, self)
	_hsolid(Vector3(0.86, 0.06, 0.70), Vector3(2.10, 1.05, -9.55), m_glass, self)
	_hsolid(Vector3(1.30, 0.72, 0.86), Vector3(-1.30, 0.36, -7.10), mat_wood, self)
	for cz in [-6.35, -7.85]:
		for cx in [-2.05, -0.55]:
			_hsolid(Vector3(0.40, 0.46, 0.40), Vector3(cx, 0.23, cz), mat_wood, self)
	_hsolid(Vector3(0.40, 0.10, 0.40), Vector3(-1.30, 0.90, -7.10), m_white, self)
	var klamp := OmniLight3D.new()
	klamp.position = Vector3(-1.3, 2.45, -7.6)
	klamp.light_color = Color(1.0, 0.84, 0.62)
	klamp.light_energy = 0.55
	klamp.omni_range = 6.0
	add_child(klamp)
	_hbox(Vector3(0.26, 0.10, 0.26), Vector3(-1.3, 2.72, -7.6), m_white, self)

	# ---- living room, east wing (x 3..13, z 3.5..10)
	_hsolid(Vector3(3.2, 0.02, 2.4), Vector3(11.2, 0.014, 7.0), m_rug, self)
	_hsolid(Vector3(2.4, 0.42, 0.95), Vector3(11.2, 0.21, 9.10), m_soft, self)
	_hsolid(Vector3(2.4, 0.62, 0.22), Vector3(11.2, 0.62, 9.52), m_soft, self)
	for ax in [5.95, 8.45]:
		_hsolid(Vector3(0.24, 0.58, 0.95), Vector3(ax, 0.29, 9.10), m_soft, self)
	_hsolid(Vector3(1.35, 0.36, 0.70), Vector3(11.2, 0.18, 6.55), mat_wood, self)
	_hsolid(Vector3(1.9, 0.50, 0.44), Vector3(11.2, 0.25, 5.00), mat_dark, self)
	_hsolid(Vector3(1.35, 0.78, 0.07), Vector3(11.2, 1.00, 5.06), m_screen, self)
	_hsolid(Vector3(1.45, 0.86, 0.05), Vector3(11.2, 1.00, 5.02), mat_dark, self)
	# framed photos on the south wall
	for px in [4.6, 5.6, 9.6, 10.6]:
		_hsolid(Vector3(0.42, 0.54, 0.05), Vector3(px, 1.72, 9.86), mat_trim, self)
		_hsolid(Vector3(0.32, 0.44, 0.03), Vector3(px, 1.72, 9.90), m_photo, self)
	# floor lamp
	_hsolid(Vector3(0.10, 1.55, 0.10), Vector3(12.3, 0.78, 9.2), mat_dark, self)
	_hsolid(Vector3(0.40, 0.30, 0.40), Vector3(12.3, 1.70, 9.2), m_white, self)
	# ---- wall decor so every room reads at a glance
	_hbox(Vector3(0.06, 0.54, 0.54), Vector3(-1.3, 1.95, -9.97), mat_gold, self)
	_hbox(Vector3(0.06, 0.46, 0.46), Vector3(-1.3, 1.95, -9.93), m_white, self)
	_hbox(Vector3(0.60, 0.80, 0.05), Vector3(6.0, 1.75, -9.93), mat_gold, self)
	_hbox(Vector3(0.48, 0.66, 0.03), Vector3(6.0, 1.75, -9.90), m_screen, self)
	_hbox(Vector3(0.05, 0.62, 0.90), Vector3(3.06, 1.70, 1.0), mat_gold, self)
	_hbox(Vector3(0.03, 0.50, 0.76), Vector3(3.10, 1.70, 1.0), m_white, self)
	_hbox(Vector3(0.34, 0.05, 0.90), Vector3(-9.42, 1.25, 2.60), mat_wood, self)
	_hbox(Vector3(0.34, 0.05, 0.30), Vector3(-9.42, 1.25, 3.30), mat_wood, self)

	# ---- bedroom, south-west room (x -13..-9.4, z 4..10)
	_hsolid(Vector3(1.75, 0.42, 2.05), Vector3(-11.3, 0.21, 8.10), mat_wood, self)
	_hsolid(Vector3(1.65, 0.22, 1.95), Vector3(-11.3, 0.52, 8.10), m_white, self)
	_hsolid(Vector3(0.42, 0.12, 0.62), Vector3(-11.3, 0.68, 7.35), m_white, self)
	_hsolid(Vector3(0.50, 0.48, 0.44), Vector3(-12.35, 0.24, 7.10), mat_wood, self)
	_hsolid(Vector3(0.26, 0.30, 0.26), Vector3(-12.35, 0.62, 7.10), m_white, self)
	_hsolid(Vector3(1.30, 2.05, 0.58), Vector3(-12.30, 1.02, 9.35), mat_wood, self)
	_hsolid(Vector3(0.58, 1.80, 0.05), Vector3(-12.30, 1.05, 9.08), mat_dark, self)
	_hsolid(Vector3(2.0, 0.02, 1.5), Vector3(-11.0, 0.012, 8.2), m_rug, self)

	# ---- bathroom, west room (x -13..-9, z 0..4)
	_hsolid(Vector3(1.55, 0.52, 0.80), Vector3(-11.9, 0.26, 1.05), m_white, self)
	_hsolid(Vector3(0.60, 0.34, 0.44), Vector3(-9.55, 0.62, 3.45), m_white, self)
	_hsolid(Vector3(0.52, 0.42, 0.60), Vector3(-12.45, 0.21, 3.45), m_white, self)
	_hsolid(Vector3(0.80, 1.30, 0.06), Vector3(-11.9, 1.10, 0.62), m_glass, self)


	# warm ceiling lights so every room reads without the torch
	var room_lights := [
		[Vector3(-0.1, 3.30, 7.0), 0.75, 8.0],
		[Vector3(0.0, 3.30, 0.5), 0.70, 8.0],
		[Vector3(-1.3, 3.30, -7.6), 0.80, 8.0],
		[Vector3(11.4, 3.30, 8.0), 0.85, 9.0],
		[Vector3(-11.3, 3.30, 7.5), 0.80, 8.0],
		[Vector3(-11.6, 3.30, 1.8), 0.70, 7.0],
		[Vector3(6.0, 3.30, -6.5), 0.70, 9.0],
		[Vector3(5.5, 3.30, 1.0), 0.65, 7.0],
		[Vector3(-6.2, 3.30, 2.0), 0.65, 7.0],
		[Vector3(11.0, 3.30, -6.0), 0.60, 7.0]
	]
	for rl in room_lights:
		var rp: Vector3 = rl[0]
		var l := OmniLight3D.new()
		l.position = _hp(rp)
		l.light_color = Color(1.0, 0.86, 0.66)
		l.light_energy = float(rl[1]) * 4.5
		l.omni_range = float(rl[2]) * 1.9
		var lf := OmniLight3D.new()
		lf.position = l.position + Vector3(1.6, -2.3, 1.2)
		lf.light_color = Color(1.0, 0.84, 0.64)
		lf.light_energy = 1.5
		lf.omni_range = 9.0
		lf.shadow_enabled = false
		add_child(lf)
		l.omni_range = float(rl[2])
		l.shadow_enabled = false
		add_child(l)
		_hsolid(Vector3(0.24, 0.09, 0.24), rp + Vector3(0.0, 0.16, 0.0), m_white, self)

	# ---- hallway console by the front door
	_hsolid(Vector3(1.10, 0.78, 0.34), Vector3(1.60, 0.39, 9.70), mat_wood, self)
	_hsolid(Vector3(0.30, 0.42, 0.26), Vector3(1.60, 0.95, 9.70), mat_gold, self)

	# ---- west middle room (x -9..-3, z 0..4)
	_hsolid(Vector3(1.9, 0.40, 0.85), Vector3(-6.2, 0.20, 3.45), m_soft2, self)
	_hsolid(Vector3(1.9, 0.55, 0.20), Vector3(-6.2, 0.58, 3.85), m_soft2, self)
	_hsolid(Vector3(1.0, 0.32, 0.55), Vector3(-6.2, 0.16, 2.35), mat_wood, self)
	_hsolid(Vector3(1.2, 2.10, 0.40), Vector3(-8.45, 1.05, 1.60), mat_wood, self)

	# ---- east middle room (x 3..8.6, z -3..3.5)
	_hsolid(Vector3(1.5, 0.78, 0.90), Vector3(5.0, 0.39, 1.90), mat_wood, self)
	for cx in [4.4, 5.6]:
		_hsolid(Vector3(0.42, 0.46, 0.42), Vector3(cx, 0.23, 2.70), mat_wood, self)
	_hsolid(Vector3(0.90, 1.85, 0.50), Vector3(7.1, 0.92, 3.10), mat_dark, self)

	# ---- east north store room (x 3..13, z -10..-3)
	_hsolid(Vector3(2.2, 1.20, 0.60), Vector3(6.0, 0.60, -9.55), mat_wood, self)
	_hsolid(Vector3(0.70, 1.60, 0.60), Vector3(9.4, 0.80, -8.60), mat_dark, self)
	_hsolid(Vector3(1.10, 0.60, 0.80), Vector3(11.0, 0.30, -4.60), mat_wood, self)

func _build_woman() -> void:
	woman = OldWoman.new()
	woman.position = _hp(Vector3(-0.6, 0.0, 2.6))
	woman.target = player
	woman.collision_layer = 4
	woman.collision_mask = 1
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.45
	cs.shape = cap
	cs.position = Vector3(0, 0.72, 0)
	woman.add_child(cs)
	_build_woman_model(woman)

	var eye := SpotLight3D.new()
	eye.light_color = Color(1.0, 0.22, 0.18)
	eye.light_energy = 0.55
	eye.spot_range = 3.5
	eye.spot_angle = 38.0
	eye.position = Vector3(0, 1.45, -0.16)
	woman.add_child(eye)

	woman.patrol = [
		Vector3(1.0, 0, -4.8), Vector3(6.2, 0, -5.0), Vector3(10.5, 0, -6.5),
		Vector3(10.5, 0, -1.5), Vector3(6.4, 0, 5.0), Vector3(10.5, 0, 7.0),
		Vector3(1.0, 0, 7.5), Vector3(-6.6, 0, 4.2), Vector3(-10.5, 0, 7.0),
		Vector3(-10.5, 0, -7.0), Vector3(-6.2, 0, -4.6), Vector3(0.0, 0, -7.5),
		Vector3(-1.0, 0, 2.0)
	]
	woman.caught.connect(_on_caught)
	add_child(woman)

func _lathe(profile: Array, segs: int, fold_amp: float, fold_freq: float, hem_jag: float, seed_i: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var rings := profile.size()
	var hem: Array[float] = []
	for i in segs:
		hem.append(rng.randf_range(-hem_jag, hem_jag * 0.35))
	var pts: Array = []
	for r in rings:
		var row: Array[Vector3] = []
		for i in segs:
			var a := TAU * float(i) / float(segs)
			var rad: float = float(profile[r][0]) + fold_amp * sin(a * fold_freq + float(r) * 0.4)
			var y: float = float(profile[r][1])
			if r == rings - 1:
				y += hem[i]
			row.append(Vector3(cos(a) * rad, y, sin(a) * rad))
		pts.append(row)
	for r in rings - 1:
		for i in segs:
			var j := (i + 1) % segs
			var a: Vector3 = pts[r][i]
			var b: Vector3 = pts[r][j]
			var c: Vector3 = pts[r + 1][j]
			var d: Vector3 = pts[r + 1][i]
			st.add_vertex(a)
			st.add_vertex(b)
			st.add_vertex(c)
			st.add_vertex(a)
			st.add_vertex(c)
			st.add_vertex(d)
	st.generate_normals()
	return st.commit()

func _wall_tex(base: Color, stains: float) -> ImageTexture:
	var n := 256
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 31337
	for y in n:
		for x in n:
			var v := 0.92 + rng.randf_range(-0.06, 0.06)
			# vertical grime streaks
			if rng.randf() < 0.03:
				v -= stains * 0.5
			var d := sqrt(pow(float(x) - n * 0.5, 2) + pow(float(y) - n * 0.5, 2)) / (n * 0.7)
			v -= d * stains * 0.35
			v = clampf(v, 0.0, 1.0)
			img.set_pixel(x, y, Color(base.r * v, base.g * v, base.b * v))
	return ImageTexture.create_from_image(img)

func _floor_tex() -> ImageTexture:
	var n := 256
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for y in n:
		var plank := int(y / 16.0)
		var shade := 0.85 + rng.randf_range(-0.12, 0.12)
		for x in n:
			var v := shade + rng.randf_range(-0.05, 0.05)
			if y % 16 == 0:
				v -= 0.35
			if (x + plank * 37) % 64 == 0:
				v -= 0.25
			v = clampf(v, 0.0, 1.0)
			img.set_pixel(x, y, Color(0.36 * v, 0.26 * v, 0.18 * v))
	return ImageTexture.create_from_image(img)

func _glint_tex() -> ImageTexture:
	var n := 32
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var dx := (float(x) - n * 0.5) / (n * 0.5)
			var dy := (float(y) - n * 0.5) / (n * 0.5)
			var d := sqrt(dx * dx + dy * dy)
			var a := clampf(1.0 - d, 0.0, 1.0)
			a = a * a
			var streak := clampf(1.0 - absf(dx) * 6.0, 0.0, 1.0) * clampf(1.0 - absf(dy), 0.0, 1.0)
			a = clampf(a + streak * 0.7, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 0.95, 0.75, a))
	return ImageTexture.create_from_image(img)

func _hair_tex() -> ImageTexture:
	var w := 96
	var h := 160
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 555
	# mostly transparent, with thin opaque strands
	var strand := []
	for x in w:
		strand.append(1.0 if rng.randf() < 0.42 else 0.0)
	for x in w:
		var a: float = strand[x]
		if a <= 0.0:
			for y in h:
				img.set_pixel(x, y, Color(1, 1, 1, 0))
			continue
		var end_y := int(h * rng.randf_range(0.55, 1.0))
		for y in h:
			var al := 0.95
			if y < 6:
				al *= float(y) / 6.0
			if y > end_y:
				al = 0.0
			var c := 0.88 + rng.randf_range(-0.06, 0.06)
			img.set_pixel(x, y, Color(c, c, c * 0.99, al))
	return ImageTexture.create_from_image(img)

func _skin_tex() -> ImageTexture:
	var img := Image.create(128, 128, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for y in 128:
		for x in 128:
			var base := 0.72 + 0.10 * sin(float(x) * 0.21 + float(y) * 0.13)
			base += rng.randf_range(-0.05, 0.05)
			# age spots and blotches
			if rng.randf() < 0.012:
				base -= 0.22
			# fine wrinkle lines
			if (y % 7) == 0 and rng.randf() < 0.35:
				base -= 0.10
			base = clampf(base, 0.0, 1.0)
			img.set_pixel(x, y, Color(base, base * 0.93, base * 0.86))
	return ImageTexture.create_from_image(img)

func _build_woman_body_primitives(w: Node3D) -> void:
	var m_dress := StandardMaterial3D.new()
	m_dress.albedo_color = Color(0.19, 0.15, 0.15)
	m_dress.roughness = 1.0
	m_dress.emission_enabled = true
	m_dress.emission = Color(0.14, 0.07, 0.07)
	m_dress.emission_energy_multiplier = 0.35
	m_dress.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m_shawl := StandardMaterial3D.new()
	m_shawl.albedo_color = Color(0.18, 0.15, 0.16)
	m_shawl.roughness = 1.0
	var m_skin := StandardMaterial3D.new()
	m_skin.albedo_color = Color(0.55, 0.49, 0.43)
	m_skin.albedo_texture = _skin_tex()
	m_skin.roughness = 0.75
	m_skin.emission_enabled = true
	m_skin.emission = Color(0.22, 0.18, 0.16)
	m_skin.emission_energy_multiplier = 0.14
	var m_hair := StandardMaterial3D.new()
	m_hair.albedo_color = Color(0.16, 0.15, 0.15)
	m_hair.roughness = 1.0
	m_hair.emission_enabled = true
	m_hair.emission = Color(0.10, 0.09, 0.09)
	m_hair.emission_energy_multiplier = 0.05
	var m_dark := StandardMaterial3D.new()
	m_dark.albedo_color = Color(0.06, 0.05, 0.05)
	m_dark.roughness = 1.0
	var m_eye_white := StandardMaterial3D.new()
	m_eye_white.albedo_color = Color(0.85, 0.82, 0.76)
	m_eye_white.roughness = 0.3
	var m_iris := StandardMaterial3D.new()
	m_iris.albedo_color = Color(0.35, 0.30, 0.22)
	m_iris.roughness = 0.25
	m_iris.emission_enabled = true
	m_iris.emission = Color(0.9, 0.8, 0.45)
	m_iris.emission_energy_multiplier = 0.9
	var m_wood_dark := StandardMaterial3D.new()
	m_wood_dark.albedo_color = Color(0.24, 0.17, 0.11)
	m_wood_dark.roughness = 0.9
	var m_lip := StandardMaterial3D.new()
	m_lip.albedo_color = Color(0.26, 0.18, 0.18)
	m_lip.roughness = 0.7

	# --- dress: folded lathe with a torn hem
	var dress := MeshInstance3D.new()
	dress.mesh = _lathe([[0.185, 1.30], [0.200, 1.10], [0.235, 0.82], [0.255, 0.48], [0.300, 0.16], [0.310, 0.02]], 26, 0.014, 7.0, 0.10, 991)
	dress.material_override = m_dress
	w.add_child(dress)

	# --- hunched upper body
	var upper := Node3D.new()
	upper.position = Vector3(0, 1.26, 0)
	upper.rotation = Vector3(deg_to_rad(26.0), 0, deg_to_rad(5.0))
	w.add_child(upper)

	var torso := MeshInstance3D.new()
	torso.mesh = _lathe([[0.23, 0.0], [0.22, 0.18], [0.19, 0.36], [0.14, 0.52]], 18, 0.012, 5.0, 0.0, 13)
	torso.material_override = m_dress
	upper.add_child(torso)

	# shawl over the shoulders
	var shawl := MeshInstance3D.new()
	shawl.mesh = _lathe([[0.165, 0.02], [0.180, 0.14], [0.150, 0.25], [0.100, 0.32]], 18, 0.009, 6.0, 0.03, 21)
	shawl.material_override = m_shawl
	upper.add_child(shawl)

	# --- head
	var head := Node3D.new()
	head.position = Vector3(0, 0.60, -0.13)
	head.rotation = Vector3(deg_to_rad(-12.0), 0, deg_to_rad(-5.0))
	upper.add_child(head)

	var skull := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.132
	sm.height = 0.285
	sm.radial_segments = 20
	sm.rings = 12
	skull.mesh = sm
	skull.material_override = m_skin
	skull.scale = Vector3(1.0, 1.1, 0.95)
	head.add_child(skull)

	# jaw + chin
	var jaw := MeshInstance3D.new()
	var jm := BoxMesh.new()
	jm.size = Vector3(0.135, 0.09, 0.12)
	jaw.mesh = jm
	jaw.material_override = m_skin
	jaw.position = Vector3(0, -0.085, -0.015)
	jaw.scale = Vector3(1.0, 1.0, 0.95)
	head.add_child(jaw)
	var chin := MeshInstance3D.new()
	var cm2 := SphereMesh.new()
	cm2.radius = 0.045
	cm2.height = 0.09
	cm2.radial_segments = 10
	cm2.rings = 6
	chin.mesh = cm2
	chin.material_override = m_skin
	chin.position = Vector3(0, -0.115, -0.07)
	head.add_child(chin)

	# brow ridge
	var brow := MeshInstance3D.new()
	var brm := BoxMesh.new()
	brm.size = Vector3(0.15, 0.022, 0.05)
	brow.mesh = brm
	brow.material_override = m_skin
	brow.position = Vector3(0, 0.045, -0.105)
	brow.rotation = Vector3(deg_to_rad(-12.0), 0, 0)
	head.add_child(brow)

	# cheekbones
	for sx in [-1.0, 1.0]:
		var cheek := MeshInstance3D.new()
		var ckm := SphereMesh.new()
		ckm.radius = 0.038
		ckm.height = 0.07
		ckm.radial_segments = 10
		ckm.rings = 6
		cheek.mesh = ckm
		cheek.material_override = m_skin
		cheek.position = Vector3(0.062 * sx, -0.02, -0.09)
		cheek.scale = Vector3(1.0, 0.8, 0.7)
		head.add_child(cheek)

	# eye sockets, eyeballs, lids
	for sx in [-1.0, 1.0]:
		var socket := MeshInstance3D.new()
		var so := SphereMesh.new()
		so.radius = 0.042
		so.height = 0.055
		so.radial_segments = 10
		so.rings = 6
		socket.mesh = so
		socket.material_override = m_dark
		socket.position = Vector3(0.048 * sx, 0.012, -0.098)
		socket.scale = Vector3(1.0, 0.8, 0.55)
		head.add_child(socket)

		var ball := MeshInstance3D.new()
		var bm2 := SphereMesh.new()
		bm2.radius = 0.026
		bm2.height = 0.052
		bm2.radial_segments = 12
		bm2.rings = 8
		ball.mesh = bm2
		ball.material_override = m_eye_white
		ball.position = Vector3(0.048 * sx, 0.014, -0.104)
		head.add_child(ball)

		var iris := MeshInstance3D.new()
		var ir := SphereMesh.new()
		ir.radius = 0.0135
		ir.height = 0.027
		ir.radial_segments = 10
		ir.rings = 6
		iris.mesh = ir
		iris.material_override = m_iris
		iris.position = Vector3(0.048 * sx, 0.014, -0.126)
		head.add_child(iris)

		var pupil := MeshInstance3D.new()
		var pu := SphereMesh.new()
		pu.radius = 0.006
		pu.height = 0.012
		pu.radial_segments = 8
		pu.rings = 5
		pupil.mesh = pu
		pupil.material_override = m_dark
		pupil.position = Vector3(0.048 * sx, 0.014, -0.135)
		head.add_child(pupil)

		var lid := MeshInstance3D.new()
		var lm := BoxMesh.new()
		lm.size = Vector3(0.055, 0.012, 0.03)
		lid.mesh = lm
		lid.material_override = m_skin
		lid.position = Vector3(0.048 * sx, 0.036, -0.115)
		lid.rotation = Vector3(deg_to_rad(-18.0), 0, deg_to_rad(4.0 * sx))
		head.add_child(lid)

	# nose
	var nose := MeshInstance3D.new()
	var nm := CylinderMesh.new()
	nm.top_radius = 0.010
	nm.bottom_radius = 0.024
	nm.height = 0.085
	nm.radial_segments = 8
	nose.mesh = nm
	nose.material_override = m_skin
	nose.position = Vector3(0, -0.012, -0.115)
	nose.rotation = Vector3(deg_to_rad(100.0), 0, 0)
	head.add_child(nose)
	var nostril := MeshInstance3D.new()
	var nsm := SphereMesh.new()
	nsm.radius = 0.02
	nsm.height = 0.03
	nsm.radial_segments = 8
	nsm.rings = 5
	nostril.mesh = nsm
	nostril.material_override = m_skin
	nostril.position = Vector3(0, -0.05, -0.125)
	head.add_child(nostril)

	# thin lips
	var up_lip := MeshInstance3D.new()
	var ulm := BoxMesh.new()
	ulm.size = Vector3(0.062, 0.010, 0.018)
	up_lip.mesh = ulm
	up_lip.material_override = m_lip
	up_lip.position = Vector3(0, -0.072, -0.112)
	head.add_child(up_lip)
	var lo_lip := MeshInstance3D.new()
	var llm := BoxMesh.new()
	llm.size = Vector3(0.052, 0.012, 0.018)
	lo_lip.mesh = llm
	lo_lip.material_override = m_lip
	lo_lip.position = Vector3(0, -0.086, -0.110)
	head.add_child(lo_lip)

	# --- long white hair: alpha-cut strand cards (reads as hair, not spikes)
	var hair_tex := _hair_tex()
	var m_haircard := StandardMaterial3D.new()
	m_haircard.albedo_texture = hair_tex
	m_haircard.albedo_color = Color(0.17, 0.16, 0.16)
	m_haircard.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m_haircard.alpha_scissor_threshold = 0.45
	m_haircard.cull_mode = BaseMaterial3D.CULL_DISABLED
	m_haircard.roughness = 1.0
	m_haircard.emission_enabled = true
	m_haircard.emission = Color(0.10, 0.09, 0.09)
	m_haircard.emission_energy_multiplier = 0.04

	var card := QuadMesh.new()
	card.size = Vector2(0.11, 0.50)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = card
	mm.instance_count = 46
	var rng := RandomNumberGenerator.new()
	rng.seed = 2027
	for i in 46:
		var a := rng.randf_range(0.0, TAU)
		if sin(a) < -0.30:
			a = PI - a
		var rr := rng.randf_range(0.105, 0.145)
		var ln := rng.randf_range(0.80, 1.25)
		var y0 := rng.randf_range(0.03, 0.09)
		var pos := Vector3(cos(a) * rr, y0 - 0.21 * ln, sin(a) * rr * 0.95 + 0.055)
		var basis := Basis(Vector3.UP, -a)
		basis = basis.rotated(Vector3.RIGHT, rng.randf_range(-0.35, 0.35))
		basis = basis.rotated(Vector3.FORWARD, rng.randf_range(-0.25, 0.25))
		basis = basis.scaled(Vector3(rng.randf_range(0.85, 1.3), ln, 1.0))
		mm.set_instance_transform(i, Transform3D(basis, pos))
	var hair := MultiMeshInstance3D.new()
	hair.multimesh = mm
	hair.material_override = m_haircard
	head.add_child(hair)

	# a few loose strands falling over the face
	for i in 4:
		var face_card := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.075, rng.randf_range(0.26, 0.40))
		face_card.mesh = q
		face_card.material_override = m_haircard
		face_card.position = Vector3(rng.randf_range(-0.10, 0.10), 0.02 - rng.randf_range(0.12, 0.20), -0.115)
		face_card.rotation = Vector3(rng.randf_range(-0.15, 0.15), rng.randf_range(-0.3, 0.3), rng.randf_range(-0.12, 0.12))
		head.add_child(face_card)

	# --- arms with sleeves and bony hands
	for sx in [-1.0, 1.0]:
		var sleeve_m := MeshInstance3D.new()
		var scm2 := CylinderMesh.new()
		scm2.top_radius = 0.045
		scm2.bottom_radius = 0.038
		scm2.height = 0.34
		scm2.radial_segments = 8
		sleeve_m.mesh = scm2
		sleeve_m.material_override = m_dress
		sleeve_m.position = Vector3(0.275 * sx, 0.01, -0.02)
		sleeve_m.rotation = Vector3(deg_to_rad(-20.0), 0, deg_to_rad(6.0 * sx))
		upper.add_child(sleeve_m)

		var arm := MeshInstance3D.new()
		var acm := CylinderMesh.new()
		acm.top_radius = 0.030
		acm.bottom_radius = 0.022
		acm.height = 0.34
		acm.radial_segments = 8
		arm.mesh = acm
		arm.material_override = m_skin
		arm.position = Vector3(0.315 * sx, -0.26, -0.10)
		arm.rotation = Vector3(deg_to_rad(-26.0), 0, deg_to_rad(4.0 * sx))
		upper.add_child(arm)

		var hand_m := MeshInstance3D.new()
		var hm := BoxMesh.new()
		hm.size = Vector3(0.055, 0.09, 0.04)
		hand_m.mesh = hm
		hand_m.material_override = m_skin
		hand_m.position = Vector3(0.355 * sx, -0.45, -0.18)
		hand_m.rotation = Vector3(deg_to_rad(-16.0), 0, 0)
		upper.add_child(hand_m)
		for f in 4:
			var fing := MeshInstance3D.new()
			var fm := BoxMesh.new()
			fm.size = Vector3(0.013, 0.065, 0.013)
			fing.mesh = fm
			fing.material_override = m_skin
			fing.position = Vector3(0.355 * sx + (f - 1.5) * 0.015, -0.515, -0.208)
			fing.rotation = Vector3(deg_to_rad(-24.0), 0, 0)
			upper.add_child(fing)
		var thumb := MeshInstance3D.new()
		var tm := BoxMesh.new()
		tm.size = Vector3(0.015, 0.045, 0.015)
		thumb.mesh = tm
		thumb.material_override = m_skin
		thumb.position = Vector3(0.355 * sx - 0.030 * sx, -0.475, -0.175)
		thumb.rotation = Vector3(deg_to_rad(-30.0), 0, deg_to_rad(25.0 * sx))
		upper.add_child(thumb)

	# walking stick in her right hand
	var cane := MeshInstance3D.new()
	var cane_mesh := CylinderMesh.new()
	cane_mesh.top_radius = 0.011
	cane_mesh.bottom_radius = 0.014
	cane_mesh.height = 1.02
	cane_mesh.radial_segments = 8
	cane.mesh = cane_mesh
	cane.material_override = m_wood_dark
	cane.position = Vector3(-0.40, -0.95, -0.24)
	cane.rotation = Vector3(deg_to_rad(-6.0), 0, deg_to_rad(-4.0))
	upper.add_child(cane)
	var cane_head := MeshInstance3D.new()
	var chm := BoxMesh.new()
	chm.size = Vector3(0.055, 0.035, 0.035)
	cane_head.mesh = chm
	cane_head.material_override = m_wood_dark
	cane_head.position = Vector3(-0.405, -0.44, -0.235)
	cane_head.rotation = Vector3(0, 0, deg_to_rad(-8.0))
	upper.add_child(cane_head)

func _all_meshes(n: Node, out: Array) -> Array:
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		_all_meshes(c, out)
	return out

func _wrinkle_tex() -> ImageTexture:
	var n := 128
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var fx := float(x) / float(n)
			var fy := float(y) / float(n)
			var v := 0.5
			v += 0.20 * sin(fy * 150.0 + sin(fx * 34.0) * 2.0)
			v += 0.13 * sin(fx * 110.0 + cos(fy * 47.0) * 1.7)
			v += 0.06 * sin((fx + fy) * 210.0)
			img.set_pixel(x, y, Color(v, v, v, 1.0))
	img.bump_map_to_normal_map(3.0)
	return ImageTexture.create_from_image(img)

func _build_woman_model(w: Node3D) -> void:
	# stylised cartoon grandpa: strong colour blocking, white hair and beard
	# against dark clothes and tan skin so he reads at torch distance
	var m_skin := StandardMaterial3D.new()
	m_skin.albedo_color = Color(0.44, 0.30, 0.21)
	m_skin.roughness = 0.68
	var m_skin2 := StandardMaterial3D.new()
	m_skin2.albedo_color = Color(0.45, 0.29, 0.20)
	m_skin2.roughness = 0.68
	var m_shirt := StandardMaterial3D.new()
	m_shirt.albedo_color = Color(0.26, 0.33, 0.39)
	m_shirt.roughness = 0.82
	var m_vest := StandardMaterial3D.new()
	m_vest.albedo_color = Color(0.30, 0.18, 0.11)
	m_vest.roughness = 0.80
	var m_trous := StandardMaterial3D.new()
	m_trous.albedo_color = Color(0.25, 0.23, 0.27)
	m_trous.roughness = 0.84
	var m_shoe := StandardMaterial3D.new()
	m_shoe.albedo_color = Color(0.10, 0.09, 0.09)
	m_shoe.roughness = 0.55
	var m_white := StandardMaterial3D.new()
	m_white.albedo_color = Color(0.40, 0.40, 0.39)
	m_white.roughness = 0.90
	var m_cane := StandardMaterial3D.new()
	m_cane.albedo_color = Color(0.40, 0.25, 0.13)
	m_cane.roughness = 0.65
	var m_eye := StandardMaterial3D.new()
	m_eye.albedo_color = Color(0.97, 0.97, 0.96)
	m_eye.roughness = 0.35
	m_eye.emission_enabled = true
	m_eye.emission = Color(1.0, 1.0, 0.98)
	m_eye.emission_energy_multiplier = 0.45
	var m_pupil := StandardMaterial3D.new()
	m_pupil.albedo_color = Color(0.04, 0.04, 0.05)
	m_pupil.roughness = 0.20
	var m_rim := StandardMaterial3D.new()
	m_rim.albedo_color = Color(0.13, 0.12, 0.13)
	m_rim.metallic = 0.55
	m_rim.roughness = 0.35

	var root := Node3D.new()
	root.name = "Grandpa"
	root.scale = Vector3(1.06, 1.18, 1.06)
	w.add_child(root)
	gp_root = root

	# legs, short and slightly bowed
	gp_leg_l = Node3D.new()
	gp_leg_l.position = Vector3(-0.115, 0.68, 0)
	root.add_child(gp_leg_l)
	gp_leg_r = Node3D.new()
	gp_leg_r.position = Vector3(0.115, 0.68, 0)
	root.add_child(gp_leg_r)
	for lg in [gp_leg_l, gp_leg_r]:
		var leg := MeshInstance3D.new()
		var lc := CapsuleMesh.new()
		lc.radius = 0.088
		lc.height = 0.58
		leg.mesh = lc
		leg.material_override = m_trous
		leg.position = Vector3(0, -0.26, 0)
		lg.add_child(leg)
		var shoe := MeshInstance3D.new()
		var sb := BoxMesh.new()
		sb.size = Vector3(0.15, 0.10, 0.26)
		shoe.mesh = sb
		shoe.material_override = m_shoe
		shoe.position = Vector3(0, -0.58, -0.05)
		lg.add_child(shoe)

	# torso, hunched forward over the cane
	var body := Node3D.new()
	body.position = Vector3(0, 0.70, 0)
	body.rotation.x = deg_to_rad(-21.0)
	root.add_child(body)
	gp_body = body
	var belly := MeshInstance3D.new()
	var bm := CapsuleMesh.new()
	bm.radius = 0.150
	bm.height = 0.54
	belly.mesh = bm
	belly.material_override = m_vest
	belly.position = Vector3(0, 0.19, 0)
	body.add_child(belly)
	var shirt := MeshInstance3D.new()
	var shm := CapsuleMesh.new()
	shm.radius = 0.120
	shm.height = 0.28
	shirt.mesh = shm
	shirt.material_override = m_shirt
	shirt.position = Vector3(0, 0.34, -0.015)
	body.add_child(shirt)
	# vest front opening so the shirt reads through

	# arms
	gp_arm_l = Node3D.new()
	gp_arm_l.position = Vector3(-0.225, 0.38, 0)
	body.add_child(gp_arm_l)
	gp_arm_r = Node3D.new()
	gp_arm_r.position = Vector3(0.225, 0.38, 0)
	body.add_child(gp_arm_r)
	for ar in [gp_arm_l, gp_arm_r]:
		var up := MeshInstance3D.new()
		var uc := CapsuleMesh.new()
		uc.radius = 0.066
		uc.height = 0.44
		up.mesh = uc
		up.material_override = m_shirt
		up.position = Vector3(0, -0.17, 0)
		ar.add_child(up)
		var hand := MeshInstance3D.new()
		var hm := SphereMesh.new()
		hm.radius = 0.062
		hm.height = 0.124
		hand.mesh = hm
		hand.material_override = m_skin2
		hand.position = Vector3(0, -0.40, 0)
		ar.add_child(hand)

	# head
	gp_head = Node3D.new()
	gp_head.position = Vector3(0, 0.50, -0.02)
	body.add_child(gp_head)
	var skull := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.170
	sm.height = 0.350
	skull.mesh = sm
	skull.material_override = m_skin
	gp_head.add_child(skull)
	# ears
	for ex in [-1.0, 1.0]:
		var ear := MeshInstance3D.new()
		var erm := SphereMesh.new()
		erm.radius = 0.034
		erm.height = 0.068
		ear.mesh = erm
		ear.material_override = m_skin2
		ear.position = Vector3(ex * 0.168, 0.010, 0.005)
		gp_head.add_child(ear)
	# hair: crown and back, leaving the face clear
	var hair := MeshInstance3D.new()
	var hm2 := SphereMesh.new()
	hm2.radius = 0.178
	hm2.height = 0.356
	hair.mesh = hm2
	hair.material_override = m_white
	hair.position = Vector3(0, 0.158, 0.010)
	hair.scale = Vector3(0.98, 0.30, 0.98)
	gp_head.add_child(hair)
	var nape := MeshInstance3D.new()
	var npm := SphereMesh.new()
	npm.radius = 0.172
	npm.height = 0.344
	nape.mesh = npm
	nape.material_override = m_white
	nape.position = Vector3(0, 0.010, 0.088)
	nape.scale = Vector3(0.95, 0.62, 0.55)
	gp_head.add_child(nape)
	# side tufts above the ears
	for ex in [-1.0, 1.0]:
		var tuft := MeshInstance3D.new()
		var tm := SphereMesh.new()
		tm.radius = 0.060
		tm.height = 0.120
		tuft.mesh = tm
		tuft.material_override = m_white
		tuft.position = Vector3(ex * 0.158, -0.020, 0.010)
		tuft.scale = Vector3(0.75, 1.10, 1.0)
		gp_head.add_child(tuft)
	# nose: big and rounded, low on the face
	var nose := MeshInstance3D.new()
	var nm := SphereMesh.new()
	nm.radius = 0.052
	nm.height = 0.104
	nose.mesh = nm
	nose.material_override = m_skin2
	nose.position = Vector3(0, -0.030, -0.188)
	nose.scale = Vector3(1.0, 0.95, 1.2)
	gp_head.add_child(nose)
	# beard: wide and long, breaking the outline of the head
	var beard := MeshInstance3D.new()
	var bdm := SphereMesh.new()
	bdm.radius = 0.128
	bdm.height = 0.256
	beard.mesh = bdm
	beard.material_override = m_white
	beard.position = Vector3(0, -0.262, -0.062)
	beard.scale = Vector3(1.45, 1.32, 0.92)
	gp_head.add_child(beard)
	# moustache: two swept lobes
	for ex in [-1.0, 1.0]:
		var moust := MeshInstance3D.new()
		var mm := SphereMesh.new()
		mm.radius = 0.050
		mm.height = 0.100
		moust.mesh = mm
		moust.material_override = m_white
		moust.position = Vector3(ex * 0.046, -0.086, -0.180)
		moust.scale = Vector3(1.15, 0.55, 0.70)
		moust.rotation.z = deg_to_rad(-16.0 * ex)
		gp_head.add_child(moust)
	# eyes, brows, glasses
	for ex in [-1.0, 1.0]:
		var ring := MeshInstance3D.new()
		var rg := TorusMesh.new()
		rg.inner_radius = 0.040
		rg.outer_radius = 0.052
		rg.rings = 12
		rg.ring_segments = 6
		ring.mesh = rg
		ring.material_override = m_pupil
		ring.position = Vector3(ex * 0.084, 0.024, -0.146)
		ring.rotation = Vector3(deg_to_rad(90.0), 0, 0)
		ring.scale = Vector3(1.0, 1.0, 0.85)
		gp_head.add_child(ring)

		var eye := MeshInstance3D.new()
		var em := SphereMesh.new()
		em.radius = 0.044
		em.height = 0.088
		eye.mesh = em
		eye.material_override = m_eye
		eye.position = Vector3(ex * 0.084, 0.024, -0.152)
		eye.scale = Vector3(1.0, 0.92, 0.82)
		gp_head.add_child(eye)
		var brow := MeshInstance3D.new()
		var brm := BoxMesh.new()
		brm.size = Vector3(0.086, 0.024, 0.024)
		brow.mesh = brm
		brow.material_override = m_white
		brow.position = Vector3(ex * 0.084, 0.092, -0.148)
		brow.rotation.z = deg_to_rad(-14.0 * ex)
		gp_head.add_child(brow)

	# cane: planted on the floor, hook just above the gripping hand
	var cane := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.017
	cm.bottom_radius = 0.022
	cm.height = 0.80
	cm.radial_segments = 10
	cane.mesh = cm
	cane.material_override = m_cane
	cane.position = Vector3(0.238, 0.40, -0.115)
	cane.rotation.z = deg_to_rad(4.0)
	root.add_child(cane)
	var hook := MeshInstance3D.new()
	var hkm := SphereMesh.new()
	hkm.radius = 0.036
	hkm.height = 0.072
	hook.mesh = hkm
	hook.material_override = m_cane
	hook.position = Vector3(0.252, 0.795, -0.115)
	root.add_child(hook)
	woman.anim = null

func _retarget_to_skeleton(anim: Animation) -> void:
	for i in anim.get_track_count():
		var p := String(anim.track_get_path(i))
		if p.begins_with("Armature/") and not (":" in p):
			var parts := p.split("/")
			var bone := parts[parts.size() - 1]
			anim.track_set_path(i, NodePath("Armature/Skeleton3D:" + bone))

func _make_key(pos: Vector3) -> Node3D:
	var k := Node3D.new()
	k.position = pos
	k.set_meta("by", pos.y)
	_mesh_box(Vector3(0.26, 0.05, 0.05), Vector3(0, 0, 0), mat_gold, k)
	_mesh_box(Vector3(0.11, 0.13, 0.05), Vector3(-0.17, 0, 0), mat_gold, k)
	_mesh_box(Vector3(0.05, 0.09, 0.05), Vector3(0.10, -0.06, 0), mat_gold, k)
	_mesh_box(Vector3(0.05, 0.09, 0.05), Vector3(0.02, -0.06, 0), mat_gold, k)
	var glint := Sprite3D.new()
	glint.texture = _glint_tex()
	glint.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	glint.pixel_size = 0.004
	glint.modulate = Color(1.0, 0.92, 0.6, 0.9)
	glint.name = "Glint"
	k.add_child(glint)
	add_child(k)
	keys.append(k)
	return k

func _build_key() -> void:
	_make_key(_hp(Vector3(11.2, KEY_Y + 0.55, -9.2)))
	_make_key(_hp(Vector3(5.0, KEY_Y, 8.0)))
	_make_key(_hp(Vector3(-9.6, KEY_Y, -8.0)))
	_make_key(_hp(Vector3(-11.2, KEY_Y + 0.30, 7.4)))
	_make_key(_hp(Vector3(11.0, UP_KEY_Y, 7.2)))

func _build_door() -> void:
	door_pivot = Node3D.new()
	var dw := _hx(-2.8) - _hx(-4.2)
	door_pivot.position = Vector3(_hx(-4.2), 0, HZ)
	var d := _mesh_box(Vector3(dw, 2.3, 0.1), Vector3(dw * 0.5, 1.15, 0), mat_wood, door_pivot)
	d.name = "DoorMesh"
	var lock := _mesh_box(Vector3(0.16, 0.2, 0.14), Vector3(dw - 0.20, 1.1, 0.06), mat_gold, door_pivot)
	lock.name = "Lock"
	add_child(door_pivot)
	# door frame collision (blocks the gap while closed)
	var body := StaticBody3D.new()
	body.name = "DoorBody"
	body.collision_layer = 1
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(dw, 2.3, 0.18)
	cs.shape = shape
	cs.position = Vector3(dw * 0.5, 1.15, 0)
	body.add_child(cs)
	door_pivot.add_child(body)

func _ar(n: int) -> String:
	var d := ["٠", "١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩"]
	var s := str(n)
	var out := ""
	for i in s.length():
		var idx := "0123456789".find(s[i])
		if idx >= 0:
			out += d[idx]
		else:
			out += s[i]
	return out

func make_noise(p: Vector3, strength: float) -> void:
	# any noise grandpa can hear pulls him to that spot
	if woman == null:
		return
	var d := woman.global_position.distance_to(p)
	if d > 26.0 * strength:
		return
	woman.hear(p)

func _build_doors() -> void:
	var specs := [
		[-3.0, 0.0, 2.50, true],
		[3.0, 3.1, 2.10, true],
		[0.0, -5.5, 1.70, false],
		[-0.1, 5.2, 1.70, false],
		[-6.0, 0.0, 1.10, false],
		[6.5, -3.0, 1.70, false],
		[7.70, 3.5, 1.40, false],
		[-8.70, 4.0, 1.40, false],
		[8.60, -5.8, 1.60, true],
		[-3.00, -1.3, 1.50, true],
		[3.00, 2.0, 1.60, true],
		[8.60, 9.30, 1.40, true]
	]
	for sp in specs:
		var cx: float = sp[0]
		var cz: float = sp[1]
		var wid: float = sp[2]
		var along_z: bool = sp[3]
		cx = _hx(cx)
		cz = _hz(cz)
		wid = wid * (ZSC if along_z else _hxs(cx))
		var hinge := Vector3(cx, 0.0, cz)
		var off := Vector3.ZERO
		var size := Vector3.ZERO
		if along_z:
			hinge.z = cz - wid * 0.5
			off = Vector3(0.0, 0.0, wid * 0.5)
			size = Vector3(0.07, 2.05, wid)
		else:
			hinge.x = cx - wid * 0.5
			off = Vector3(wid * 0.5, 0.0, 0.0)
			size = Vector3(wid, 2.05, 0.07)
		var pivot := Node3D.new()
		pivot.position = hinge
		add_child(pivot)
		var leaf := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		leaf.mesh = bm
		var dmat := StandardMaterial3D.new()
		dmat.albedo_color = Color(0.32, 0.20, 0.12)
		dmat.roughness = 0.68
		leaf.material_override = dmat
		leaf.position = off + Vector3(0.0, 1.03, 0.0)
		pivot.add_child(leaf)
		var knob := MeshInstance3D.new()
		var km := SphereMesh.new()
		km.radius = 0.045
		km.height = 0.09
		knob.mesh = km
		knob.material_override = mat_gold
		knob.position = off + Vector3(0.0, 1.02, 0.0) + (Vector3(0.0, 0.0, wid * 0.40) if along_z else Vector3(wid * 0.40, 0.0, 0.0))
		pivot.add_child(knob)
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		cs.position = off + Vector3(0.0, 1.03, 0.0)
		body.add_child(cs)
		pivot.add_child(body)
		doors.append({"pivot": pivot, "body": body, "pos": Vector3(cx, 1.0, cz), "open": false, "sign": 1.0 if cx > 0.0 else -1.0})
	# the door between the front hall and the middle hall starts open, so the
	# first thing the player sees is the house, not a slab of wood
	for d in doors:
		var dp: Vector3 = d["pos"]
		if absf(dp.z - _hz(5.2)) < 0.4 and absf(dp.x) < 0.6:
			d["open"] = true
			var pv2 := d["pivot"] as Node3D
			pv2.rotation.y = deg_to_rad(96.0) * float(d["sign"])
			var bd2 := d["body"] as StaticBody3D
			var cs2 := bd2.get_child(0) as CollisionShape3D
			cs2.set_deferred("disabled", true)

func _open_interior(d: Dictionary, by_grandpa: bool = false) -> void:
	if bool(d["open"]):
		return
	d["open"] = true
	var pv := d["pivot"] as Node3D
	var bd := d["body"] as StaticBody3D
	var tw := create_tween()
	tw.tween_property(pv, "rotation:y", deg_to_rad(96.0) * float(d["sign"]), 0.55)
	var cs := bd.get_child(0) as CollisionShape3D
	cs.set_deferred("disabled", true)
	snd_door.pitch_scale = randf_range(0.82, 1.05)
	snd_door.play()
	var heard := false
	if woman != null:
		heard = woman.global_position.distance_to(pv.global_position) <= 26.0 * 0.55
	make_noise(pv.global_position, 0.55)
	if by_grandpa:
		set_message("جدو فتح الباب!", 1.8)
	elif heard:
		set_message("الباب صرّ... جدو سمعك", 1.6)
	else:
		set_message("الباب صرّ", 1.2)

func _build_props() -> void:
	var specs := [
		[Vector3(1.35, 0.86, 4.9), Vector3(0.0, 0.0, 0.0)],
		[Vector3(5.9, 0.95, 4.35), Vector3(0.0, 0.0, 0.0)],
		[Vector3(6.4, 1.14, -6.2), Vector3(0.0, 0.0, 0.0)],
		[Vector3(11.2, 4.16, 7.2), Vector3(0.0, 0.0, 0.0)],
		[Vector3(-7.95, 0.60, -5.0), Vector3(0.0, 0.0, 0.0)]
	]
	for sp in specs:
		var base: Vector3 = sp[0]
		var holder := Node3D.new()
		holder.position = _hp(base)
		add_child(holder)
		var jar := MeshInstance3D.new()
		var jm := CylinderMesh.new()
		jm.top_radius = 0.085
		jm.bottom_radius = 0.065
		jm.height = 0.24
		jm.radial_segments = 12
		jar.mesh = jm
		var jmat := StandardMaterial3D.new()
		jmat.albedo_color = Color(0.62, 0.42, 0.30)
		jmat.roughness = 0.55
		jar.material_override = jmat
		jar.position = Vector3(0.0, 0.12, 0.0)
		holder.add_child(jar)
		props.append({"node": holder, "pos": base, "down": false})

func _knock_prop(pr: Dictionary) -> void:
	if bool(pr["down"]):
		return
	pr["down"] = true
	var n := pr["node"] as Node3D
	var tw := create_tween()
	tw.tween_property(n, "rotation:z", deg_to_rad(88.0), 0.30)
	tw.parallel().tween_property(n, "position:y", float(n.position.y) - 0.28, 0.30)
	snd_pick.pitch_scale = 0.7
	snd_pick.play()
	make_noise(n.global_position, 1.25)
	set_message("وقعت حاجة! جدو جاي", 2.0)

func _build_hide_spots() -> void:
	hide_spots.append({"pos": Vector3(-8.15, 1.15, 1.58), "yaw": PI, "eye": 0.0, "label": "الدولاب"})
	hide_spots.append({"pos": Vector3(-7.2, 0.30, -5.0), "yaw": PI, "eye": -1.28, "label": "تحت السرير"})
	hide_spots.append({"pos": Vector3(-8.15, 4.30, 1.58), "yaw": PI, "eye": 0.0, "label": "الدولاب"})
	hide_spots.append({"pos": Vector3(-7.2, 3.45, -5.0), "yaw": PI, "eye": -1.28, "label": "تحت السرير"})
	# one hiding place per room
	hide_spots.append({"pos": Vector3(7.20, 0.55, 8.35), "yaw": 0.0, "eye": -0.95, "label": "خلف الكنبة"})
	hide_spots.append({"pos": Vector3(-11.90, 0.50, 1.05), "yaw": 0.0, "eye": -0.55, "label": "البانيو"})
	hide_spots.append({"pos": Vector3(-11.30, 0.28, 8.10), "yaw": PI, "eye": -1.28, "label": "تحت السرير"})
	hide_spots.append({"pos": Vector3(-12.30, 1.15, 9.28), "yaw": PI, "eye": 0.0, "label": "الدولاب"})
	hide_spots.append({"pos": Vector3(-1.30, 0.55, -7.10), "yaw": PI, "eye": -0.85, "label": "تحت طربيزة المطبخ"})
	hide_spots.append({"pos": Vector3(6.00, 0.55, -9.20), "yaw": 0.0, "eye": -0.90, "label": "ورا الدولاب"})
	# house scale applied to every hiding spot, and the upper-floor ones lifted
	# by the extra storey height
	for hs in hide_spots:
		var hp2: Vector3 = hs["pos"]
		var ny := hp2.y + 0.50 if hp2.y > 2.0 else hp2.y
		hs["pos"] = Vector3(_hx(hp2.x), ny, _hz(hp2.z))

func _try_hide() -> bool:
	var best := -1
	var bd := 99.0
	for i in hide_spots.size():
		var hp: Vector3 = hide_spots[i]["pos"]
		var dd := Vector2(player.global_position.x - hp.x, player.global_position.z - hp.z).length()
		if dd < 2.3 and dd < bd:
			bd = dd
			best = i
	if best < 0:
		set_message("مفيش مكان أختبي فيه هنا", 1.8)
		return false
	hide_spot = best
	hidden = true
	hide_from = player.global_position
	if player_layers.is_empty():
		player_layers = [player.collision_layer, player.collision_mask]
	player.collision_layer = 0
	player.collision_mask = 0
	player.velocity = Vector3.ZERO
	var sp: Dictionary = hide_spots[best]
	player.global_position = sp["pos"]
	cam_yaw = float(sp["yaw"])
	cam_pitch = -6.0
	eye_off = float(sp["eye"])
	if woman != null:
		woman.blind = true
		if hand != null:
			hand.visible = false
	var hb := ui_root.get_node_or_null("HideBtn") as Button
	if hb != null:
		hb.text = "اطلع"
	set_message("مختبي في " + String(sp["label"]) + ". متتحركش", 2.4)
	return true

func _unhide() -> void:
	if not hidden:
		return
	hidden = false
	if player_layers.size() == 2:
		player.collision_layer = int(player_layers[0])
		player.collision_mask = int(player_layers[1])
	player.global_position = hide_from
	player.velocity = Vector3.ZERO
	eye_off = 0.0
	if woman != null:
		woman.blind = false
	if hand != null:
		hand.visible = true
	var hb := ui_root.get_node_or_null("HideBtn") as Button
	if hb != null:
		hb.text = "استخبى"
	hide_spot = -1
	set_message("طلعت من المخبى", 1.6)

func _build_traps() -> void:
	var specs := [
		Vector3(0.0, 0.0, 1.6),
		Vector3(-1.6, 0.0, -2.4),
		Vector3(6.6, 0.0, 6.4),
		Vector3(0.4, 3.15, 6.2)
	]
	for p in specs:
		var n := Node3D.new()
		var pz: Vector3 = p
		n.position = Vector3(_hx(pz.x), pz.y + (0.50 if pz.y > 2.0 else 0.0), _hz(pz.z))
		add_child(n)
		var plate := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.34
		pm.bottom_radius = 0.34
		pm.height = 0.045
		pm.radial_segments = 16
		plate.mesh = pm
		var pmat := StandardMaterial3D.new()
		pmat.albedo_color = Color(0.20, 0.20, 0.23)
		pmat.metallic = 0.4
		pmat.roughness = 0.5
		plate.material_override = pmat
		plate.position = Vector3(0.0, 0.022, 0.0)
		n.add_child(plate)
		var jaws: Array = []
		for s in [-1.0, 1.0]:
			var j := Node3D.new()
			j.position = Vector3(float(s) * 0.06, 0.03, 0.0)
			n.add_child(j)
			var jm2 := MeshInstance3D.new()
			var jb := BoxMesh.new()
			jb.size = Vector3(0.10, 0.03, 0.56)
			jm2.mesh = jb
			var jmat2 := StandardMaterial3D.new()
			jmat2.albedo_color = Color(0.55, 0.55, 0.58)
			jmat2.metallic = 0.5
			jmat2.roughness = 0.35
			jm2.material_override = jmat2
			jm2.position = Vector3(float(s) * 0.10, 0.0, 0.0)
			j.add_child(jm2)
			jaws.append(j)
		var glow := MeshInstance3D.new()
		var gm := CylinderMesh.new()
		gm.top_radius = 0.30
		gm.bottom_radius = 0.30
		gm.height = 0.006
		gm.radial_segments = 16
		glow.mesh = gm
		var gmat := StandardMaterial3D.new()
		gmat.albedo_color = Color(0.75, 0.18, 0.12)
		gmat.emission_enabled = true
		gmat.emission = Color(0.9, 0.2, 0.12)
		gmat.emission_energy_multiplier = 0.55
		glow.material_override = gmat
		glow.position = Vector3(0.0, 0.05, 0.0)
		n.add_child(glow)
		traps.append({"node": n, "pos": p, "armed": true, "jaw_l": jaws[0], "jaw_r": jaws[1], "glow": glow})

func _trigger_trap(t: Dictionary) -> void:
	if not bool(t["armed"]):
		return
	t["armed"] = false
	if t.has("glow"):
		(t["glow"] as Node3D).visible = false
	trapped = 4.0
	var jl := t["jaw_l"] as Node3D
	var jr := t["jaw_r"] as Node3D
	var tw := create_tween()
	tw.tween_property(jl, "rotation:z", deg_to_rad(74.0), 0.10)
	tw.parallel().tween_property(jr, "rotation:z", deg_to_rad(-74.0), 0.10)
	snd_pick.pitch_scale = 1.6
	snd_pick.play()
	make_noise(player.global_position, 1.1)
	set_message("مسكت في فخ! مش قادر أتحرك", 2.2)

func _build_cells() -> void:
	var specs := [
		Vector3(7.6, 0.86, 7.3),
		Vector3(-11.6, 1.28, -8.6),
		Vector3(4.2, 4.02, -6.4),
		Vector3(1.9, 0.86, 4.9)
	]
	for p in specs:
		var n := Node3D.new()
		n.position = p
		add_child(n)
		var cell := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.05
		cm.bottom_radius = 0.05
		cm.height = 0.16
		cm.radial_segments = 12
		cell.mesh = cm
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = Color(0.30, 0.52, 0.36)
		cmat.metallic = 0.3
		cmat.roughness = 0.4
		cmat.emission_enabled = true
		cmat.emission = Color(0.25, 0.55, 0.30)
		cmat.emission_energy_multiplier = 0.5
		cell.material_override = cmat
		n.add_child(cell)
		cells.append({"node": n, "pos": p, "used": false})

func _update_torch(delta: float) -> void:
	if torch_on and battery > 0.0 and not hidden:
		battery = maxf(0.0, battery - delta * 0.30)
	torch_f = 1.0 if battery > 0.0 else 0.0
	if battery <= 0.0:
		torch_f = 0.0
	elif battery < 55.0:
		torch_f = clampf(battery / 55.0, 0.12, 1.0)
	if hidden:
		torch_f *= 0.28
	if flash != null:
		flash.visible = torch_on and battery > 0.0
	if torch_lens_mat != null:
		torch_lens_mat.emission_energy_multiplier = 5.0 * maxf(torch_f, 0.06)
	if torch_spill != null:
		torch_spill.light_energy = 1.2 * torch_f

func _reset_round() -> void:
	hidden = false
	eye_off = 0.0
	trapped = 0.0
	battery = 100.0
	torch_on = true
	torch_f = 1.0
	if player_layers.size() == 2:
		player.collision_layer = int(player_layers[0])
		player.collision_mask = int(player_layers[1])
	if woman != null:
		woman.blind = false
		woman.has_noise = false
	if hand != null:
		hand.visible = true
	if flash != null:
		flash.visible = true
	for d in doors:
		var pv := d["pivot"] as Node3D
		pv.rotation.y = 0.0
		d["open"] = false
		var cs := (d["body"] as StaticBody3D).get_child(0) as CollisionShape3D
		cs.set_deferred("disabled", false)
	for pr in props:
		pr["down"] = false
		var n := pr["node"] as Node3D
		n.rotation = Vector3.ZERO
		n.position = pr["pos"]
	for t in traps:
		t["armed"] = true
		(t["jaw_l"] as Node3D).rotation.z = 0.0
		(t["jaw_r"] as Node3D).rotation.z = 0.0
		(t["glow"] as Node3D).visible = true
	for c in cells:
		c["used"] = false
		(c["node"] as Node3D).visible = true
	var hb := ui_root.get_node_or_null("HideBtn") as Button
	if hb != null:
		hb.text = "استخبى"

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	ui_root = Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var th := Theme.new()
	th.default_font = font
	th.default_font_size = 20
	ui_root.theme = th
	layer.add_child(ui_root)

	hud = Label.new()
	hud.text = ""
	hud.position = Vector2(18, 54)
	hud.size = Vector2(354, 60)
	hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_theme_font_size_override("font_size", 20)
	hud.add_theme_color_override("font_color", Color(0.95, 0.92, 0.85))
	ui_root.add_child(hud)

	msg_label = Label.new()
	msg_label.text = ""
	msg_label.position = Vector2(24, 120)
	msg_label.size = Vector2(342, 50)
	msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg_label.add_theme_font_size_override("font_size", 17)
	msg_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	ui_root.add_child(msg_label)

	# joystick
	joy_base = Control.new()
	joy_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base_style := StyleBoxFlat.new()
	base_style.bg_color = Color(0.12, 0.13, 0.16, 0.55)
	base_style.border_color = Color(1.0, 0.95, 0.85, 0.35)
	base_style.set_border_width_all(3)
	base_style.set_corner_radius_all(75)
	var bp := Panel.new()
	bp.add_theme_stylebox_override("panel", base_style)
	bp.size = Vector2(150, 150)
	bp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joy_base.add_child(bp)
	joy_base.size = Vector2(150, 150)

	knob = Panel.new()
	var knob_style := StyleBoxFlat.new()
	knob_style.bg_color = Color(0.95, 0.92, 0.85, 0.75)
	knob_style.set_corner_radius_all(30)
	knob.add_theme_stylebox_override("panel", knob_style)
	knob.size = Vector2(60, 60)
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joy_base.add_child(knob)
	ui_root.add_child(joy_base)

	var run_btn := _round_button("اجري", 96)
	run_btn.name = "RunBtn"
	run_btn.button_down.connect(_on_run_down)
	run_btn.button_up.connect(_on_run_up)
	ui_root.add_child(run_btn)

	var act_btn := _round_button("افتح", 96)
	act_btn.name = "ActBtn"
	act_btn.pressed.connect(_on_action)
	ui_root.add_child(act_btn)

	var hide_btn := _round_button("استخبى", 96)
	hide_btn.name = "HideBtn"
	hide_btn.add_theme_font_size_override("font_size", 17)
	hide_btn.pressed.connect(_on_hide_pressed)
	ui_root.add_child(hide_btn)

	var torch_btn := _round_button("الكشاف", 96)
	torch_btn.name = "TorchBtn"
	torch_btn.add_theme_font_size_override("font_size", 17)
	torch_btn.pressed.connect(_on_torch_pressed)
	ui_root.add_child(torch_btn)

	hud2 = Label.new()
	hud2.text = ""
	hud2.position = Vector2(18, 88)
	hud2.size = Vector2(354, 26)
	hud2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud2.add_theme_font_size_override("font_size", 16)
	hud2.add_theme_color_override("font_color", Color(0.88, 0.86, 0.80))
	ui_root.add_child(hud2)

	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.02, 0.03, 0.86)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(dim)
	dim_rect = dim
	var box := VBoxContainer.new()
	box.name = "OverBox"
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 24)
	overlay.add_child(box)
	overlay_title = Label.new()
	overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_title.size_flags_horizontal = Control.SIZE_FILL
	overlay_title.add_theme_font_size_override("font_size", 38)
	overlay_title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
	box.add_child(overlay_title)
	overlay_sub = Label.new()
	overlay_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_sub.size_flags_horizontal = Control.SIZE_FILL
	overlay_sub.add_theme_font_size_override("font_size", 20)
	overlay_sub.add_theme_color_override("font_color", Color(0.9, 0.88, 0.85))
	box.add_child(overlay_sub)
	restart_btn = _round_button("من الأول", 120)
	restart_btn.pressed.connect(_restart)
	restart_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(restart_btn)
	var credits := LinkButton.new()
	credits.text = "Godot engine (MIT) - godotengine.org/license"
	credits.add_theme_font_override("font", ThemeDB.fallback_font)
	credits.add_theme_font_size_override("font_size", 11)
	credits.add_theme_color_override("font_color", Color(0.62, 0.62, 0.66, 0.75))
	credits.add_theme_color_override("font_hover_color", Color(0.85, 0.85, 0.9, 0.95))
	credits.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	credits.focus_mode = Control.FOCUS_NONE
	credits.pressed.connect(func() -> void: OS.shell_open("https://godotengine.org/license"))
	box.add_child(credits)
	ui_root.add_child(overlay)

	_add_post_fx()
	get_viewport().size_changed.connect(_layout)
	_layout()

func _add_post_fx() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float vig_strength = 1.12;
uniform float grain_amount = 0.035;
uniform float cold_mix = 0.14;
void fragment() {
	vec3 c = textureLod(screen_tex, SCREEN_UV, 0.0).rgb;
	c = mix(c, vec3(c.r * 0.88, c.g * 0.96, c.b * 1.12), cold_mix);
	vec2 d = SCREEN_UV - vec2(0.5, 0.48);
	float v = smoothstep(0.92, 0.22, length(d) * vig_strength);
	c *= mix(0.22, 1.0, v);
	float n = fract(sin(dot(SCREEN_UV * vec2(1280.0, 900.0) + vec2(TIME * 7.0, TIME * 3.0), vec2(12.9898, 78.233))) * 43758.5453);
	c += (n - 0.5) * grain_amount;
	COLOR = vec4(c, 1.0);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	rect.material = mat
	layer.add_child(rect)

func _round_button(text: String, dia: int) -> Button:
	var b := Button.new()
	b.text = text
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.14, 0.15, 0.19, 0.72)
	st.border_color = Color(1.0, 0.9, 0.55, 0.75)
	st.set_border_width_all(3)
	st.set_corner_radius_all(dia / 2)
	b.add_theme_stylebox_override("normal", st)
	var st2 := StyleBoxFlat.new()
	st2.bg_color = Color(0.30, 0.26, 0.12, 0.9)
	st2.border_color = Color(1.0, 0.9, 0.55, 1.0)
	st2.set_border_width_all(3)
	st2.set_corner_radius_all(dia / 2)
	b.add_theme_stylebox_override("pressed", st2)
	b.add_theme_stylebox_override("hover", st)
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_color_override("font_color", Color(1, 1, 1))
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(dia, dia)
	b.size = Vector2(dia, dia)
	return b

func _layout() -> void:
	var vs := get_viewport().get_visible_rect().size
	joy_base.position = Vector2(22, vs.y - 172)
	joy_center = joy_base.position + Vector2(75, 75)
	knob.position = Vector2(45, 45)
	var run_b := ui_root.get_node("RunBtn") as Button
	var act_b := ui_root.get_node("ActBtn") as Button
	run_b.position = Vector2(vs.x - 100, vs.y - 100)
	act_b.position = Vector2(vs.x - 100, vs.y - 178)
	var hide_b := ui_root.get_node_or_null("HideBtn") as Button
	if hide_b != null:
		hide_b.position = Vector2(16, vs.y - 270)
	var torch_b := ui_root.get_node_or_null("TorchBtn") as Button
	if torch_b != null:
		torch_b.position = Vector2(vs.x - 100, vs.y - 256)
	if hud2 != null:
		hud2.size = Vector2(vs.x - 36, 26)
	hud.size = Vector2(vs.x - 36, 60)
	msg_label.size = Vector2(vs.x - 48, 50)
	msg_label.position = Vector2(24, 150)
	var ob := ui_root.get_node_or_null("Overlay/OverBox")
	if ob != null:
		ob.offset_left = 22.0
		ob.offset_right = -22.0
		ob.offset_top = 0.0
		ob.offset_bottom = 0.0

func _build_audio() -> void:
	snd_amb = AudioStreamPlayer.new()
	var amb: AudioStreamWAV = load("res://sounds/ambience.wav")
	amb.loop_mode = AudioStreamWAV.LOOP_FORWARD
	amb.loop_begin = 0
	amb.loop_end = int(amb.data.size() / 2)
	snd_amb.stream = amb
	snd_amb.volume_db = -9.0
	add_child(snd_amb)
	snd_amb.play()

	snd_step = _sfx("res://sounds/step.wav", -6.0)
	snd_pick = _sfx("res://sounds/pickup.wav", -3.0)
	snd_door = _sfx("res://sounds/door.wav", -3.0)
	snd_caught = _sfx("res://sounds/caught.wav", -2.0)
	snd_sting = _sfx("res://sounds/sting.wav", -5.0)
	snd_wstep = AudioStreamPlayer3D.new()
	snd_wstep.stream = load("res://sounds/step.wav")
	snd_wstep.volume_db = -10.0
	snd_wstep.max_distance = 34.0
	snd_wstep.unit_size = 3.0
	snd_wstep.pitch_scale = 0.72
	if woman != null:
		woman.add_child(snd_wstep)
	else:
		add_child(snd_wstep)
	snd_cane = AudioStreamPlayer3D.new()
	snd_cane.stream = load("res://sounds/cane.wav")
	snd_cane.volume_db = -2.0
	snd_cane.max_distance = 40.0
	snd_cane.unit_size = 2.4
	snd_cane.pitch_scale = 1.0
	if woman != null:
		woman.add_child(snd_cane)
	else:
		add_child(snd_cane)

func _sfx(path: String, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = load(path)
	p.volume_db = db
	add_child(p)
	return p

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if joy_id == -1 and joy_base.get_global_rect().grow(40).has_point(event.position):
				joy_id = event.index
				_joy_move(event.position)
			elif look_id == -1 and _is_look_area(event.position):
				look_id = event.index
				look_last = event.position
		elif event.index == joy_id:
			joy_id = -1
			pad = Vector2.ZERO
			knob.position = Vector2(45, 45)
		elif event.index == look_id:
			look_id = -1
	elif event is InputEventScreenDrag:
		if event.index == joy_id:
			_joy_move(event.position)
		elif event.index == look_id:
			var d: Vector2 = event.position - look_last
			look_last = event.position
			cam_yaw -= d.x * 0.0075
			cam_pitch = clampf(cam_pitch - d.y * 0.16, -32.0, 26.0)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if joy_id == -1 and joy_base.get_global_rect().grow(40).has_point(event.position):
				joy_id = 0
				_joy_move(event.position)
		elif joy_id == 0:
			joy_id = -1
			pad = Vector2.ZERO
			knob.position = Vector2(45, 45)
	elif event is InputEventMouseMotion and joy_id == 0:
		_joy_move(event.position)

func _is_look_area(p: Vector2) -> bool:
	var vs := get_viewport().get_visible_rect().size
	if p.x < vs.x * 0.40:
		return false
	var run_b := ui_root.get_node_or_null("RunBtn") as Button
	var act_b := ui_root.get_node_or_null("ActBtn") as Button
	if run_b != null and run_b.get_global_rect().grow(16).has_point(p):
		return false
	if act_b != null and act_b.get_global_rect().grow(16).has_point(p):
		return false
	return true

func _joy_move(pos: Vector2) -> void:
	var d := pos - joy_center
	if d.length() > joy_radius:
		d = d.normalized() * joy_radius
	pad = d / joy_radius
	knob.position = Vector2(45, 45) + d

func _on_hide_pressed() -> void:
	if state != "play" or trapped > 0.0:
		return
	if hidden:
		_unhide()
	else:
		_try_hide()

func _on_torch_pressed() -> void:
	if state != "play":
		return
	torch_on = not torch_on
	var tb := ui_root.get_node_or_null("TorchBtn") as Button
	if tb != null:
		tb.text = "الكشاف" if torch_on else "نوّر"
	if not torch_on:
		set_message("طفيت الكشاف", 1.4)

func _on_run_down() -> void:
	running = true

func _on_run_up() -> void:
	running = false

func _hand_swing() -> void:
	if hand == null or hand_busy:
		return
	hand_busy = true
	var tw := create_tween()
	tw.tween_property(hand, "position", Vector3(0.05, -0.13, -0.38), 0.16)
	tw.parallel().tween_property(hand, "rotation", Vector3(deg_to_rad(-18.0), deg_to_rad(-12.0), 0.0), 0.16)
	tw.tween_property(hand, "position", Vector3(0.15, -0.135, -0.86), 0.30)
	tw.parallel().tween_property(hand, "rotation", Vector3(deg_to_rad(7.0), deg_to_rad(-30.0), 0.0), 0.30)
	tw.tween_callback(func() -> void: hand_busy = false)

func _on_action() -> void:
	if state != "play":
		return
	if hidden:
		_unhide()
		return
	if trapped > 0.0:
		return
	_hand_swing()
	for c in cells:
		if not bool(c["used"]) and player.global_position.distance_to(c["pos"]) < 1.9:
			c["used"] = true
			(c["node"] as Node3D).visible = false
			battery = minf(100.0, battery + 45.0)
			snd_pick.play()
			set_message("بطارية جديدة. الكشاف رجع قوي", 2.2)
			return
	for pr in props:
		if not bool(pr["down"]) and player.global_position.distance_to(pr["pos"]) < 2.0:
			_knock_prop(pr)
			return
	for k in keys:
		var kk := k as Node3D
		if kk.visible and player.global_position.distance_to(kk.global_position) < 2.2:
			kk.visible = false
			keys_taken += 1
			has_key = keys_taken >= KEYS_NEEDED
			snd_pick.play()
			if has_key:
				set_message("معاك المفاتيح كلها! افتح الباب واهرب", 4.0)
			else:
				set_message("مفتاح %s من %s" % [_ar(keys_taken), _ar(KEYS_NEEDED)], 3.0)
			return
	var near_door: Dictionary = {}
	var near_d := 99.0
	for dd in doors:
		if bool(dd["open"]):
			continue
		var dist: float = player.global_position.distance_to(dd["pos"])
		if dist < 2.4 and dist < near_d:
			near_d = dist
			near_door = dd
	if not near_door.is_empty():
		_open_interior(near_door)
		return
	var door_pos := Vector3(-3.5, 0, HZ)
	if player.global_position.distance_to(door_pos) < 2.6:
		if keys_taken >= KEYS_NEEDED:
			_open_door()
		else:
			set_message("الباب مقفول. لسه %s مفاتيح" % _ar(KEYS_NEEDED - keys_taken), 2.5)
			snd_door.play()

func _open_door() -> void:
	if door_pivot.get_node_or_null("DoorBody"):
		door_pivot.get_node("DoorBody").queue_free()
	var tw := create_tween()
	tw.tween_property(door_pivot, "rotation:y", deg_to_rad(-95.0), 0.8)
	snd_door.play()
	set_message("الباب فتح. اطلع بره!", 4.0)

func set_message(text: String, secs: float) -> void:
	message = text
	message_t = secs
	msg_label.text = text

func _on_caught() -> void:
	if state != "play":
		return
	snd_caught.play()
	if day < MAX_DAYS:
		day += 1
		_next_day()
		return
	state = "lost"
	if snd_amb != null:
		snd_amb.stop()
	if snd_cane != null:
		snd_cane.stop()
	if flash != null:
		flash.visible = false
	if hand != null:
		hand.visible = false
	if dim_rect != null:
		dim_rect.color = Color(0.17, 0.01, 0.02, 0.93)
	overlay_title.text = "تمسكت!"
	overlay_sub.text = "خلصت الأيام الخمسة. الباب اتقفل خلاص."
	_set_controls_visible(false)
	overlay.visible = true

func _next_day() -> void:
	state = "play"
	overlay.visible = false
	_set_controls_visible(true)
	pad = Vector2.ZERO
	running = false
	knob.position = Vector2(45, 45)
	player.position = _hp(Vector3(-0.1, 0.0, 8.2))
	player.velocity = Vector3.ZERO
	player.rotation.y = 0.0
	player.rotation.x = 0.0
	woman.position = _hp(Vector3(-0.6, 0.0, 2.6))
	woman.velocity = Vector3.ZERO
	woman.chasing = false
	woman.patrol_i = 0
	woman.active = true
	woman.speed_chase = 3.5 + float(day) * 0.40
	woman.speed_patrol = 1.90 + float(day) * 0.06
	_reset_round()
	if flash != null:
		flash.visible = true
	if hand != null:
		hand.visible = true
	if dim_rect != null:
		dim_rect.color = Color(0.02, 0.02, 0.03, 0.86)
	snd_amb.play()
	set_message("اليوم %s من %s. جدو بقى أسرع." % [_ar(day), _ar(MAX_DAYS)], 4.0)

func _win() -> void:
	if state != "play":
		return
	state = "won"
	if dim_rect != null:
		dim_rect.color = Color(0.02, 0.02, 0.03, 0.86)
	overlay_title.text = "هربت!"
	overlay_sub.text = "طلعت من بيت جدو بالليل. عاش يا بطل."
	_set_controls_visible(false)
	overlay.visible = true

func _set_controls_visible(v: bool) -> void:
	hud.visible = v
	msg_label.visible = v
	if joy_base != null:
		joy_base.visible = v
	var rb := ui_root.get_node_or_null("RunBtn") as Button
	var ab := ui_root.get_node_or_null("ActBtn") as Button
	if rb != null:
		rb.visible = v
	if ab != null:
		ab.visible = v

func _restart() -> void:
	overlay.visible = false
	_set_controls_visible(true)
	state = "play"
	day = 1
	_reset_round()
	if woman != null:
		woman.speed_chase = 3.9
		woman.speed_patrol = 1.9
	if flash != null:
		flash.visible = true
	if hand != null:
		hand.visible = true
	if dim_rect != null:
		dim_rect.color = Color(0.02, 0.02, 0.03, 0.86)
	has_key = false
	keys_taken = 0
	pad = Vector2.ZERO
	running = false
	knob.position = Vector2(45, 45)
	player.position = _hp(Vector3(-0.1, 0.0, 8.2))
	player.velocity = Vector3.ZERO
	player.rotation.y = 0.0
	woman.position = _hp(Vector3(-0.6, 0.0, 2.6))
	woman.velocity = Vector3.ZERO
	woman.chasing = false
	woman.patrol_i = 0
	woman.active = true
	for k in keys:
		(k as Node3D).visible = true
	door_pivot.rotation.y = 0.0
	if door_pivot.get_node_or_null("DoorBody") == null:
		var body := StaticBody3D.new()
		body.name = "DoorBody"
		body.collision_layer = 1
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.4, 2.3, 0.18)
		cs.shape = shape
		cs.position = Vector3(0.7, 1.15, 0)
		body.add_child(cs)
		door_pivot.add_child(body)
	cam_yaw = 0.0
	cam_pitch = -4.0
	set_message("ابحث عن المفاتيح في بيت جدو", 3.0)

func _update_camera(delta: float, snap: bool = false) -> void:
	if SHOWCASE and woman != null:
		var hp := woman.global_position + Vector3(0.0, 1.20, 0.0)
		cam.global_position = hp + Vector3(0.55, 0.35, 2.35)
		cam.look_at(hp + Vector3(0.0, -0.05, 0.0))
		return
	bob_t += delta * (9.0 if running else 6.0)
	var bob := sin(bob_t) * (0.028 if running else 0.016) if moving_now else 0.0
	var eye := player.global_position + Vector3(0, 1.62 + bob + eye_off, 0)
	cam.global_position = eye
	cam.rotation = Vector3(deg_to_rad(cam_pitch), cam_yaw, 0)
	if hand != null:
		var sway := sin(bob_t * 0.5) * 0.006 if moving_now else 0.0
		hand.position = hand.position.lerp(Vector3(0.15 + sway, -0.135 + bob * 0.5, -0.86), clampf(delta * 8.0, 0.0, 1.0))
	if arm_mat != null:
		var gt := hand.global_transform
		arm_mat.set_shader_parameter("a_pt", gt * arm_a_local)
		arm_mat.set_shader_parameter("b_pt", gt * arm_b_local)

func _process(delta: float) -> void:
	if message_t > 0.0:
		message_t -= delta
		if message_t <= 0.0:
			msg_label.text = ""
	for k in keys:
		var ki := k as Node3D
		if not ki.visible:
			continue
		var g := ki.get_node_or_null("Glint")
		if g != null:
			var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 260.0)
			g.scale = Vector3.ONE * (0.75 + 0.55 * pulse)
			g.modulate.a = 0.45 + 0.55 * pulse
		ki.rotate_y(delta * 1.8)
		ki.position.y = float(ki.get_meta("by", KEY_Y)) + sin(Time.get_ticks_msec() / 500.0 + ki.position.x) * 0.06
	dbg_t -= delta
	if dbg_t <= 0.0 and OS.has_feature("web"):
		dbg_t = 0.5
		JavaScriptBridge.eval("window.__geddoPos=[%.2f,%.2f];window.__geddoKey=%s;window.__geddoKeys=%d;window.__geddoState='%s';window.__geddoDoor=%.2f;window.__womanPos=[%.2f,%.2f];window.__chase=%s;window.__geddoDay=%d;" % [player.global_position.x, player.global_position.z, "true" if has_key else "false", keys_taken, state, door_pivot.rotation.y, woman.global_position.x, woman.global_position.z, "true" if woman.chasing else "false", day], true)
	if gp_root != null and woman != null:
		var spd := Vector2(woman.velocity.x, woman.velocity.z).length()
		var amp := clampf(spd / 3.2, 0.0, 1.0)
		gp_t += delta * (3.0 + spd * 2.6)
		var sw := sin(gp_t)
		gp_leg_l.rotation.x = sw * 0.55 * amp
		gp_leg_r.rotation.x = -sw * 0.55 * amp
		gp_arm_l.rotation.x = -sw * 0.45 * amp
		gp_arm_r.rotation.x = sw * 0.05 * amp - 0.10
		gp_root.position.y = absf(sw) * 0.035 * amp
		gp_head.rotation.z = sin(gp_t * 0.5) * 0.06
		if player != null and woman.active:
			var hpos := gp_head.global_position
			var tgt := player.global_position + Vector3(0.0, 1.35, 0.0)
			var loc := gp_body.global_transform.basis.inverse() * (tgt - hpos)
			var want_y := clampf(atan2(-loc.x, -loc.z), -0.85, 0.85)
			gp_head.rotation.y = lerp_angle(gp_head.rotation.y, want_y, clampf(delta * 6.0, 0.0, 1.0))
			var flat := Vector2(loc.x, loc.z).length()
			var want_x := clampf(atan2(loc.y, maxf(flat, 0.01)), -0.30, 0.30)
			gp_head.rotation.x = lerp_angle(gp_head.rotation.x, want_x, clampf(delta * 6.0, 0.0, 1.0))
		gp_body.rotation.x = deg_to_rad(-21.0) - amp * 0.10
	_update_torch(delta)
	if trapped > 0.0:
		trapped = maxf(0.0, trapped - delta)
	if woman != null and (woman.chasing or woman.has_noise):
		for dd in doors:
			if not bool(dd["open"]):
				var dp: Vector3 = dd["pos"]
				if Vector2(woman.global_position.x - dp.x, woman.global_position.z - dp.z).length() < 1.7:
					_open_interior(dd, true)
					break
	if not hidden and trapped <= 0.0 and state == "play":
		for t in traps:
			if bool(t["armed"]):
				var tp: Vector3 = t["pos"]
				var flat := Vector2(player.global_position.x - tp.x, player.global_position.z - tp.z).length()
				if flat < 0.55 and absf(player.global_position.y - tp.y) < 0.9:
					_trigger_trap(t)
					break
	if flash != null:
		var tt := Time.get_ticks_msec() / 1000.0
		# dim the beam when a surface is right in front of the lens, so standing
		# against a wall does not flood the screen white
		var near_f := 1.0
		if cam != null:
			var cp := cam.global_position
			var cf := -cam.global_transform.basis.z
			var q := PhysicsRayQueryParameters3D.create(cp, cp + cf * 1.7, 1)
			var hit := get_world_3d().direct_space_state.intersect_ray(q)
			if hit:
				near_f = clampf(Vector3(hit["position"]).distance_to(cp) / 1.7, 0.16, 1.0)
		flash.light_energy = (1.75 + sin(tt * 11.0) * 0.08 + sin(tt * 3.7) * 0.05) * torch_f * near_f
	if woman != null and snd_sting != null:
		if woman.chasing and not prev_chase:
			snd_sting.play()
		prev_chase = woman.chasing
		if woman.chasing:
			var wd := player.global_position.distance_to(woman.global_position)
			wstep_t -= delta
			if wstep_t <= 0.0 and wd < 14.0:
				wstep_t = 0.62 if wd > 6.0 else 0.42
			if snd_cane != null:
				cane_t -= 0.42
				if cane_t <= 0.0:
					cane_t = 0.44
					snd_cane.play()
				snd_wstep.volume_db = clampf(-8.0 - wd * 1.6, -34.0, -6.0)
				snd_wstep.pitch_scale = randf_range(0.62, 0.78)
				snd_wstep.play()
	if state == "play":
		hud.text = "المفاتيح %s من %s    اليوم %s من %s" % [_ar(keys_taken), _ar(KEYS_NEEDED), _ar(day), _ar(MAX_DAYS)]
		if hud2 != null:
			var bat := int(round(battery))
			hud2.text = "الكشاف %s من ١٠٠" % _ar(bat)
			if battery <= 0.0:
				hud2.text = "الكشاف خلص. دور على بطارية"
			elif battery < 25.0:
				hud2.add_theme_color_override("font_color", Color(1.0, 0.45, 0.35))
			else:
				hud2.add_theme_color_override("font_color", Color(0.88, 0.86, 0.80))
		_update_camera(delta)
	else:
		_update_camera(delta)
	if state == "play" and keys_taken >= KEYS_NEEDED and player.global_position.z > HZ + 1.1:
		_win()

func _physics_process(delta: float) -> void:
	if state != "play":
		player.velocity = Vector3.ZERO
		return
	if hidden or trapped > 0.0:
		player.velocity = Vector3.ZERO
		moving_now = false
		step_t = 0.0
		woman.player_running = false
		return
	var fwd := Vector3(-sin(cam_yaw), 0.0, -cos(cam_yaw))
	var right := Vector3(cos(cam_yaw), 0.0, -sin(cam_yaw))
	var dir := right * pad.x - fwd * pad.y
	var moving := dir.length() > 0.12
	moving_now = moving
	if moving:
		dir = dir.normalized()
		var spd := RUN if running else WALK
		player.velocity = dir * spd
		player.rotation.y = lerp_angle(player.rotation.y, atan2(-dir.x, -dir.z), clampf(delta * 10.0, 0.0, 1.0))
		step_t -= delta
		if step_t <= 0.0:
			step_t = 0.34 if running else 0.5
			snd_step.pitch_scale = randf_range(0.9, 1.15)
			snd_step.play()
		if running:
			noise_t -= delta
			if noise_t <= 0.0:
				noise_t = 0.55
				make_noise(player.global_position, 1.0)
	else:
		player.velocity = Vector3.ZERO
		step_t = 0.0
	player.move_and_slide()
	woman.player_running = running and moving
