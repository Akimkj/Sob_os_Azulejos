extends CanvasLayer


@export var image_rect: TextureRect
func _ready() -> void:
	hide()
	EventBus.document_interacted.connect(_on_document_interacted)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("interact"):
		_close()
		get_viewport().set_input_as_handled()

func _on_document_interacted(document_image: Texture2D, _ana_spawn_position: Variant = null) -> void:
	image_rect.texture = document_image
	show()

func _close() -> void:
	hide()
	EventBus.reading_screen_closed.emit()
