extends Node

@export var lib:Array[AudioStream]

@onready var player:AudioStreamPlayer = $AudioStreamPlayer

var last_played := -1
var volume: float:
	set(value):
		player.volume_db = value
	get():
		return player.volume_db

func start() -> void:
	if player.playing: return
	next()

func stop() -> void:
	player.playing = false
	player.stream = null

func next() -> void:
	var n := randi_range(0, lib.size() -1)
	while n == last_played:
		n = randi_range(0, lib.size() -1)
	player.stream = lib[n]
	player.playing = true
