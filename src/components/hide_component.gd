class_name HideComponent
extends Node

signal hide_state_changed(is_hidden: bool)
signal hiding_availability_changed(is_available: bool)

var is_hidden: bool = false

var _nearby_spots: Array[HidingSpot] = []

func register_spot(spot: HidingSpot) -> void:
	if _nearby_spots.has(spot):
		return
	_nearby_spots.append(spot)
	if _nearby_spots.size() == 1:
		hiding_availability_changed.emit(true)

func unregister_spot(spot: HidingSpot) -> void:
	if not _nearby_spots.has(spot):
		return
	_nearby_spots.erase(spot)
	if _nearby_spots.is_empty():
		if is_hidden:
			_set_hidden(false)
		hiding_availability_changed.emit(false)

func try_toggle_hide() -> void:
	if is_hidden:
		_set_hidden(false)
	elif can_hide():
		_set_hidden(true)

func can_hide() -> bool:
	return not _nearby_spots.is_empty()

func _set_hidden(value: bool) -> void:
	is_hidden = value
	hide_state_changed.emit(is_hidden)
