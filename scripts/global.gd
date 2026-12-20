extends Node

signal score_added(added:int)

var save_data:SaveData

var high_score := 0
var max_level := 1

var storm_max_dist := 20

var health := 5
var storm_height := -4.0
var world_height := 500.0
var max_height := 0.0
var world_seed := 1234
var level := 1:
	set(value):
		level = value
		if level > max_level:
			max_level = level
var score := 0:
	set(value):
		score = value
		if score > high_score:
			high_score = score

var world:World
var player:Player

var timer := 0.0

var score_mult := 1.0

func _process(delta: float) -> void:
	if score_mult > 1.0:
		score_mult -= (pow(score_mult - 1, 2) / 10 + 0.3) * delta
	else:
		score_mult = 1

func add_score(sco:int) -> void:
	score_added.emit(sco * score_mult)
	@warning_ignore("narrowing_conversion")
	score += sco * score_mult
