extends Node2D

@onready var _ana: AnaJansen = $AnaJansen
@onready var _player: Player = $Player
@onready var _ana_spawn_point: Marker2D = $AnaSpawnPoint


func _ready() -> void:
	_ana.activate_at(_ana_spawn_point.global_position, _player)
