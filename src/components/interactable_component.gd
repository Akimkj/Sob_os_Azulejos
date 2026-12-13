class_name InteractableComponent
extends Area2D

@export var document_text: String = ""

func _ready() -> void:
	add_to_group("interactable")

func interact() -> void:
	EventBus.document_interacted.emit(document_text)
