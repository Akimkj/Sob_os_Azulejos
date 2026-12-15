extends Area2D

@onready var sprite: Sprite2D = $Sprite2D

var opened := false


func _ready() -> void:
	add_to_group("interactable")


func interact() -> void:
	if opened:
		return

	if not MissionManager.has_key:
		print("Você precisa encontrar a chave.")
		return

	opened = true

	var textura_aberta = load("res://src/assets/portao/portao_aberto.png")

	if textura_aberta:
		sprite.texture = textura_aberta
		sprite.visible = true

	print("Portão aberto! Fase 1 concluída!")
