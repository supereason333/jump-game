extends Control

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$ScoreLabel.text = "High score: %d, Level: %d" % [Global.high_score, Global.max_level]
	if Global.score:
		$LastScore.text = "Last: %d, %d" % [Global.score, Global.level]

func _on_play_button_pressed() -> void:
	Global.level = 1
	Global.world_seed = randi()
	Global.max_height = 0
	Global.storm_height = -10
	Global.score = 0
	Global.health = 5
	get_tree().change_scene_to_file("uid://bq12qxlbwqlyj")
