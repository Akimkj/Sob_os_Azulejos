extends Area2D

signal azulejo_coletado(azulejo_id: String)

@export var azulejo_id: String = "azulejo_fase_2_botoes"
@export var clue_id: String = ""
@export var audio_coleta: AudioStreamPlayer2D

var liberado: bool = false
var ja_coletou: bool = false

func _ready() -> void:
	add_to_group("interactable")
	set_liberado(false)

func set_liberado(ativo: bool) -> void:
	liberado = ativo
	monitoring = ativo
	monitorable = ativo

func interact() -> void:
	if not liberado or ja_coletou:
		return
	ja_coletou = true

	if audio_coleta != null:
		audio_coleta.play()

	# Mantém compatibilidade com o EventBus da Fase 1 se você usar pistas/contadores
	if clue_id != "" and Engine.has_singleton("EventBus"):
		EventBus.clue_found.emit(clue_id)

	azulejo_coletado.emit(azulejo_id)

	# Esconde o pai (AzulejoReward) e desativa colisões antes de destruir
	set_liberado(false)
	var raiz := get_parent()
	if raiz != null:
		raiz.visible = false
	if audio_coleta != null and audio_coleta.stream != null:
		await audio_coleta.finished
	if raiz != null:
		raiz.queue_free()
	else:
		queue_free()
