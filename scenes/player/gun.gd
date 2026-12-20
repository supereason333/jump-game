extends Node3D

@onready var cooldown_timer:Timer = $CooldownTimer
@onready var raycast:RayCast3D = $ShootRay
@onready var tip:Node3D = $Tip
@onready var _tracer:Node3D = $Tracer
@onready var _bullet_hole:Node3D = $BulletHole
@onready var player:AudioStreamPlayer = $AudioStreamPlayer

var bullet_speed := 100.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT and cooldown_timer.is_stopped():
			cooldown_timer.start()
			shoot()

func shoot() -> void:
	player.play(0.06)
	raycast.force_raycast_update()
	var collider:Object = raycast.get_collider()

	var point := raycast.get_collision_point()
	var normal := raycast.get_collision_normal()

	var tracer = _tracer.duplicate()
	var dist := tip.global_position.distance_to(point)
	tracer.show()
	tracer.position = tip.global_position
	var t = dist / bullet_speed
	add_child(tracer)

	await create_tween().tween_property(tracer, "position", point, t).finished
	tracer.queue_free()

	if collider is StaticBody3D:
		var bullet_hole = _bullet_hole.duplicate()
		add_child(bullet_hole)
		bullet_hole.position = point + normal * 0.001
		var current_up:Vector3 = bullet_hole.global_transform.basis.y
		var q := Quaternion(current_up, normal)
		bullet_hole.global_transform.basis = Basis(q) * bullet_hole.global_transform.basis
		bullet_hole.show()
		get_tree().create_timer(10).timeout.connect(bullet_hole.queue_free)
	if collider is HitDetector:
		var dmg:int = collider.detect()
		if collider.score == -1:
			Global.add_score(100 * dmg * dmg)
		else:
			Global.add_score(collider.score)

		if collider.score_mult >= 0:
			Global.score_mult += collider.score_mult
		else:
			Global.score_mult += clamp(float(dmg - 1) * 0.5, 0, 10)
		owner.fly_fuel += 0.25 * dmg
