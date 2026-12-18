extends Node

signal clues_progress_updated(found: int, total: int)
signal all_clues_found
signal key_collected

const TOTAL_CLUES := 4

var found_clues: Array[String] = []
var all_clues_collected := false
var has_key := false

var objective_label: Label
var progress_label: Label
var progress_bar: ProgressBar
var key_item: Node2D
var mission_canvas: CanvasLayer


func _ready() -> void:
	EventBus.clue_found.connect(register_clue)
	key_item = get_tree().current_scene.get_node_or_null("KeyItem")
	_create_mission_panel()
	_update_panel()


func _create_mission_panel() -> void:
	mission_canvas = CanvasLayer.new()
	mission_canvas.layer = 10
	add_child(mission_canvas)

	var panel := PanelContainer.new()
	panel.position = Vector2(20, 20)
	panel.custom_minimum_size = Vector2(270, 100)
	mission_canvas.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 6)
	margin.add_child(content)

	var title := Label.new()
	title.text = "OBJETIVO"
	title.add_theme_font_size_override("font_size", 16)
	content.add_child(title)

	objective_label = Label.new()
	objective_label.add_theme_font_size_override("font_size", 14)
	content.add_child(objective_label)

	progress_label = Label.new()
	progress_label.add_theme_font_size_override("font_size", 12)
	content.add_child(progress_label)

	progress_bar = ProgressBar.new()
	progress_bar.max_value = TOTAL_CLUES
	progress_bar.show_percentage = false
	progress_bar.custom_minimum_size = Vector2(240, 8)
	content.add_child(progress_bar)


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


func _show_key() -> void:
	if key_item != null:
		key_item.show()


func collect_key() -> void:
	if not all_clues_collected or has_key:
		return

	has_key = true
	key_collected.emit()
	_update_panel()


func _update_panel() -> void:
	if objective_label == null:
		return

	if not all_clues_collected:
		objective_label.text = "Encontre os 4 bilhetes espalhados pelo centro."
		progress_label.text = "Pistas encontradas: %d/%d" % [
			found_clues.size(),
			TOTAL_CLUES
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


func hide_mission_panel() -> void:
	if mission_canvas != null:
		mission_canvas.hide()
