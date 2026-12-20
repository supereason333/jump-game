extends Area3D
class_name HitDetector

@export var damage := 1
@export var score := -1
@export var score_mult := -1.0

signal hit()

func detect() -> int:
	hit.emit()
	return damage
