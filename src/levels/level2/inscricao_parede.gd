extends Area2D

@export var controlador_objetivos: Node

func _ready() -> void:
	add_to_group("interactable")

func interact() -> void:
	if controlador_objetivos != null and controlador_objetivos.has_method("registrar_interacao_inscricao"):
		controlador_objetivos.registrar_interacao_inscricao()
