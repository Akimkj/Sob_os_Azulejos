extends Control

func _ready() -> void:
	$BotaoJogar.pressed.connect(_on_botao_jogar_pressed)
	$BotaoSair.pressed.connect(_on_botao_sair_pressed)

func _on_botao_jogar_pressed() -> void:
	get_tree().change_scene_to_file("res://src/ui/introducao.tscn")

func _on_botao_sair_pressed() -> void:
	get_tree().quit()
