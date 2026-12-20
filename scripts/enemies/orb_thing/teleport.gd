extends EnemyBehaviour

var timer:float = 0.0

func _initialize() -> void:
    running_changed.connect(_on_running_changed)

func _on_running_changed(value:bool) -> void:
    if value:
        timer = 0.0
        enemy.teleport_charge_started.emit()

func _physics_process(delta:float) -> void:
    var e:Enemy = enemy
    e.brake()
    timer += delta
    if timer >= e.charge_time:
        e.teleport()
        parent.play_behaviour("Chase")
