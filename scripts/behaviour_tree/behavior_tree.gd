extends Behaviour
class_name BehaviourTree

signal behaviour_changed(from:String, to:String)

@export var default_behaviour:Behaviour = null
@export var root:Node = null
@export var play_default_on_run:bool = false

var current_behaviour:Behaviour = null

var queued_behaviour:String

func _ready() -> void:
	running_changed.connect(__on_running_changed)
	if default_behaviour == null:
		var c = get_child(0)
		if c is Behaviour:
			default_behaviour = c
		if !default_behaviour:
			printerr("BehaviourTree has no behaviours")
			return
		else:
			printerr("Default behaviour is null, defaulting to first behaviour")
	var p:Node = get_parent()
	if p is BehaviourTree:
		parent = p
	else:
		running = true
		if !root:
			printerr("BehaviourTree has no root!")
		behaviour_tree_init()
	if default_behaviour:
		play_default_behaviour()

# Funciton when root tree node ready called down the tree again
func behaviour_tree_init():
	for child in get_children():
		if child is BehaviourTree:
			child.root = root
			child.behaviour_tree_init()

func __on_running_changed(value:bool):
	if play_default_on_run:
		if value:
			play_default_behaviour()
		else:
			current_behaviour.running = false
	else:
		if current_behaviour:
			current_behaviour.running = value

func play_behaviour(behaviour_name:String):
	if current_behaviour:
		if behaviour_name == current_behaviour.name and current_behaviour.running:
			return
	if !queued_behaviour:
		call_deferred("deferred_play_behaviour")
	queued_behaviour = behaviour_name

func deferred_play_behaviour():
	var new_behaviour:Behaviour = find_child(queued_behaviour, false)
	if new_behaviour == current_behaviour and current_behaviour.running:
		return
	if new_behaviour == null:
		printerr("Behaviour " + queued_behaviour + " does not exist!")
		if default_behaviour != null:
			play_behaviour(default_behaviour.name)
			return
	queued_behaviour = ""
	var cb:String = "null"
	if current_behaviour:
		current_behaviour.running = false
		cb = current_behaviour.name
	new_behaviour.running = running
	current_behaviour = new_behaviour
	behaviour_changed.emit(cb, new_behaviour.name)

func play_default_behaviour():
	play_behaviour(default_behaviour.name)
