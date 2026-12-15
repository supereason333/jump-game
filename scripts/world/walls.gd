extends Node3D

@onready var player:Player = %Player


var wall_height:float

var last_region:int = 0

func _ready() -> void:
	for child in get_children():
		if child is StaticBody3D:
			var meshinstance:MeshInstance3D = child.get_child(0)
			var cyl_mesh:CylinderMesh = meshinstance.mesh
			wall_height = cyl_mesh.height
			break

func _physics_process(_delta: float) -> void:
	var y := player.global_position.y
	var region := int(((y / wall_height) * 2 + 1) / 2)
	if region != last_region:
		last_region = region
		position.y = region * wall_height
