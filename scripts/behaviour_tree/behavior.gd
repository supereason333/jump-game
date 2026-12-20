extends Node
class_name Behaviour

signal running_changed(value:bool)

var parent:BehaviourTree
var running:bool = false :
	set(value):
		if running != value:
			set_process(value)
			set_physics_process(value)
			running = value
			running_changed.emit(value)
			#print("Behaviour " + name + " running set " + str(value))

func _ready() -> void:
	set_process(false)
	set_physics_process(false)
	running = false
	var p:Node = get_parent()
	if p is BehaviourTree:
		parent = p
	else:
		printerr("Orphaned Behaviour node, queue freeing!")
		queue_free()
	_initialize()

func _initialize():
	pass
