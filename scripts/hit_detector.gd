extends Area3D
class_name HitDetector

@export var damage := 1

signal hit()

func detect() -> int:
	hit.emit()
	return damage
