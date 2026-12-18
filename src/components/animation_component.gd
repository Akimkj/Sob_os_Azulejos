class_name AnimationComponent
extends Node

@export var sprite: AnimatedSprite2D

var _last_direction: String = "down"


func update(direction: Vector2, movement_state: String, speed_scale: float = 1.0) -> void:
	var direction_name: String = _resolve_direction_name(direction)
	sprite.play(movement_state + "_" + direction_name)
	sprite.speed_scale = speed_scale


func stop() -> void:
	sprite.stop()


func _resolve_direction_name(direction: Vector2) -> String:
	if direction == Vector2.ZERO:
		return _last_direction
	var direction_name: String
	if absf(direction.x) > absf(direction.y):
		direction_name = "right" if direction.x > 0.0 else "left"
	else:
		direction_name = "down" if direction.y > 0.0 else "up"
	_last_direction = direction_name
	return direction_name
