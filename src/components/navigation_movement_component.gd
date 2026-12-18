class_name NavigationMovementComponent
extends Node

@export var body: CharacterBody2D
@export var agent: NavigationAgent2D

func move_towards(target_position: Vector2, speed: float, _delta: float) -> Vector2:
	agent.target_position = target_position
	if agent.is_navigation_finished():
		body.velocity = Vector2.ZERO
		body.move_and_slide()
		return Vector2.ZERO
	var next_point: Vector2 = agent.get_next_path_position()
	var direction: Vector2 = body.global_position.direction_to(next_point)
	body.velocity = direction * speed
	body.move_and_slide()
	return direction
	
func has_arrived() -> bool:
	return agent.is_navigation_finished()
