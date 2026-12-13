class_name HidingDetectorComponent
extends Area2D

signal entered_hiding_zone(spot: HidingSpot)
signal exited_hiding_zone(spot: HidingSpot)

func _ready() -> void:
	monitoring = true
	monitorable = false
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

func _on_area_entered(area: Area2D) -> void:
	if area is HidingSpot:
		entered_hiding_zone.emit(area)

func _on_area_exited(area: Area2D) -> void:
	if area is HidingSpot:
		exited_hiding_zone.emit(area)
