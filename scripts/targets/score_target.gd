extends StaticBody3D

func _on_hit_detector_hit() -> void:
	queue_free()
