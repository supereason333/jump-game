extends Control

@onready var mult:Label = $Mult
@onready var decimal:Label = $Mult/Control/Decimal
@onready var add_label:Label = $Add

var labels:Array[Label]
var velocities:PackedVector2Array

func _ready() -> void:
	Global.score_added.connect(_score_added)

func _process(delta: float) -> void:
	mult.text = "x%d" % Global.score_mult
	var split = str(Global.score_mult).split(".")
	if split.size() == 2:
		decimal.text = ".%4s" % (split[1].left(4))
	else:
		decimal.text = ".0000"

	for l in labels.size():
		labels[l].global_position += velocities[l]
		velocities[l].y += 3 * delta

func remove(label:Label) -> void:
	var l := labels.find(label)
	if l != -1:
		labels.remove_at(l)
		velocities.remove_at(l)

func _score_added(score:int) -> void:
	var new:Label = add_label.duplicate()
	new.show()
	new.text = "+%d" % score
	add_child(new)
	labels.append(new)
	velocities.append(Vector2(randf_range(-0.5, 0.5), -2))
	get_tree().create_tween().tween_property(new, "modulate:a", 0, 2).finished.connect(remove.bind(new))
