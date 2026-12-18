extends Node

## ana_spawn_position: Vector2 com o ponto onde Ana Jansen deve surgir, ou null
## quando o documento lido não é o gatilho da primeira aparição dela.
signal document_interacted(document_image: Texture2D, ana_spawn_position: Variant)
signal reading_screen_closed
signal ana_jansen_first_sighting_triggered(spawn_position: Vector2, target_player: Player)
signal clue_found(clue_id: String)
signal game_over_triggered
signal game_state_changed(new_state: int)
signal round_started(level_path: String)
signal game_over_confirmed
