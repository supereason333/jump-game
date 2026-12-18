extends Node

@export var ring1:MeshInstance3D
@export var ring1_rotate:Node3D
@export var ring2:MeshInstance3D
@export var ring2_rotate:Node3D

@export var halo1:MeshInstance3D
@export var halo2:MeshInstance3D
@export var halo3:MeshInstance3D

@export var halo_curve:Curve

var halo_time := 0.0
var halo_period := 6.0

var halo1_offset := 0.0
var halo2_offset := 0.0
var halo3_offset := 0.0

func _ready() -> void:
	halo1_offset = halo1.position.y
	halo2_offset = halo2.position.y
	halo3_offset = halo3.position.y

func _physics_process(delta: float) -> void:
	ring1.rotation.y += 0.5 * delta
	ring1_rotate.rotation.y -= 1.3 * delta
	ring2.rotation.y -= 0.5 * delta
	ring2_rotate.rotation.y -= 1.6 * delta

	var x := halo_curve.sample(clamp(halo_time, 0, halo_period) / halo_period)

	halo1.position.y = halo1_offset - x * 0.06
	halo2.position.y = halo2_offset - x * 0.06
	halo3.position.y = halo3_offset - x * 0.06

	if halo_time >= halo_period:
		halo_time = 0

	halo_time += delta
