extends Node3D

@onready var spin:Node3D = $Node3D
@onready var mesh:MeshInstance3D = $Node3D/Mesh

var t := 0.0

func _physics_process(delta: float) -> void:
	spin.rotation.z += delta * 1
	mesh.rotation.y += delta * 0.4
	mesh.position.y = sin(t * 1.3) * 0.15
	t += delta
