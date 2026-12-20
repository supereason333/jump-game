extends Node3D
class_name World

const ORB_THING:PackedScene = preload("uid://bynjtiidybqg1")
const HEAL_TARGET:PackedScene = preload("uid://bygae1bx87r1b")
const SCORE_TARGET:PackedScene = preload("uid://b2rp1q7vrksvk")
const MULT_TARGET:PackedScene = preload("uid://b3ablhthcoxxx")

@onready var roof:Node3D = $Roof
@onready var platforms:Node3D = $Platforms
@onready var entities:Node3D = $Entities
@onready var player:Player = $Player
@onready var targets:Node3D = $Targets

@onready var pre_ring:Node3D = $Prebuilt/Ring
@onready var pre_monkey:Node3D = $Prebuilt/Monkey
@onready var pre_sphere:Node3D = $Prebuilt/Sphere
@onready var pre_slime:Node3D = $Prebuilt/Slime
@onready var pre_diamond:Node3D = $Prebuilt/Diamond

var radius:float

var target_spawns:PackedVector3Array
var target_spawn_type:PackedInt32Array
var target_spawn_cur := 0
var target_all_spawned := false

var enemy_spawns:PackedVector3Array
var spawn_cur := 0
var all_spawned := false

func _ready() -> void:
	BgmMngr.start()
	Global.world = self
	roof.position.y = Global.world_height
	radius = $Walls/WallMesh.mesh.top_radius
	generate_level(Global.world_seed)

func generate_level(_seed:int) -> void:
	var rand := RandomNumberGenerator.new()
	rand.seed = _seed
	var y := 10.0
	var before_ring = rand.randf_range(40, 60)
	while y < Global.world_height - 20:
		var diff := rand.randf_range(3, 5)
		y += diff
		before_ring -= diff

		if before_ring <= 0:
			var ring:Node3D = pre_ring.duplicate()
			ring.position = Vector3(0, y, 0)
			before_ring = rand.randf_range(40, 60)
			platforms.add_child(ring)
			y += 3
			continue

		for p in rand.randi_range(1, 3):
			var c := randf()
			if c <= 0.04:	# monkey shape
				var monkey := pre_monkey.duplicate()
				var r := radius * sqrt(rand.randf())
				var theta := rand.randf_range(0, TAU)
				var offset := Vector2(0, -1).rotated(theta) * r * 0.8
				monkey.position = Vector3(
					offset.x,
					y,
					offset.y
				)
				monkey.scale *= rand.randf_range(1, 2)
				monkey.rotation.x += rand.randf_range(0, TAU)
				monkey.rotation.y += rand.randf_range(0, TAU)
				platforms.add_child(monkey)
			elif c <= 0.06:
				var sphere:Node3D = pre_sphere.duplicate()
				var r := radius * sqrt(rand.randf())
				var theta := rand.randf_range(0, TAU)
				var offset := Vector2(0, -1).rotated(theta) * r
				sphere.position = Vector3(
					offset.x,
					y,
					offset.y
				)
				sphere.scale *= rand.randf_range(2, 3)
				platforms.add_child(sphere)
			elif c <= 0.1:
				var slime:Node3D = pre_slime.duplicate()
				var r := radius * sqrt(rand.randf())
				var theta := rand.randf_range(0, TAU)
				var offset := Vector2(0, -1).rotated(theta) * r * 0.5
				slime.position = Vector3(
					offset.x,
					y,
					offset.y
				)
				platforms.add_child(slime)
			elif c <= 0.3:
				var diamond:Node3D = pre_diamond.duplicate()
				var r := radius * sqrt(rand.randf())
				var theta := rand.randf_range(0, TAU)
				var offset := Vector2(0, -1).rotated(theta) * r * 0.8
				diamond.position = Vector3(
					offset.x,
					y,
					offset.y
				)
				var s = rand.randf_range(2, 4)
				diamond.scale *= s
				diamond.mass *= s
				diamond.rotation.x += rand.randf_range(0, TAU)
				diamond.rotation.y += rand.randf_range(0, TAU)
				platforms.add_child(diamond)
			else:	# box shape
				var r := radius * sqrt(rand.randf())
				var theta := rand.randf_range(0, TAU)
				var offset := Vector2(0, -1).rotated(theta) * r
				var meshinstance := MeshInstance3D.new()
				meshinstance.position = Vector3(
					offset.x,
					y,
					offset.y
				)
				meshinstance.rotation.y = rand.randf_range(0, TAU)
				meshinstance.rotation.x += rand.randf_range(-0.4, 0.4)
				meshinstance.rotation.z += rand.randf_range(-0.4, 0.4)
				var platform_size := Vector3(
					rand.randf_range(3, 6),
					rand.randf_range(0.5, 2),
					rand.randf_range(3, 6)
				)
				var mesh := BoxMesh.new()
				mesh.size = platform_size
				meshinstance.mesh = mesh
				platforms.add_child(meshinstance)
				var static_body := StaticBody3D.new()
				var shape := BoxShape3D.new()
				var collision_shape := CollisionShape3D.new()
				shape.size = platform_size
				collision_shape.shape = shape
				meshinstance.add_child.call_deferred(static_body)
				static_body.add_child.call_deferred(collision_shape)

	# generate enemies:
	var enemy_y := 70.0
	while enemy_y < Global.world_height - 100:
		enemy_y += rand.randf_range(18, 24)

		for i in randi_range(1, 3):
			var r := radius * sqrt(rand.randf())
			var theta := rand.randf_range(0, TAU)
			var offset := Vector2(0, -1).rotated(theta) * r
			enemy_spawns.append(Vector3(
				offset.x,
				enemy_y,
				offset.y
			))

	spawn_cur = 0
	if enemy_spawns.is_empty():
		all_spawned = true

	# generate targets
	var target_y := 50.0
	while target_y < Global.world_height - 100:
		target_y += rand.randf_range(25, 50)

		var r := radius * sqrt(rand.randf()) * 0.8
		var theta := rand.randf_range(0, TAU)
		var offset := Vector2(0, -1).rotated(theta) * r
		target_spawns.append(Vector3(
			offset.x,
			target_y,
			offset.y
		))

		var type := rand.randf()
		if type <= 0.1:
			target_spawn_type.append(0)	# heal
		elif type <= 0.4:
			target_spawn_type.append(1)	# score
		else:
			target_spawn_type.append(2)	# mult

	target_spawn_cur = 0
	if target_spawns.is_empty():
		target_all_spawned = true


func add_projectile(projectile:Node3D, lifetime:float = 10.0) -> void:
	get_tree().create_timer(lifetime).timeout.connect(projectile.queue_free)
	$Projectiles.add_child(projectile)

func _physics_process(_delta: float) -> void:
	if !all_spawned and player.position.y >= enemy_spawns[spawn_cur].y - 70:
		var orb:Node3D = ORB_THING.instantiate()
		orb.position = enemy_spawns[spawn_cur]
		entities.add_child(orb)
		spawn_cur += 1
		if spawn_cur >= enemy_spawns.size():
			all_spawned = true

	if !target_all_spawned and player.position.y >= target_spawns[target_spawn_cur].y - 70:
		var target:Node3D
		if target_spawn_type[target_spawn_cur] == 0:
			target = HEAL_TARGET.instantiate()
		elif target_spawn_type[target_spawn_cur] == 1:
			target = SCORE_TARGET.instantiate()
		else:
			target = MULT_TARGET.instantiate()

		target.position = target_spawns[target_spawn_cur]
		targets.add_child(target)
		target_spawn_cur += 1
		if spawn_cur >= target_spawns.size():
			target_all_spawned = true
