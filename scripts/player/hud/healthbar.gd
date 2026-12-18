extends HBoxContainer

var hearts:Array[Control]

func _ready() -> void:
	for child in get_children():
		hearts.append(child)

func _on_player_health_changed(health: int) -> void:
	for i in health:
		hearts[i].modulate = Color.WHITE
	for i in range(health, 5):
		hearts[i].modulate = Color.BLACK
