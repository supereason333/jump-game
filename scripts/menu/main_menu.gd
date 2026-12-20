extends Control

func _ready() -> void:
	if !Global.save_data:
		if FileAccess.file_exists("user://save.tres"):
			Global.save_data = ResourceLoader.load("user://save.tres")
			Global.high_score = Global.save_data.high_score
			Global.max_level = Global.save_data.max_level
		else:
			Global.save_data = SaveData.new()
	else:
		Global.save_data.high_score = Global.high_score
		Global.save_data.max_level = Global.max_level
		ResourceSaver.save(Global.save_data, "user://save.tres")

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$ScoreLabel.text = "High score: %d, Level: %d" % [Global.high_score, Global.max_level]
	if Global.score:
		$LastScore.show()
		$LastScore.text = "Last: %d, %d, %s" % [Global.score, Global.level, Player.format_time(Global.timer)]

func _on_play_button_pressed() -> void:
	Global.level = 1
	Global.world_seed = randi()
	Global.max_height = 0
	Global.storm_height = -10
	Global.score = 0
	Global.health = 5
	Global.timer = 0
	get_tree().change_scene_to_file("uid://bq12qxlbwqlyj")
