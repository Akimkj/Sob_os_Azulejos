class_name RandomSoundComponent
extends Node

signal sound_played

@export var stats: RandomSoundStats
@export var audio_player: AudioStreamPlayer2D

var _is_active: bool = false

@onready var _timer: Timer = $Timer


func _ready() -> void:
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer_timeout)


func start() -> void:
	if _is_active:
		return
	_is_active = true
	_schedule_next_play()


func stop() -> void:
	_is_active = false
	_timer.stop()


func _schedule_next_play() -> void:
	_timer.wait_time = randf_range(stats.min_interval, stats.max_interval)
	_timer.start()


func _on_timer_timeout() -> void:
	if not _is_active:
		return
	audio_player.pitch_scale = randf_range(stats.pitch_min, stats.pitch_max)
	audio_player.play()
	sound_played.emit()
	_schedule_next_play()
