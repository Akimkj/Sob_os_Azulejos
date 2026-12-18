class_name PerceptionComponent
extends Area2D

signal player_spotted(player: Player)
signal player_lost

@export var check_interval: float = 0.2
@export var owner_body: CharacterBody2D

var _tracked_player: Player
var _has_player_lost: bool = true

@onready var _check_timer: Timer = $CheckTimer


func _ready() -> void:
	monitoring = true
	monitorable = false
	_check_timer.wait_time = check_interval
	_check_timer.timeout.connect(_on_check_timer_timeout)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_tracked_player = body
		_has_player_lost = true
		_check_timer.start()


func _on_body_exited(body: Node2D) -> void:
	if body == _tracked_player:
		_tracked_player = null
		_check_timer.stop()
		_emit_player_lost_once()


func _on_check_timer_timeout() -> void:
	if _tracked_player == null:
		return
	if _tracked_player.is_currently_hidden():
		_emit_player_lost_once()
		return
	if _has_line_of_sight_to(_tracked_player):
		_has_player_lost = false
		player_spotted.emit(_tracked_player)
	else:
		_emit_player_lost_once()


func _emit_player_lost_once() -> void:
	if _has_player_lost:
		return
	_has_player_lost = true
	player_lost.emit()


func _has_line_of_sight_to(target: Node2D) -> bool:
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(global_position, target.global_position)
	query.exclude = [owner_body.get_rid()]
	var result: Dictionary = space_state.intersect_ray(query)
	return result.is_empty() or result.get("collider") == target
