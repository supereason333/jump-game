extends Node3D
class_name World

@onready var roof:Node3D = $Roof
@onready var platforms:Node3D = $Platforms

var radius:float

func _ready() -> void:
	roof.position.y = Global.world_height
	radius = $Walls/WallMesh.mesh.top_radius
	generate_level(Global.world_seed)

func generate_level(_seed:int) -> void:
	var rand := RandomNumberGenerator.new()
	rand.seed = _seed
	var y := 10.0
	while y < Global.world_height - 20:
		var diff := rand.randf_range(3, 5)
		y += diff

		for p in randi_range(1, 3):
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
			var platform_size := Vector3(
				rand.randf_range(3, 6),
				rand.randf_range(2, 4),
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
