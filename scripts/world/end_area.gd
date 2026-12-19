extends Area3D

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		body.set_physics_process(false)
		body.set_process(false)
		Global.level += 1
		Global.storm_height = 0
		Global.max_height = 0
		Global.score += 100
		await get_tree().process_frame
		get_tree().change_scene_to_file("uid://bq12qxlbwqlyj")
