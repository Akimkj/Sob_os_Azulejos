extends CanvasLayer

signal puzzle_solved

@export var correct_order: Array[int] = [0, 1, 2] # IDs das 3 peças na ordem certa
@export var piece_textures: Array[Texture2D] = []

@onready var slots: Array[Button] = [
	$Painel/Slots/Slot0,
	$Painel/Slots/Slot1,
	$Painel/Slots/Slot2,
]
@onready var piece_buttons: Array[Button] = [
	$Painel/Pecas/Peca0,
	$Painel/Pecas/Peca1,
	$Painel/Pecas/Peca2,
]

var current_placement: Array[int] = [-1, -1, -1]
var is_open: bool = false

func _ready() -> void:
	visible = false
	for i in range(piece_buttons.size()):
		if i < piece_textures.size() and piece_textures[i] != null:
			piece_buttons[i].icon = piece_textures[i]
		piece_buttons[i].pressed.connect(_on_piece_pressed.bind(i))
	for s in range(slots.size()):
		slots[s].pressed.connect(_on_slot_cleared.bind(s))

func open_puzzle() -> void:
	_reset_slots()
	visible = true
	is_open = true
	get_tree().paused = true

func close_puzzle() -> void:
	visible = false
	is_open = false
	get_tree().paused = false

func _on_piece_pressed(piece_id: int) -> void:
	if not is_open:
		return
	if piece_id in current_placement:
		return # Evita colocar a mesma peça duas vezes
	var empty_idx := current_placement.find(-1)
	if empty_idx == -1:
		return

	current_placement[empty_idx] = piece_id
	slots[empty_idx].icon = piece_textures[piece_id]
	piece_buttons[piece_id].disabled = true

	if not (-1 in current_placement):
		_check_solution()

func _on_slot_cleared(slot_idx: int) -> void:
	var piece_id := current_placement[slot_idx]
	if piece_id == -1:
		return
	current_placement[slot_idx] = -1
	slots[slot_idx].icon = null
	piece_buttons[piece_id].disabled = false

func _check_solution() -> void:
	if current_placement == correct_order:
		is_open = false
		await get_tree().create_timer(0.35).timeout
		close_puzzle()
		puzzle_solved.emit()
	else:
		# Erro: flash curto + reset para o jogador tentar de novo
		for btn in slots:
			btn.modulate = Color(1.0, 0.35, 0.35)
		await get_tree().create_timer(0.35).timeout
		for btn in slots:
			btn.modulate = Color.WHITE
		_reset_slots()

func _reset_slots() -> void:
	current_placement = [-1, -1, -1]
	for btn in slots:
		btn.icon = null
		btn.modulate = Color.WHITE
	for btn in piece_buttons:
		btn.disabled = false
