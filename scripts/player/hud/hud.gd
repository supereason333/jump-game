extends Control

@onready var fuel_indicator:ProgressBar = $FuelIndicator

var player:Player

func _ready() -> void:
	player = owner
	fuel_indicator.max_value = player.fly_fuel_max

func _process(_delta: float) -> void:
	fuel_indicator.value = player.fly_fuel
