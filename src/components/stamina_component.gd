class_name StaminaComponent
extends Node

signal stamina_changed(current_stamina: float, max_stamina: float)
signal stamina_depleted
signal stamina_restored

@export var stats: StaminaStats

var current_stamina: float

var _regen_delay_timer: float = 0.0
var _was_depleted: bool = false

func _ready() -> void:
	current_stamina = stats.max_stamina
	stamina_changed.emit(current_stamina, stats.max_stamina)

func has_stamina() -> bool:
	return current_stamina > 0.0

func drain(delta: float) -> void:
	if current_stamina <= 0.0:
		return
	current_stamina = max(current_stamina - stats.drain_rate * delta, 0.0)
	_regen_delay_timer = stats.regen_delay
	stamina_changed.emit(current_stamina, stats.max_stamina)
	if current_stamina == 0.0 and not _was_depleted:
		_was_depleted = true
		stamina_depleted.emit()

func recover(delta: float) -> void:
	if current_stamina >= stats.max_stamina:
		return
	if _regen_delay_timer > 0.0:
		_regen_delay_timer = max(_regen_delay_timer - delta, 0.0)
		return
	var was_depleted_before: bool = _was_depleted
	current_stamina = min(current_stamina + stats.regen_rate * delta, stats.max_stamina)
	stamina_changed.emit(current_stamina, stats.max_stamina)
	if current_stamina >= stats.max_stamina and was_depleted_before:
		_was_depleted = false
		stamina_restored.emit()
