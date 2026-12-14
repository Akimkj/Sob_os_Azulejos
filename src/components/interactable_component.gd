class_name InteractableComponent
extends Area2D

@export var document_image: Texture2D


func _ready() -> void:
	add_to_group("interactable")

func interact() -> void:
	EventBus.document_interacted.emit(document_image)
