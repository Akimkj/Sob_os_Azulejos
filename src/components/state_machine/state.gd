class_name State
extends Node

signal transition_requested(next_state_name: StringName)

var actor: Node

func enter(_previous_state_name: StringName) -> void:
	pass

func exit() -> void:
	pass

func physics_update(_delta: float) -> void:
	pass

func handle_event(_event_name: StringName, _payload: Variant) -> void:
	pass
