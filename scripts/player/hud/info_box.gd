extends VBoxContainer

@onready var level:Label = $Level
@onready var score:Label = $Score

func _ready() -> void:
	level.text = str(Global.level)

func _process(_delta: float) -> void:
	score.text = "%07d" % Global.score
