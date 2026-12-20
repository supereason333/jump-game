extends EnemyBehaviour

const RANGE_HYSTERESIS:float = 1.25

var attack_timer:float = 0.0
var fire_timer:float = 0.0

var move_dir := 1

func _initialize() -> void:
	running_changed.connect(_on_running_changed)

func _on_running_changed(value:bool) -> void:
	if value:
		attack_timer = 0.0
		fire_timer = 0.0
		move_dir = 1 if randi_range(1, 2) == 2 else -1

func _physics_process(delta:float) -> void:
	var e:Enemy = enemy
	if not e.can_see_player or e.distance_to_player() > e.attack_range * RANGE_HYSTERESIS:
		parent.play_behaviour("Chase")
		return
	e.brake()
	e.face_towards(e.player.global_position)
	var to_mid := Vector3(0, e.global_position.y, 0) - e.global_position
	if to_mid.length_squared() > 1.0:
		var cross := to_mid.normalized().cross(Vector3.UP)
		e.steer(cross * e.move_speed * move_dir)
	fire_timer -= delta
	if fire_timer <= 0.0:
		e.fire()
		fire_timer = e.fire_interval
	attack_timer += delta
	if attack_timer >= e.attack_duration:
		parent.play_behaviour("Teleport")
