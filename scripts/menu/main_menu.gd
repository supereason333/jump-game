extends Control

func _on_play_button_pressed() -> void:
	Global.level = 1
	Global.world_seed = randi()
	Global.max_height = 0
	Global.storm_height = -10
	Global.score = 0
	get_tree().change_scene_to_file("uid://bq12qxlbwqlyj")
