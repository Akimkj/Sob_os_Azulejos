extends CanvasLayer


@export var image_rect: TextureRect
@onready var papel_audio: AudioStreamPlayer = $PapelAudio
func _ready() -> void:
	hide()
	EventBus.document_interacted.connect(_on_document_interacted)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("interact"):
		_close()
		get_viewport().set_input_as_handled()

func _on_document_interacted(document_image: Texture2D, _ana_spawn_position: Variant = null) -> void:
	image_rect.texture = document_image
	papel_audio.pitch_scale = 1.5
	papel_audio.play()
	show()

func _close() -> void:
	papel_audio.pitch_scale = 1.5
	papel_audio.play()
	hide()
	EventBus.reading_screen_closed.emit()
