class_name AnaSearchState
extends State

const ARRIVAL_THRESHOLD: float = 6.0

var _ana: AnaJansen

@onready var _give_up_timer: Timer = $GiveUpTimer


func _ready() -> void:
	_give_up_timer.one_shot = true
	_give_up_timer.timeout.connect(_on_give_up_timer_timeout)


func enter(_previous_state_name: StringName) -> void:
	_ana = actor as AnaJansen
	_give_up_timer.wait_time = _ana.stats.search_duration
	_give_up_timer.start()


func exit() -> void:
	_give_up_timer.stop()


func physics_update(delta: float) -> void:
	var target: Vector2 = _ana.get_last_known_player_position()
	if _ana.global_position.distance_to(target) > ARRIVAL_THRESHOLD:
		_ana.move_toward_point(target, _ana.stats.patrol_speed, delta)


func handle_event(event_name: StringName, payload: Variant) -> void:
	if event_name == &"player_spotted":
		_ana.set_last_known_player_position((payload as Player).global_position)
		transition_requested.emit(&"AnaChaseState")


func _on_give_up_timer_timeout() -> void:
	transition_requested.emit(&"AnaPatrolState")
