class_name InteractionComponent
extends Node

@export var detection_area: Area2D

var _nearby_interactables: Array[Area2D] = []

func _ready() -> void:
	detection_area.area_entered.connect(_on_detection_area_area_entered)
	detection_area.area_exited.connect(_on_detection_area_area_exited)

func try_interact() -> void:
	if _nearby_interactables.is_empty():
		return
	var closest: Area2D = _get_closest_interactable()
	if closest.has_method("interact"):
		closest.interact()

func _get_closest_interactable() -> Area2D:
	var closest: Area2D = _nearby_interactables[0]
	var closest_distance: float = detection_area.global_position.distance_to(closest.global_position)
	for interactable in _nearby_interactables:
		var distance: float = detection_area.global_position.distance_to(interactable.global_position)
		if distance < closest_distance:
			closest = interactable
			closest_distance = distance
	return closest

func _on_detection_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("interactable"):
		_nearby_interactables.append(area)

func _on_detection_area_area_exited(area: Area2D) -> void:
	_nearby_interactables.erase(area)
