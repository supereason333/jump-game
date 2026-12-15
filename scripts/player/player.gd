extends RigidBody3D
class_name Player

@onready var cam_rotate:Node3D = $Rotate
@onready var cam_tilt:Node3D = $Rotate/Tilt
@onready var camera:Camera3D = %Camera
@onready var floor_detector:Area3D = $FloorDetector

var sens := 0.001
var walk_speed := 10.0
var sprint_speed := 15.0
var response := 100.0
var max_force := 6000.0
var jump_impulse := 600

var fly_thrust_force := 2000

var pos_reset_queued := false
var reset_pos:Vector2

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(_dt: float) -> void:
	var input_dir := Input.get_vector("left", "right", "forward", "back")
	if is_on_floor():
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
	else:
		var force := Vector3 (
			input_dir.x,
			Input.get_axis("thrust_down", "thrust_up"),
			input_dir.y
		) * cam_rotate.global_basis.inverse()
		if Input.is_action_pressed("sprint"):
			force *= fly_thrust_force
		else:
			force *= fly_thrust_force * 0.5

		apply_central_force(force)

func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: return
	if event is InputEventMouseMotion:
		cam_rotate.rotate(Vector3.UP, -event.screen_relative.x * sens)
		cam_tilt.rotation.x -= event.screen_relative.y * sens
		cam_tilt.rotation.x = clamp(cam_tilt.rotation.x, -PI/2, PI/2)

func is_on_floor() -> bool:
	if floor_detector.get_overlapping_bodies().size() > 1:
		return true
	return false
