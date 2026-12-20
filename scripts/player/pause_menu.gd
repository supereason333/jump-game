extends CanvasLayer

@onready var volume_label:Label = $Control/VolumeLabel
@onready var master_label:Label = $Control/MasterVolume

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		visible = !visible
		if visible:
			get_tree().paused = true
			$Control.show()
			$ColorRect.show()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			get_tree().paused = false
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if event.is_action_pressed("pause_no_ui"):
		visible = !visible
		if visible:
			get_tree().paused = true
			$Control.hide()
			$ColorRect.hide()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			get_tree().paused = false
			$Control.show()
			$ColorRect.show()
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_return_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("uid://cnxyuc3d2v502")



func _volume_changed(value: float) -> void:
	if value <= -32:
		BgmMngr.volume = -100
		volume_label.text = "music volume: -inf"
	else:
		BgmMngr.volume = value
		volume_label.text = "music volume: %.1s" % value


func _master_volume_changed(value: float) -> void:
	if value <= -32:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), -100)
		volume_label.text = "master volume: -inf"
	else:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), value)
		volume_label.text = "master volume: %.1s" % value
