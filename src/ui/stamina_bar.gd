class_name StaminaBar
extends Control

@export var player: Player

@onready var _progress_bar: ProgressBar = %ProgressBar


func _ready() -> void:
	player.stamina_changed.connect(_on_stamina_changed)
	player.stamina_depleted.connect(_on_stamina_depleted)
	player.stamina_restored.connect(_on_stamina_restored)
	_on_stamina_changed(player.get_current_stamina(), player.get_max_stamina())


func _on_stamina_changed(current_stamina: float, max_stamina: float) -> void:
	_progress_bar.max_value = max_stamina
	_progress_bar.value = current_stamina


func _on_stamina_depleted() -> void:
	modulate = Color(1, 0.4, 0.4)


func _on_stamina_restored() -> void:
	modulate = Color(1, 1, 1)
