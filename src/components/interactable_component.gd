class_name InteractableComponent
extends Area2D

@export var document_image: Texture2D
@export var clue_id: String = ""
@export var is_key: bool = false


func _ready() -> void:
	add_to_group("interactable")


func interact() -> void:
	if is_key:
		MissionManager.collect_key()
		queue_free()
		return

	EventBus.document_interacted.emit(document_image)

	if clue_id != "":
		EventBus.clue_found.emit(clue_id)
