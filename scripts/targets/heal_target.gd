extends StaticBody3D

func _on_hit_detector_hit() -> void:
	Global.player.health += 1
	queue_free()
