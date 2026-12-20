extends Node

var high_score := 0
var storm_max_dist := 20

var health := 5
var storm_height := -4.0
var world_height := 150.0
var max_height := 0.0
var world_seed := 1234
var level := 1
var score := 0:
	set(value):
		score = value
		if score > high_score:
			high_score = score

var world:World
