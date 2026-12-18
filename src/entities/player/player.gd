class_name Player
extends CharacterBody2D

signal stamina_changed(current_stamina: float, max_stamina: float)
signal stamina_depleted
signal stamina_restored

@export var hidden_sprite_alpha: float = 0.35

var _input_direction: Vector2 = Vector2.ZERO
var _is_running: bool = false
var _is_reading: bool = false
var _pending_ana_spawn_position: Variant = null
var _has_triggered_ana_sighting: bool = false

@onready var _movement_component: MovementComponent = $MovementComponent
@onready var _stamina_component: StaminaComponent = $StaminaComponent
@onready var _animation_component: AnimationComponent = $AnimationComponent
@onready var _interaction_component: InteractionComponent = $InteractionComponent
@onready var _hide_component: HideComponent = %HideComponent
@onready var _hiding_detector: HidingDetectorComponent = %HidingDetectorComponent
@onready var _sprite: AnimatedSprite2D = %AnimatedSprite2D
@onready var passos_audio: AudioStreamPlayer = $PassosAudio
@onready var passos_timer: Timer = $PassosTimer


func _ready() -> void:
	passos_timer.timeout.connect(_on_passos_timer_timeout)
	_stamina_component.stamina_changed.connect(_on_stamina_component_stamina_changed)
	_stamina_component.stamina_depleted.connect(_on_stamina_component_stamina_depleted)
	_stamina_component.stamina_restored.connect(_on_stamina_component_stamina_restored)
	EventBus.document_interacted.connect(_on_document_interacted)
	EventBus.reading_screen_closed.connect(_on_reading_screen_closed)
	_hiding_detector.entered_hiding_zone.connect(_hide_component.register_spot)
	_hiding_detector.exited_hiding_zone.connect(_hide_component.unregister_spot)
	_hide_component.hide_state_changed.connect(_on_hide_state_changed)


func _physics_process(delta: float) -> void:
	if _is_reading:
		velocity = Vector2.ZERO
		_animation_component.update(Vector2.ZERO, "idle")
		passos_timer.stop()
		return

	_input_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	_update_stamina_state(delta)
	var current_speed: float = _movement_component.stats.run_speed if _is_running else _movement_component.stats.move_speed
	_movement_component.move(_input_direction, current_speed, delta)
	_update_animation()
	_update_footsteps()


func _unhandled_input(event: InputEvent) -> void:
	if _is_reading:
		return
	if event.is_action_pressed("interact"):
		_interaction_component.try_interact()
		get_viewport().set_input_as_handled()
	if event.is_action_pressed("hide"):
		_hide_component.try_toggle_hide()


func is_currently_hidden() -> bool:
	return _hide_component.is_hidden


func get_current_stamina() -> float:
	return _stamina_component.current_stamina


func get_max_stamina() -> float:
	return _stamina_component.stats.max_stamina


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


func _on_document_interacted(_document_image: Texture2D = null, ana_spawn_position: Variant = null) -> void:
	_is_reading = true
	if not _has_triggered_ana_sighting:
		_pending_ana_spawn_position = ana_spawn_position


func _on_reading_screen_closed() -> void:
	_is_reading = false
	if not _has_triggered_ana_sighting and _pending_ana_spawn_position != null:
		_has_triggered_ana_sighting = true
		EventBus.ana_jansen_first_sighting_triggered.emit(_pending_ana_spawn_position, self)
	_pending_ana_spawn_position = null


func _on_hide_state_changed(is_hidden: bool) -> void:
	_sprite.modulate.a = hidden_sprite_alpha if is_hidden else 1.0


func _on_stamina_component_stamina_changed(current_stamina: float, max_stamina: float) -> void:
	stamina_changed.emit(current_stamina, max_stamina)


func _on_stamina_component_stamina_depleted() -> void:
	stamina_depleted.emit()


func _on_stamina_component_stamina_restored() -> void:
	stamina_restored.emit()


func _update_footsteps() -> void:
	if _input_direction != Vector2.ZERO:
		var novo_tempo: float = 0.26 if _is_running else 0.55
		passos_audio.volume_db = -20.0

		if not is_equal_approx(passos_timer.wait_time, novo_tempo):
			passos_timer.wait_time = novo_tempo
			if not passos_timer.is_stopped():
				passos_timer.start()

		if passos_timer.is_stopped():
			_on_passos_timer_timeout()
			passos_timer.start()
	else:
		passos_timer.stop()


func _on_passos_timer_timeout() -> void:
	passos_audio.pitch_scale = randf_range(0.92, 1.08)
	passos_audio.play(0.15)
