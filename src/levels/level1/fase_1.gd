extends Node2D

var menu_pausa = preload("res://src/ui/menu_pausa.tscn")
var pausa_aberta = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not pausa_aberta:
		abrir_menu_pausa()

func abrir_menu_pausa() -> void:
	var menu = menu_pausa.instantiate()
	add_child(menu)
	pausa_aberta = true
	get_tree().paused = true
