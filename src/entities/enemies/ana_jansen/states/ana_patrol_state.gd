class_name AnaPatrolState
extends State

const ARRIVAL_THRESHOLD: float = 6.0

var _patrol_points: Array[Vector2] = []
var _current_index: int = 0
var _ana: AnaJansen

func enter(_previous_state_name: StringName) -> void:
	_ana = actor as AnaJansen
	if _patrol_points.is_empty():
		_patrol_points = _ana.get_patrol_points()

func physics_update(delta: float) -> void:
	if _patrol_points.is_empty():
		return
	var target: Vector2 = _patrol_points[_current_index]
	_ana.move_toward_point(target, _ana.stats.patrol_speed, delta)
	if _ana.global_position.distance_to(target) <= ARRIVAL_THRESHOLD:
		_current_index = (_current_index + 1) % _patrol_points.size()

func handle_event(event_name: StringName, payload: Variant) -> void:
	if event_name == &"player_spotted":
		_ana.set_last_known_player_position((payload as Player).global_position)
		transition_requested.emit(&"AnaChaseState")
