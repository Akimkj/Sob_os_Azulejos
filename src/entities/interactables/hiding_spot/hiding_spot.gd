class_name HidingSpot
extends Area2D

@export var spot_name: StringName = &"esconderijo"

func _ready() -> void:
	monitoring = false
	monitorable = true
