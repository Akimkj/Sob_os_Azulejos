extends Node

signal objetivo_alterado(novo_objetivo: String)
signal inscricoes_inspecionadas

@export var objetivo_inicial := "Ler as páginas do diário de Ana Jansen"
@export var objetivo_galerias := "Explorar as galerias"
@export var objetivo_pos_inscricoes := "Encontrar os azulejos das galerias"

@export var layer_hud: int = 11

var _leu_diario := false
var _inspecionou_inscricoes := false

var _canvas: CanvasLayer
var _objective_label: Label
var _progress_label: Label


func _ready() -> void:
	if Engine.has_singleton("MissionManager") and MissionManager.has_method("hide_mission_panel"):
		MissionManager.hide_mission_panel()

	_criar_painel_fase_2()
	_aplicar_estado(objetivo_inicial, "Diário de Ana Jansen")

	if Engine.has_singleton("EventBus") and EventBus.has_signal("reading_screen_closed"):
		if not EventBus.reading_screen_closed.is_connected(_on_reading_screen_closed):
			EventBus.reading_screen_closed.connect(_on_reading_screen_closed)


func _criar_painel_fase_2() -> void:
	_canvas = CanvasLayer.new()
	_canvas.layer = layer_hud
	add_child(_canvas)

	var panel := PanelContainer.new()
	panel.position = Vector2(20, 20)
	panel.custom_minimum_size = Vector2(360, 96)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.07, 0.72)
	style.border_width_left = 0
	style.border_width_right = 0
	style.border_width_top = 0
	style.border_width_bottom = 0
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	_canvas.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	panel.add_child(content)

	var title := Label.new()
	title.text = "OBJETIVO"
	title.add_theme_font_size_override("font_size", 16)
	content.add_child(title)

	_objective_label = Label.new()
	_objective_label.add_theme_font_size_override("font_size", 14)
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_objective_label)

	_progress_label = Label.new()
	_progress_label.add_theme_font_size_override("font_size", 12)
	_progress_label.modulate = Color(0.85, 0.85, 0.88, 1.0)
	content.add_child(_progress_label)


func _on_reading_screen_closed() -> void:
	if _leu_diario:
		return
	_leu_diario = true
	_aplicar_estado(objetivo_galerias, "Procure inscrições na parede")


func registrar_interacao_inscricao() -> void:
	if _inspecionou_inscricoes:
		return
	_inspecionou_inscricoes = true
	_aplicar_estado(objetivo_pos_inscricoes, "Inscrição analisada")
	inscricoes_inspecionadas.emit()


func _aplicar_estado(texto: String, subtexto: String) -> void:
	if _objective_label != null:
		_objective_label.text = texto
	if _progress_label != null:
		_progress_label.text = subtexto
		_progress_label.visible = subtexto != ""
	objetivo_alterado.emit(texto)
