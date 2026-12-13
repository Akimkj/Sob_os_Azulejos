class_name Player
extends CharacterBody2D

signal stamina_changed(current_stamina: float, max_stamina: float)
signal stamina_depleted
signal stamina_restored

var _input_direction: Vector2 = Vector2.ZERO
var _is_running: bool = false

@onready var _movement_component: MovementComponent = $MovementComponent
@onready var _stamina_component: StaminaComponent = $StaminaComponent
@onready var _animation_component: AnimationComponent = $AnimationComponent

func _ready() -> void:
	_stamina_component.stamina_changed.connect(_on_stamina_component_stamina_changed)
	_stamina_component.stamina_depleted.connect(_on_stamina_component_stamina_depleted)
	_stamina_component.stamina_restored.connect(_on_stamina_component_stamina_restored)

func _physics_process(delta: float) -> void:
	_input_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	_update_stamina_state(delta)
	var current_speed: float = _movement_component.stats.run_speed if _is_running else _movement_component.stats.move_speed
	_movement_component.move(_input_direction, current_speed, delta)
	_update_animation()

func _update_stamina_state(delta: float) -> void:
	var wants_to_run: bool = Input.is_action_pressed("run") and _input_direction != Vector2.ZERO
	if wants_to_run and _stamina_component.has_stamina():
		_is_running = true
		_stamina_component.drain(delta)
	else:
		_is_running = false
		_stamina_component.recover(delta)
		
func _update_animation() -> void:
	var movement_state: String = "idle"
	if _input_direction != Vector2.ZERO:
		movement_state = "run" if _is_running else "walk"
	_animation_component.update(_input_direction, movement_state)

func _on_stamina_component_stamina_changed(current_stamina: float, max_stamina: float) -> void:
	stamina_changed.emit(current_stamina, max_stamina)

func _on_stamina_component_stamina_depleted() -> void:
	stamina_depleted.emit()

func _on_stamina_component_stamina_restored() -> void:
	stamina_restored.emit()
