extends Control

@onready var mult:Label = $Mult
@onready var decimal:Label = $Mult/Control/Decimal
@onready var add_label:Label = $Add
@onready var timer:Timer = $HideTimer

func _ready() -> void:
	Global.score_added.connect(_score_added)

func _process(delta: float) -> void:
	mult.text = "x%d" % Global.score_mult
	var split = str(Global.score_mult).split(".")
	if split.size() == 2:
		decimal.text = ".%-04s" % (split[1].left(4))
	else:
		decimal.text = ".0000"

func _score_added(score:int) -> void:
	timer.start()
	add_label.show()
	add_label.text = "+%d" % score
