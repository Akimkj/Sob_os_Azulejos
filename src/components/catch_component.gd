class_name CatchComponent
extends Area2D

signal player_caught(player: Player)

func _ready() -> void:
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body is Player and not body.is_currently_hidden():
		player_caught.emit(body)
