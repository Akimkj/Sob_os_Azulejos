class_name SeekMovementComponent
extends Node

@export var body: CharacterBody2D

func move_towards(target_position: Vector2, speed: float, _delta: float) -> Vector2:
	var direction: Vector2 = Vector2.ZERO
	if body.global_position.distance_to(target_position) > 1.0:
		direction = body.global_position.direction_to(target_position)
	body.velocity = direction * speed
	body.move_and_slide()
	return direction
