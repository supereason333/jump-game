extends Area3D
class_name HitDetector

signal hit()

func detect() -> void:
	hit.emit()
