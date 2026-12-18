class_name AnaChaseState
extends State

var _ana: AnaJansen

func enter(_previous_state_name: StringName) -> void:
	_ana = actor as AnaJansen
	_ana.play_detection_cue()

func physics_update(delta: float) -> void:
	var target: Vector2 = _ana.get_last_known_player_position()
	_ana.move_toward_point(target, _ana.stats.chase_speed, delta)

func handle_event(event_name: StringName, payload: Variant) -> void:
	if event_name == &"player_spotted":
		_ana.set_last_known_player_position((payload as Player).global_position)
	elif event_name == &"player_lost":
		transition_requested.emit(&"AnaSearchState")

func exit() -> void:
	_ana.stop_detection_cue()
