extends MeshInstance3D

func _physics_process(_delta: float) -> void:
	if Global.storm_height <= 0:
		return
	if !visible: visible = true
	position.y = Global.storm_height
