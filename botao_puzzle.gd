extends Area2D

@export var botao_id: int = 1
@export var puzzle: Node2D
@export var conta_para_puzzle: bool = true
@export var permitir_repetir_som: bool = true

@export_group("Visual (Sala 1)")
@export var sprite_aceso: Texture2D

@export_group("Som (Sala 2)")
@export var feedback_por_som: bool = false
@export var som_botao: AudioStreamPlayer2D
@export var pitch_base: float = 1.0
@export var variacao_pitch: float = 0.08
@export var volume_db_ativo: float = -2.0

var ja_apertou: bool = false

func _ready() -> void:
	add_to_group("interactable")

func interact() -> void:
	if ja_apertou and not permitir_repetir_som:
		return

	var primeira_vez := not ja_apertou
	ja_apertou = true

	if feedback_por_som:
		_tocar_som_indicativo()
	elif primeira_vez:
		_aplicar_feedback_visual()

	if conta_para_puzzle and primeira_vez and puzzle != null and puzzle.has_method("registrar_botao"):
		puzzle.registrar_botao(botao_id)

func _aplicar_feedback_visual() -> void:
	if has_node("Sprite2D") and sprite_aceso != null:
		$Sprite2D.texture = sprite_aceso
	else:
		modulate = Color(0.6, 1.0, 0.9)

	if puzzle != null and puzzle.has_method("registrar_botao"):
		puzzle.registrar_botao(botao_id)
func _tocar_som_indicativo() -> void:
	if som_botao == null or som_botao.stream == null:
		return
	som_botao.volume_db = volume_db_ativo
	som_botao.pitch_scale = pitch_base + randf_range(-variacao_pitch, variacao_pitch)
	som_botao.play()
