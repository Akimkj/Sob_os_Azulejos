class_name GameOverOverlay
extends CanvasLayer

const FADE_DURATION: float = 0.35
const RESTART_ACTION: StringName = &"restart_level"
const MENU_ACTION: StringName = &"return_to_menu"

var _is_active: bool = false
var _fade_tween: Tween = null

@onready var _root_control: Control = $RootControl
@onready var _aspect_container: AspectRatioContainer = $RootControl/AspectRatioContainer
@onready var _artwork_rect: TextureRect = $RootControl/AspectRatioContainer/ArtworkRect
@onready var _scream_player: AudioStreamPlayer = $ScreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	layer = 20
	visible = false
	_is_active = false
	_root_control.modulate.a = 0.0
	_sync_aspect_ratio()

	EventBus.game_over_confirmed.connect(_on_game_over_confirmed)
	EventBus.round_started.connect(_on_round_started)


func _unhandled_input(event: InputEvent) -> void:
	if not _is_active:
		return
	if event.is_action_pressed(RESTART_ACTION, false):
		_is_active = false
		get_viewport().set_input_as_handled()
		_stop_effects()
		GameManager.restart_current_level()
	elif event.is_action_pressed(MENU_ACTION, false):
		_is_active = false
		get_viewport().set_input_as_handled()
		_stop_effects()
		GameManager.go_to_main_menu()


func _exit_tree() -> void:
	_stop_effects()


func _on_game_over_confirmed() -> void:
	print("3) GameOverOverlay._on_game_over_confirmed disparou")
	_show_game_over()


func _on_round_started(_level_path: String) -> void:
	_hide_game_over()


func _show_game_over() -> void:
	if _is_active:
		return
	_is_active = true
	_kill_fade_tween()
	_root_control.modulate.a = 0.0
	visible = true

	_play_scream_once()

	_fade_tween = create_tween()
	_fade_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_fade_tween.set_trans(Tween.TRANS_SINE)
	_fade_tween.set_ease(Tween.EASE_OUT)
	_fade_tween.tween_property(_root_control, "modulate:a", 1.0, FADE_DURATION)


func _hide_game_over() -> void:
	_is_active = false
	_stop_effects()
	visible = false
	_root_control.modulate.a = 0.0


func _sync_aspect_ratio() -> void:
	if _artwork_rect.texture == null:
		return
	var tex_size: Vector2 = _artwork_rect.texture.get_size()
	if tex_size.y > 0.0:
		_aspect_container.ratio = tex_size.x / tex_size.y


func _play_scream_once() -> void:
	if _scream_player.stream == null:
		push_warning("GameOverOverlay: nenhum áudio atribuído em ScreamPlayer.")
		return
	_scream_player.stop()
	_scream_player.play()


func _stop_effects() -> void:
	_kill_fade_tween()
	if _scream_player != null:
		_scream_player.stop()


func _kill_fade_tween() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null
