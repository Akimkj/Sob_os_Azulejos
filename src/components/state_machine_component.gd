class_name StateMachineComponent
extends Node

signal state_changed(previous_state: StringName, next_state: StringName)

@export var actor: Node
@export var initial_state: State

var current_state: State


func _ready() -> void:
	for child in get_children():
		if child is State:
			child.actor = actor
			child.transition_requested.connect(_on_state_transition_requested)
	if initial_state != null:
		call_deferred("_initialize_state")


func _physics_process(delta: float) -> void:
	if current_state != null:
		current_state.physics_update(delta)


func dispatch_event(event_name: StringName, payload: Variant = null) -> void:
	if current_state != null:
		current_state.handle_event(event_name, payload)


func force_state(next_state: State) -> void:
	_change_state(next_state)


func _initialize_state() -> void:
	if current_state == null:
		_change_state(initial_state)


func _change_state(next_state: State) -> void:
	var previous_name: StringName = &""
	if current_state != null:
		previous_name = current_state.name
		current_state.exit()
	current_state = next_state
	current_state.enter(previous_name)
	state_changed.emit(previous_name, current_state.name)


func _on_state_transition_requested(next_state_name: StringName) -> void:
	var next_state: Node = get_node_or_null(NodePath(next_state_name))
	if next_state is State:
		_change_state(next_state)
