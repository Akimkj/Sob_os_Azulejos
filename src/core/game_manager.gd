extends Node

enum GameState {
	MAIN_MENU,
	PLAYING,
	GAME_OVER,
}

const FIRST_LEVEL_PATH: String = "res://src/levels/level1/fase_1.tscn"
const MAIN_MENU_PATH: String = "res://src/ui/main_menu/main_menu.tscn"

var current_state: GameState = GameState.MAIN_MENU
var current_level_path: String = ""
var _is_transitioning: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EventBus.game_over_triggered.connect(_on_game_over_triggered)

func enter_main_menu() -> void:
	current_level_path = ""
	get_tree().paused = false
	_set_state(GameState.MAIN_MENU)

func start_new_round(level_path: String = FIRST_LEVEL_PATH) -> void:
	_change_scene(level_path, GameState.PLAYING, true)

func restart_current_level() -> void:
	if _is_transitioning:
		return
	var target_path: String = current_level_path
	var active_scene: Node = get_tree().current_scene
	if active_scene != null and not active_scene.scene_file_path.is_empty():
		target_path = active_scene.scene_file_path
	if target_path.is_empty():
		target_path = FIRST_LEVEL_PATH

	_is_transitioning = true
	get_tree().paused = false

	var error: Error = get_tree().reload_current_scene()
	if error != OK:
		push_error("GameManager: erro %d ao reiniciar a cena atual." % error)
		_is_transitioning = false
		return

	current_level_path = target_path
	_set_state(GameState.PLAYING)
	EventBus.round_started.emit(target_path)

	await get_tree().process_frame
	_is_transitioning = false

func go_to_main_menu() -> void:
	current_level_path = ""
	_change_scene(MAIN_MENU_PATH, GameState.MAIN_MENU, false)

func _on_game_over_triggered() -> void:
	print("2) GameManager: state=%s transitioning=%s" % [current_state, _is_transitioning])
	if _is_transitioning or current_state == GameState.GAME_OVER:
		return
	var active_scene: Node = get_tree().current_scene
	if active_scene != null and active_scene.scene_file_path == MAIN_MENU_PATH:
		return
	get_tree().paused = true
	_set_state(GameState.GAME_OVER)
	EventBus.game_over_confirmed.emit()

func _change_scene(scene_path: String, next_state: GameState, emit_round_started: bool) -> void:
	if _is_transitioning:
		return
	if not ResourceLoader.exists(scene_path):
		push_error("GameManager: cena não encontrada em '%s'." % scene_path)
		return

	_is_transitioning = true
	get_tree().paused = false

	var error: Error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("GameManager: erro %d ao carregar '%s'." % [error, scene_path])
		_is_transitioning = false
		return

	_set_state(next_state)
	if emit_round_started:
		current_level_path = scene_path
		EventBus.round_started.emit(scene_path)

	await get_tree().process_frame
	_is_transitioning = false

func _set_state(new_state: GameState) -> void:
	if current_state == new_state:
		return
	current_state = new_state
	EventBus.game_state_changed.emit(new_state)
