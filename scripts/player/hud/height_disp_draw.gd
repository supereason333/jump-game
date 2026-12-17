@tool
extends Control

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	draw_line(
		Vector2.ZERO,
		Vector2(size.x, 0),
		Color.WHITE,
		2
	)
	draw_line(
		Vector2(0, -5),
		Vector2(0, 5),
		Color.WHITE,
		2
	)
	draw_line(
		Vector2(size.x, -5),
		Vector2(size.x, 5),
		Color.WHITE,
		2
	)

func _on_resized() -> void:
	queue_redraw()
