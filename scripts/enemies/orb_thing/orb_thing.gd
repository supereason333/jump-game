extends RigidBody3D
class_name Enemy

const BULLET:PackedScene = preload("uid://d2y6wjpiq3enf")

@warning_ignore("unused_signal")
signal teleport_charge_started
signal teleported

@export_group("Stats")
@export var max_health:int = 3

@export_group("Movement")
@export var move_speed:float = 6.0
@export var acceleration:float = 4.0
@export var arrive_distance:float = 1.5

@export_group("Combat")
@export var attack_range:float = 12.0
@export var attack_duration:float = 4.0
@export var fire_interval:float = 2.5

@export_group("Teleport")
@export var charge_time:float = 1.5
@export var teleport_min_distance:float = 6.0
@export var teleport_max_distance:float = 15.0
@export var teleport_vertical_range:float = 6.0
@export var teleport_clearance:float = 1.0
@export_flags_3d_physics var obstacle_mask:int = 1

@export_group("Tube")
@export var tube_center:Vector3 = Vector3.ZERO
@export var tube_radius:float = 10.0

@export_group("")
@export var hit_detectors:Array[HitDetector]

@onready var vision:Area3D = $Vision
@onready var line_of_sight:RayCast3D = $LineOfSight
@onready var model:Node3D = $Model
@onready var muzzle:Marker3D = $Model/Muzzle
@onready var death_timer:Timer = $StormDeathTimer

var health:int
var player:Node3D = null
var player_in_range:bool = false
var can_see_player:bool = false
var has_last_seen:bool = false
var last_seen_position:Vector3

func _ready() -> void:
	health = max_health
	gravity_scale = 0.0
	lock_rotation = true
	vision.body_entered.connect(_on_vision_body_entered)
	vision.body_exited.connect(_on_vision_body_exited)

func _physics_process(_delta:float) -> void:
	can_see_player = false
	if not player_in_range or not is_instance_valid(player):
		return
	line_of_sight.target_position = line_of_sight.to_local(player.global_position)
	line_of_sight.force_raycast_update()
	var hit:Object = line_of_sight.get_collider()
	if hit and hit is Node and hit is Player:
		can_see_player = true
		has_last_seen = true
		last_seen_position = player.global_position

	if position.y < Global.storm_height:
		if death_timer.is_stopped():
			death_timer.start()
	elif !death_timer.is_stopped():
		death_timer.stop()

func _on_vision_body_entered(body:Node3D) -> void:
	if body is Player:
		player = body
		player_in_range = true

func _on_vision_body_exited(body:Node3D) -> void:
	if body == player:
		player_in_range = false

# movement

func steer(desired_velocity:Vector3) -> void:
	apply_central_force((desired_velocity - linear_velocity) * mass * acceleration)

func brake() -> void:
	steer(Vector3.ZERO)

func direction_to(point:Vector3) -> Vector3:
	return (point - global_position).normalized()

func distance_to_player() -> float:
	if not is_instance_valid(player):
		return INF
	return global_position.distance_to(player.global_position)
#
func face_towards(point:Vector3) -> void:
	var dir:Vector3 = point - global_position
	if dir.length_squared() < 0.001:
		return
	var up:Vector3 = Vector3.UP
	if absf(dir.normalized().dot(Vector3.UP)) > 0.99:
		up = Vector3.RIGHT
	model.look_at(point, up)

# combat

func fire() -> void:
	# TODO: spawn projectile at muzzle.global_position, direction toward player
	var bullet = BULLET.instantiate()
	bullet.transform = muzzle.global_transform
	Global.world.add_projectile(bullet)
	pass

func damage(dmg:int) -> void:
	health -= dmg
	if health <= 0:
		die()

func die() -> void:
	for detector in hit_detectors:
		detector.queue_free()
	$BehaviourTree.play_behaviour("Nothing")
	var p:GPUParticles3D = $DeathParticles
	p.emitting = true
	await get_tree().create_timer(2).timeout
	queue_free()

# teleport

func teleport() -> void:
	$TeleportParticles.emitting = true
	await get_tree().create_timer(1).timeout
	$TeleportParticles.emitting = false

	global_position = find_teleport_position()
	linear_velocity = Vector3.ZERO
	teleported.emit()

func find_teleport_position() -> Vector3:
	var origin:Vector3 = global_position
	if is_instance_valid(player):
		origin = player.global_position
	var shape:SphereShape3D = SphereShape3D.new()
	shape.radius = teleport_clearance
	var params:PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	params.shape = shape
	params.collision_mask = obstacle_mask
	params.exclude = [get_rid()]
	var space:PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	for i in 16:
		var angle:float = randf() * TAU
		var radius:float = sqrt(randf()) * (tube_radius - teleport_clearance)
		var candidate:Vector3 = Vector3(
			tube_center.x + cos(angle) * radius,
			origin.y + randf_range(-teleport_vertical_range, teleport_vertical_range),
			tube_center.z + sin(angle) * radius
		)
		var dist:float = candidate.distance_to(origin)
		if dist < teleport_min_distance or dist > teleport_max_distance:
			continue
		params.transform = Transform3D(Basis.IDENTITY, candidate)
		if space.intersect_shape(params, 1).is_empty():
			return candidate
	return global_position
