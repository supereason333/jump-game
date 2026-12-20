extends Area3D

func _physics_process(delta: float) -> void:
	position += -self.basis.z * delta * 7

func _on_body_entered(body: Node3D) -> void:
	queue_free()
	if body is Player:
		body.health -= 1
