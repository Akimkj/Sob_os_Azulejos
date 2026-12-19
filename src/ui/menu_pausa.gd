extends CanvasLayer

func _ready() -> void:
	$Botoes/BotaoContinuar.pressed.connect(_on_continuar_pressed)
	$Botoes/BotaoMenu.pressed.connect(_on_menu_pressed)
	$Botoes/BotaoSair.pressed.connect(_on_sair_pressed)

func _on_continuar_pressed() -> void:
	get_tree().paused = false
	get_parent().pausa_aberta = false
	queue_free()

func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://src/ui/menu_principal.tscn")

func _on_sair_pressed() -> void:
	get_tree().quit()
