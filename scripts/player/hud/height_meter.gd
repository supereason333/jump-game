@tool
extends Control

@onready var disp_label:Label = $Left/Height
@onready var indicator:Control = $HeightDispDraw
@onready var height_max_indicator:Control = $HeightMax
@onready var fail_depth_indicator:ColorRect = $FailDepth

var move_limits := 0.0
var player:Player
var disp_label_y := 0.0

func _ready() -> void:
	queue_redraw()
	if Engine.is_editor_hint():
		set_process(false)
		set_physics_process(false)
		return
	player = owner
	var max_label:Label = $Left/MaxHeight
	move_limits = maxf($Left/MinHeight.size.y, max_label.size.y)
	max_label.text = "%s m" % Global.world_height
	disp_label_y = disp_label.size.y / 2

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		set_process(false)
		set_physics_process(false)
		return
	indicator.position.y = size.y - clamp(player.position.y / Global.world_height * size.y, 0, size.y)
	height_max_indicator.position.y = size.y - clamp(Global.max_height / Global.world_height * size.y, 0, size.y)
	fail_depth_indicator.size.y = clamp(Global.storm_height / Global.world_height * size.y, 0, size.y)
	disp_label.position.y = size.y - clamp(player.position.y / Global.world_height * size.y + disp_label_y, move_limits * 2, size.y - move_limits)
	disp_label.text = "%0.1f m" % player.position.y

func _on_resized() -> void:
	queue_redraw()

func _draw() -> void:
	var segments = 10
	var segment_size := int(size.y / segments)
	draw_line(
		Vector2(size.x / 2, 0),
		Vector2(size.x / 2, size.y),
		Color.WHITE,
		2
	)
	for i in segments + 1:
		draw_line(
			Vector2(0, segment_size * i),
			Vector2(size.x, segment_size * i),
			Color.WHITE,
			2
		)
