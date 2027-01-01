class_name OldWoman
extends CharacterBody3D

signal caught

var target: CharacterBody3D = null
var patrol: Array[Vector3] = []
var patrol_i := 0
var chasing := false
var chase_timer := 0.0
var speed_patrol := 2.1
var speed_chase := 4.8
var think_t := 0.0
var move_dir := Vector3.ZERO
var see_dist := 9.0
var hear_dist := 8.5
var stuck_t := 0.0
var side_t := 0.0
var side_dir := Vector3.ZERO
var last_pos := Vector3.ZERO
var player_running := false
var investigate := Vector3.ZERO
var has_noise := false
var noise_timer := 0.0
var blind := false
var search_t := 0.0
var active := true
var anim: AnimationPlayer = null
var cur_anim := ""

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	last_pos = global_position

func _physics_process(delta: float) -> void:
	if target == null or not active:
		velocity = Vector3.ZERO
		return
	if noise_timer > 0.0:
		noise_timer -= delta
		if noise_timer <= 0.0:
			has_noise = false
	think_t -= delta
	if think_t <= 0.0:
		think_t = 0.18
		_think()
	var spd := speed_chase if chasing else (speed_patrol * 1.35 if has_noise else speed_patrol)
	_set_anim("Jog" if chasing else "Walk")
	if side_t > 0.0:
		side_t -= delta
		velocity = side_dir * spd
	else:
		velocity = move_dir * spd
	move_and_slide()
	if chasing and global_position.distance_to(target.global_position) < 1.05:
		caught.emit()
	if velocity.length() < 0.15:
		_set_anim("Idle")
	if global_position.distance_to(last_pos) < 0.02 and velocity.length() > 0.2:
		stuck_t += delta
		if stuck_t > 0.45:
			stuck_t = 0.0
			side_t = 0.6
			var s := 1.0 if randf() > 0.5 else -1.0
			side_dir = Vector3(-move_dir.z, 0.0, move_dir.x) * s
	else:
		stuck_t = 0.0
	last_pos = global_position

func _think() -> void:
	var to_p := target.global_position - global_position
	var dist := to_p.length()
	var seen := false
	if not blind and dist < see_dist:
		var fwd := -global_transform.basis.z
		var flat := Vector3(to_p.x, 0.0, to_p.z).normalized()
		if fwd.dot(flat) > 0.35 or dist < 2.6:
			seen = _clear()
	var heard := player_running and dist < hear_dist and not blind
	if seen or heard:
		chasing = true
		chase_timer = 6.0
	elif chasing:
		chase_timer -= 0.18
		if chase_timer <= 0.0:
			chasing = false
	if chasing:
		if blind and dist < 3.2:
			search_t += 0.18
			if search_t > 5.0:
				chasing = false
				search_t = 0.0
				has_noise = false
			move_dir = Vector3.ZERO
			return
		var flat_p := Vector3(to_p.x, 0.0, to_p.z)
		if flat_p.length() > 0.05:
			move_dir = flat_p.normalized()
	elif has_noise:
		var nd := investigate - global_position
		if Vector2(nd.x, nd.z).length() < 0.9:
			has_noise = false
			move_dir = Vector3.ZERO
		else:
			var fl := Vector3(nd.x, 0.0, nd.z)
			move_dir = fl.normalized()
	else:
		if patrol.is_empty():
			move_dir = Vector3.ZERO
			return
		var pt: Vector3 = patrol[patrol_i % patrol.size()]
		var d := pt - global_position
		if Vector2(d.x, d.z).length() < 1.1:
			patrol_i = (patrol_i + 1) % patrol.size()
			pt = patrol[patrol_i]
			d = pt - global_position
		var flat_d := Vector3(d.x, 0.0, d.z)
		if flat_d.length() > 0.05:
			move_dir = flat_d.normalized()

func hear(p: Vector3) -> void:
	investigate = p
	has_noise = true
	noise_timer = 10.0
	if blind:
		chasing = true
		chase_timer = 4.0

func _set_anim(n: String) -> void:
	if anim == null or cur_anim == n:
		return
	if anim.has_animation(n):
		anim.play(n, 0.25)
		cur_anim = n

func _clear() -> bool:
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3(0.0, 1.5, 0.0)
	var to := target.global_position + Vector3(0.0, 1.0, 0.0)
	var q := PhysicsRayQueryParameters3D.create(from, to, 1)
	var hit := space.intersect_ray(q)
	return hit.is_empty()
