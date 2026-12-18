class_name AnaJansen
extends CharacterBody2D

@export var stats: AnaJansenStats

var _last_known_player_position: Vector2
var _is_active: bool = false

@onready var _state_machine: StateMachineComponent = %StateMachineComponent
@onready var _perception: PerceptionComponent = %PerceptionComponent
@onready var _catch: CatchComponent = %CatchComponent
@onready var _seek: NavigationMovementComponent = %NavigationMovementComponent
@onready var _animation_component: AnimationComponent = %AnimationComponent
@onready var _patrol_points_root: Node = %PatrolPoints
@onready var _detection_sound: AudioStreamPlayer2D = %DetectionSound
@onready var _random_scream: RandomSoundComponent = %RandomScreamComponent
@onready var _collision_shape: CollisionShape2D = %CollisionShape2D


func _ready() -> void:
	visible = false
	_collision_shape.disabled = true
	_state_machine.set_physics_process(false)
	_perception.monitoring = false
	_catch.monitoring = false
	_perception.player_spotted.connect(_on_player_spotted)
	_perception.player_lost.connect(_on_player_lost)
	_catch.player_caught.connect(_on_player_caught)
	EventBus.ana_jansen_first_sighting_triggered.connect(_on_first_sighting_triggered)


func get_patrol_points() -> Array[Vector2]:
	var points: Array[Vector2] = []
	for marker: Node in _patrol_points_root.get_children():
		if marker is Marker2D:
			points.append(marker.global_position)
	return points


func move_toward_point(target: Vector2, speed: float, delta: float) -> void:
	var direction: Vector2 = _seek.move_towards(target, speed, delta)
	if direction != Vector2.ZERO:
		_animation_component.update(direction, "move")


func set_last_known_player_position(position: Vector2) -> void:
	_last_known_player_position = position


func get_last_known_player_position() -> Vector2:
	return _last_known_player_position


func play_detection_cue() -> void:
	_detection_sound.play()


func stop_detection_cue() -> void:
	_detection_sound.stop()


func start_random_scream() -> void:
	_random_scream.start()


func stop_random_scream() -> void:
	_random_scream.stop()


func is_active() -> bool:
	return _is_active


func has_arrived_at_target() -> bool:
	return _seek.has_arrived()


func activate_at(spawn_position: Vector2, target_player: Player) -> void:
	global_position = spawn_position
	visible = true
	_collision_shape.disabled = false
	_is_active = true
	_state_machine.set_physics_process(true)
	_perception.monitoring = true
	_catch.monitoring = true
	set_last_known_player_position(target_player.global_position)
	_state_machine.force_state(_state_machine.get_node(^"AnaChaseState"))


func _on_player_spotted(player: Player) -> void:
	_state_machine.dispatch_event(&"player_spotted", player)


func _on_player_lost() -> void:
	_state_machine.dispatch_event(&"player_lost", null)


func _on_player_caught(_player: Player) -> void:
	EventBus.game_over_triggered.emit()


func _on_first_sighting_triggered(spawn_position: Vector2, target_player: Player) -> void:
	if _is_active:
		return
	activate_at(spawn_position, target_player)
