extends RigidBody3D
class_name Player

signal health_changed(health:int)

@onready var cam_rotate:Node3D = $Rotate
@onready var cam_tilt:Node3D = $Rotate/Tilt
@onready var camera:Camera3D = %Camera
@onready var floor_detector:Area3D = $FloorDetector
@onready var grapple_ray:RayCast3D = %GrappleRay
@onready var grapple_cooldown_timer:Timer = $Timers/GrappleCooldown
@onready var storm_overlay:ColorRect = %StormOverlay
@onready var damage_shader:ColorRect = %DamageShader
@onready var storm_damage_timer:Timer = $Timers/StormDamageTimer
@onready var recovery_cooldown:Timer = $Timers/RecoveryCooldown

@onready var timer_label:Label = %TimerLabel
@onready var global_timer_label:Label = %GlobalTimerLabel

var timer := 0.0

var health := 5:
	set(value):
		var new := clampi(value, 0, 5)
		if new == health: return
		health = new
		health_changed.emit(new)
		Global.health = health
		if health <= 0:
			die()

var hook_return:Node3D
var hook_move_speed := 100.0
var grappling := false

var sens := 0.001
var walk_speed := 10.0
var sprint_speed := 15.0
var response := 100.0
var max_force := 6000.0
var jump_impulse := 600.0
var grapple_impulse := 20.0
var grapple_force := 1000.0

var fly_thrust_force := 2000
var fly_fuel_max := 2.0
var fly_fuel := fly_fuel_max

var pos_reset_queued := false
var reset_pos:Vector3

var storm_amount := 0.0

var default_cam_fov := 75.0

var last_above_grounded:Vector3
var low_recovering := false

func _ready() -> void:
	Global.player = self
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	health = Global.health

func _physics_process(dt: float) -> void:
	var input_dir := Input.get_vector("left", "right", "forward", "back")

	# set camera fov
	var fov := default_cam_fov + clampf(linear_velocity.length() * 2, 0, 40)
	var err := fov - camera.fov
	camera.fov += err * 0.1

	# set global height stuff
	if position.y > Global.max_height:
		Global.max_height = position.y
		if Global.max_height - Global.storm_max_dist > Global.storm_height:
			Global.storm_height = position.y - Global.storm_max_dist
			Global.score_mult += dt * pow(clamp(linear_velocity.y, 0, 30), 0.7) * 0.5

	# storm damage stuff
	if position.y <= Global.storm_height:
		if storm_amount < 1:
			storm_amount += dt * 0.4
			storm_overlay.modulate.a = storm_amount * 0.3
			damage_shader.material.set_shader_parameter(&"damage", storm_amount * 0.5)
		else:
			if storm_damage_timer.is_stopped():
				storm_damage_timer.start()
	elif storm_amount > 0:
		storm_amount -= dt * 0.6
		storm_amount = clamp(storm_amount,0 , 1)
		storm_overlay.modulate.a = storm_amount * 0.3
		damage_shader.material.set_shader_parameter(&"damage", storm_amount * 0.5)
		if !storm_damage_timer.is_stopped():
			storm_damage_timer.stop()

	# low recovery
	if Global.storm_height - position.y >= 30.0 and !low_recovering and recovery_cooldown.is_stopped():
		low_recovering = true
		recovery_cooldown.start()
		low_recovery()

	# main movement
	if is_on_floor():
		if position.y > Global.storm_height:
			last_above_grounded = position
		var target_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
		var target_velocity := Vector3 (
			input_dir.x,
			0.0,
			input_dir.y
		) * target_speed

		target_velocity *= cam_rotate.global_basis.inverse()

		var ve := target_velocity - linear_velocity
		var ve_flat := ve - global_basis.y * ve.dot(global_basis.y)

		apply_central_force((ve_flat * response).limit_length(max_force))

		if Input.is_action_just_pressed("jump"):
			apply_central_impulse(global_basis.y * jump_impulse)
		if fly_fuel < fly_fuel_max:
			fly_fuel = clamp(fly_fuel + dt, 0, fly_fuel_max)
	elif fly_fuel > 0:
		var force := Vector3 (
			input_dir.x,
			Input.get_axis("thrust_down", "thrust_up"),
			input_dir.y
		)
		if force:
			force *= cam_rotate.global_basis.inverse()
			if Input.is_action_pressed("sprint"):
				force *= fly_thrust_force
				fly_fuel = clamp(fly_fuel - dt, 0, fly_fuel_max)

			else:
				force *= fly_thrust_force * 0.5
				fly_fuel = clamp(fly_fuel - dt * 0.5, 0, fly_fuel_max)


		apply_central_force(force)

	if hook_return:
		var dir := (global_position - hook_return.position).normalized()
		hook_return.position += dir * hook_move_speed * dt
		if hook_return.position.distance_squared_to(global_position) <= 1:
			hook_return.hide()
			hook_return = null

func _process(delta: float) -> void:
	timer += delta
	Global.timer += delta

	timer_label.text = format_time(timer)
	global_timer_label.text = format_time(Global.timer)

func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: return
	if event is InputEventMouseMotion:
		cam_rotate.rotate(Vector3.UP, -event.screen_relative.x * sens)
		cam_tilt.rotation.x -= event.screen_relative.y * sens
		cam_tilt.rotation.x = clamp(cam_tilt.rotation.x, -PI/2, PI/2)
	elif event.is_action_pressed("grapple") and grapple_cooldown_timer.is_stopped() and !grappling:
		var collider = grapple_ray.get_collider()

		if collider:
			grapple_to(grapple_ray.get_collision_point(), collider)

		else:
			grapple_to(grapple_ray.global_position - grapple_ray.global_basis.z * 30, null)

func grapple_to(pos: Vector3, held: Node3D) -> void:
	$Launch.play(0.4)
	grappling = true
	var hook:Node3D = $Hook
	hook.show()
	hook.position = global_position
	var dist_to := global_position.distance_to(pos)
	var t := dist_to / hook_move_speed
	await create_tween().tween_property(hook, "position", pos, t).finished
	if held:
		$Clink.play(0.24)
		var inv_m_player := 1.0 / mass
		var inv_m_target := 0.0
		var dir := (pos - global_position).normalized()

		if held is RigidBody3D:
			inv_m_target = 1.0 / held.mass

		var j := grapple_impulse / (inv_m_player + inv_m_target)

		apply_central_impulse(dir * j)

		if held is RigidBody3D:
			held.apply_impulse(-dir * j, held.to_local(pos))
		await get_tree().create_timer(0.3).timeout
	else:
		pass
	hook_return = hook
	grapple_cooldown_timer.start()
	grappling = false

func low_recovery():
	var rect:ColorRect = %DarkRect
	rect.show()
	await create_tween().tween_property(rect, "color:a", 1, 0.3).finished
	pos_reset_queued = true
	reset_pos = last_above_grounded
	low_recovering = false
	await get_tree().physics_frame
	await get_tree().physics_frame
	await create_tween().tween_property(rect, "color:a", 0, 0.3).finished
	rect.hide()
	low_recovering = false

func is_on_floor() -> bool:
	if floor_detector.get_overlapping_bodies().size() > 1:
		return true
	return false

func damage() -> void:
	health -= 1

func die() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().paused = true
	await get_tree().create_timer(1).timeout
	var rect:ColorRect = %DarkRect
	rect.show()
	var t := $RunNode.create_tween().tween_property(rect, "color:a", 1, 1)
	await t.finished
	get_tree().paused = false
	get_tree().change_scene_to_file("uid://cnxyuc3d2v502")

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if pos_reset_queued:
		var t:Transform3D = state.transform
		t.origin = reset_pos
		state.transform = t
		state.linear_velocity = Vector3.ZERO
		pos_reset_queued = false

static func format_time(time: float) -> String:
	var total := int(time)
	var minutes := total / 60
	var seconds := total % 60
	return "%02d:%02d" % [minutes, seconds]
