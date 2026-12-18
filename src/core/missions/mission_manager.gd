extends Node

signal clues_progress_updated(found: int, total: int)
signal all_clues_found
signal key_collected

const TOTAL_CLUES: int = 4
const KEY_NODE_PATH: NodePath = ^"KeyItem"
const MAX_SCENE_BIND_ATTEMPTS: int = 5

var found_clues: Array[String] = []
var all_clues_collected: bool = false
var has_key: bool = false

var objective_label: Label = null
var progress_label: Label = null
var progress_bar: ProgressBar = null
var key_item: Node2D = null
var mission_canvas: CanvasLayer = null

var _bind_request_id: int = 0


func _ready() -> void:
	EventBus.clue_found.connect(register_clue)
	EventBus.round_started.connect(_on_round_started)
	EventBus.game_state_changed.connect(_on_game_state_changed)
	_create_mission_panel()
	_update_panel()

	var active_scene: Node = get_tree().current_scene
	if active_scene != null:
		_bind_scene(active_scene)
	else:
		_bind_request_id += 1
		_wait_and_bind_scene(_bind_request_id, null)


func register_clue(clue_id: String) -> void:
	if all_clues_collected or found_clues.has(clue_id):
		return

	found_clues.append(clue_id)
	clues_progress_updated.emit(found_clues.size(), TOTAL_CLUES)

	if found_clues.size() >= TOTAL_CLUES:
		all_clues_collected = true
		all_clues_found.emit()
		_show_key()

	_update_panel()


func collect_key() -> void:
	if not all_clues_collected or has_key:
		return

	has_key = true
	key_collected.emit()
	_update_panel()


func reset_missions() -> void:
	found_clues.clear()
	all_clues_collected = false
	has_key = false
	key_item = null
	_update_panel()


func hide_mission_panel() -> void:
	if mission_canvas != null:
		mission_canvas.hide()


func _on_round_started(_level_path: String) -> void:
	var previous_scene: Node = get_tree().current_scene
	reset_missions()
	hide_mission_panel()
	_bind_request_id += 1
	_wait_and_bind_scene(_bind_request_id, previous_scene)


func _on_game_state_changed(new_state: int) -> void:
	if new_state == GameManager.GameState.MAIN_MENU:
		_bind_request_id += 1
		reset_missions()
		hide_mission_panel()


func _wait_and_bind_scene(request_id: int, previous_scene: Node) -> void:
	for _attempt: int in range(MAX_SCENE_BIND_ATTEMPTS):
		await get_tree().process_frame
		if request_id != _bind_request_id:
			return
		var active_scene: Node = get_tree().current_scene
		if active_scene != null and active_scene != previous_scene:
			_bind_scene(active_scene)
			return
	if request_id == _bind_request_id:
		_bind_scene(get_tree().current_scene)


func _bind_scene(active_scene: Node) -> void:
	if active_scene == null:
		key_item = null
		hide_mission_panel()
		return

	key_item = active_scene.get_node_or_null(KEY_NODE_PATH) as Node2D
	if key_item == null:
		hide_mission_panel()
		return

	if not all_clues_collected:
		key_item.hide()

	if mission_canvas != null:
		mission_canvas.show()
	_update_panel()


func _create_mission_panel() -> void:
	mission_canvas = CanvasLayer.new()
	mission_canvas.layer = 10
	mission_canvas.hide()
	add_child(mission_canvas)

	var panel: PanelContainer = PanelContainer.new()
	panel.position = Vector2(20.0, 20.0)
	panel.custom_minimum_size = Vector2(270.0, 100.0)
	mission_canvas.add_child(panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 12)
	margin.add_theme_constant_override(&"margin_right", 12)
	margin.add_theme_constant_override(&"margin_top", 10)
	margin.add_theme_constant_override(&"margin_bottom", 10)
	panel.add_child(margin)

	var content: VBoxContainer = VBoxContainer.new()
	content.add_theme_constant_override(&"separation", 6)
	margin.add_child(content)

	var title: Label = Label.new()
	title.text = "OBJETIVO"
	title.add_theme_font_size_override(&"font_size", 16)
	content.add_child(title)

	objective_label = Label.new()
	objective_label.add_theme_font_size_override(&"font_size", 14)
	content.add_child(objective_label)

	progress_label = Label.new()
	progress_label.add_theme_font_size_override(&"font_size", 12)
	content.add_child(progress_label)

	progress_bar = ProgressBar.new()
	progress_bar.max_value = TOTAL_CLUES
	progress_bar.show_percentage = false
	progress_bar.custom_minimum_size = Vector2(240.0, 8.0)
	content.add_child(progress_bar)


func _show_key() -> void:
	if is_instance_valid(key_item):
		key_item.show()


func _update_panel() -> void:
	if objective_label == null:
		return

	if not all_clues_collected:
		objective_label.text = "Encontre os 4 bilhetes espalhados pelo centro."
		progress_label.text = "Pistas encontradas: %d/%d" % [
			found_clues.size(),
			TOTAL_CLUES,
		]
		progress_bar.value = found_clues.size()
	elif not has_key:
		objective_label.text = "Procure a chave."
		progress_label.text = "Todas as pistas foram encontradas."
		progress_bar.value = TOTAL_CLUES
	else:
		objective_label.text = "Vá até a Fonte do Ribeirão."
		progress_label.text = "Chave encontrada."
		progress_bar.value = TOTAL_CLUES
