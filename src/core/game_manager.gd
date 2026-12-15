extends Node

func _ready() -> void:
	EventBus.game_over_triggered.connect(_on_game_over_triggered)

func _on_game_over_triggered() -> void:
	get_tree().reload_current_scene()
