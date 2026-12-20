extends EnemyBehaviour

func _physics_process(_delta:float) -> void:
	enemy.brake()
	if enemy.can_see_player:
		parent.play_behaviour("Chase")
