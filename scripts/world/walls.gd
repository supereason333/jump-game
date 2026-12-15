extends Node3D

@onready var player:Player = %Player

var wall_height:float


var last_region:int = 0

func _ready() -> void:
	var radius:float
	var sides:float
	for child in get_children():
		if child is MeshInstance3D:
			var cyl_mesh:CylinderMesh = child.mesh
			wall_height = cyl_mesh.height
			radius = cyl_mesh.top_radius
			sides = cyl_mesh.radial_segments
			break

	radius = radius * cos(PI/sides)

	var static_body:StaticBody3D = $StaticBody3D
	for s in sides:
		var new:CollisionShape3D = CollisionShape3D.new()
		var bound_shape:WorldBoundaryShape3D = WorldBoundaryShape3D.new()
		var angle := s/sides * TAU + PI/sides
		bound_shape.plane = Plane(Vector3.FORWARD.rotated(Vector3.UP, angle), -radius)
		new.shape = bound_shape
		static_body.add_child.call_deferred(new)


func _physics_process(_delta: float) -> void:
	var y := player.global_position.y
	var region := int(((y / wall_height) * 2 + 1) / 2)
	if region != last_region:
		last_region = region
		position.y = region * wall_height
