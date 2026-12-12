class_name MovementComponent
extends Node

@export var body: CharacterBody2D
@export var stats: CharacterMovementStats

func move(direction: Vector2, speed: float, delta: float) -> void:
	_apply_velocity(direction, speed, delta)
	body.move_and_slide()

func _apply_velocity(direction: Vector2, speed: float, delta: float) -> void:
	var target_velocity: Vector2 = direction * speed
	if direction != Vector2.ZERO:
		body.velocity = body.velocity.move_toward(target_velocity, stats.acceleration * delta)
	else:
		body.velocity = body.velocity.move_toward(Vector2.ZERO, stats.friction * delta)
