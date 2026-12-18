extends Node3D

@onready var cooldown_timer:Timer = $CooldownTimer
@onready var raycast:RayCast3D = $ShootRay
@onready var tip:Node3D = $Tip
@onready var _tracer:Node3D = $Tracer

var bullet_speed := 100.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT and cooldown_timer.is_stopped():
			cooldown_timer.start()
			shoot()

func shoot() -> void:
	raycast.force_raycast_update()
	var collider:Object = raycast.get_collider()

	if collider is HitDetector:
		print(collider)

	var point := raycast.get_collision_point()
	var tracer = _tracer.duplicate()
	var dist := tip.global_position.distance_to(point)
	tracer.show()
	tracer.position = tip.global_position
	var t = dist / bullet_speed
	add_child(tracer)
	await create_tween().tween_property(tracer, "position", point, t).finished
	tracer.queue_free()
