class_name DirectionalCollisionComponent
extends Node

@export var horizontal_shape: CollisionShape2D
@export var vertical_shape: CollisionShape2D

func set_enabled(value: bool) -> void:
	if not value:
		horizontal_shape.disabled = true
		vertical_shape.disabled = true
		return
	update(Vector2.DOWN)

func update(direction: Vector2) -> void:
	var wants_horizontal: bool = absf(direction.x) > absf(direction.y)
	horizontal_shape.disabled = not wants_horizontal
	vertical_shape.disabled = wants_horizontal
