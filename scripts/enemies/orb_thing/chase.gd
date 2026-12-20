extends EnemyBehaviour

func _physics_process(_delta:float) -> void:
    var e:Enemy = enemy
    var target:Vector3
    if e.can_see_player:
        target = e.player.global_position
        if e.distance_to_player() <= e.attack_range:
            parent.play_behaviour("Attack")
            return
    elif e.has_last_seen:
        target = e.last_seen_position
        if e.global_position.distance_to(target) <= e.arrive_distance:
            e.has_last_seen = false
            parent.play_behaviour("Idle")
            return
    else:
        parent.play_behaviour("Idle")
        return
    e.face_towards(target)
    e.steer(e.direction_to(target) * e.move_speed)
