extends Node2D

signal azulejo_liberado

@export var total_botoes: int = 3
@export var azulejo_node: Node2D
@export var audio_player: AudioStreamPlayer2D
@export var som_como_indicativo: bool = false

var botoes_ativados: Dictionary = {}
var resolvido: bool = false

func _ready() -> void:
	if azulejo_node != null:
		azulejo_node.visible = false
		_set_coleta_ativa(false)

func registrar_botao(botao_id: int) -> void:
	if resolvido:
		return
	if botoes_ativados.has(botao_id):
		return

	botoes_ativados[botao_id] = true
	_feedback_botao(botao_id)

	if botoes_ativados.size() >= total_botoes:
		resolvido = true
		await _mostrar_azulejo()
		azulejo_liberado.emit()

func _feedback_botao(botao_id: int) -> void:
	if audio_player == null or audio_player.stream == null:
		return
	var passo := botoes_ativados.size() - 1
	if som_como_indicativo:
		audio_player.pitch_scale = 1.0 + passo * 0.12 + randf_range(-0.04, 0.04)
	else:
		audio_player.pitch_scale = 1.0 + passo * 0.1
	audio_player.play()

func _mostrar_azulejo() -> void:
	if azulejo_node == null:
		return

	azulejo_node.visible = true
	azulejo_node.modulate.a = 0.0
	var pos_final := azulejo_node.position
	azulejo_node.position.y += 10.0

	var tween := create_tween().set_parallel(true)
	tween.tween_property(azulejo_node, "modulate:a", 1.0, 0.45)
	tween.tween_property(azulejo_node, "position", pos_final, 0.45).set_trans(Tween.TRANS_SINE)
	await tween.finished

	_set_coleta_ativa(true)

func _set_coleta_ativa(ativa: bool) -> void:
	if azulejo_node == null:
		return
	for child in azulejo_node.get_children():
		if child.has_method("set_liberado"):
			child.set_liberado(ativa)
		elif child is Area2D:
			child.monitoring = ativa
			child.monitorable = ativa
