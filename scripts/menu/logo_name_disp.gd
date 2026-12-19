extends Node3D

@onready var node3d:Node3D = $Node3D

func _physics_process(delta: float) -> void:
	node3d.rotation.x += delta * 0.3
	node3d.rotation.z -= delta * 0.5
