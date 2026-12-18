extends Node3D

@onready var cooldown_timer:Timer = $CooldownTimer
@onready var raycast:RayCast3D = $ShootRay
@onready var tip:Node3D = $Tip
@onready var _tracer:Node3D = $Tracer

var bullet_speed := 100.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT and cooldown_timer.is_stopped():
			shoot()

func shoot() -> void:
	raycast.force_raycast_update()
	var collider:Object = raycast.get_collider()
	var point := raycast.get_collision_point()
	var tracer = _tracer.duplicate()
	var dist := tip.global_position.distance_to(point)
	tracer.position = (point + tip.global_position) / 2
	tracer.show()
	tracer.scale.z = dist
	add_child(tracer)
	tracer.look_at(point)
	await get_tree().create_timer(0.05).timeout
	tracer.queue_free()
