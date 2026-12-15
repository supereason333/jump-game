extends Node3D
class_name World

@onready var roof:Node3D = $Roof

func _ready() -> void:
	roof.position.y = 200
