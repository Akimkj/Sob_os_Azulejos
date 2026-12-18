class_name InteractableComponent
extends Area2D

@export var document_image: Texture2D
@export var clue_id: String = ""
@export var is_key: bool = false

## Preencha SOMENTE no único documento que deve revelar Ana Jansen pela
## primeira vez. Aponte para um Marker2D (ou qualquer Node2D) posicionado
## onde ela deve surgir na rua. Deixe vazio em todos os outros documentos.
@export var ana_spawn_point: Node2D


func _ready() -> void:
	add_to_group("interactable")


func interact() -> void:
	if is_key:
		MissionManager.collect_key()
		queue_free()
		return

	var ana_spawn_position: Variant = null
	if ana_spawn_point != null:
		ana_spawn_position = ana_spawn_point.global_position

	EventBus.document_interacted.emit(document_image, ana_spawn_position)

	if clue_id != "":
		EventBus.clue_found.emit(clue_id)
