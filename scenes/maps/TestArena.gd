class_name TestArena
extends Node3D
## 3D Test Arena environment for testing player movement, slope handling, jumping, and camera collisions.

@export var player_spawn: Marker3D
@export var player_prefab: PackedScene = preload("res://scenes/player/Player3D.tscn")

const MAIN_MENU_SCENE_PATH: String = "res://scenes/ui/MainMenu.tscn"


func _ready() -> void:
	if GameManager:
		GameManager.change_state(GameManager.GameState.IN_GAME)
	
	_spawn_player()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		_return_to_main_menu()


func _spawn_player() -> void:
	if not has_node("Player3D") and player_prefab:
		var spawn_pos: Vector3 = player_spawn.global_position if player_spawn else Vector3(0, 1.0, 0)
		var player: Node3D = player_prefab.instantiate() as Node3D
		player.name = "Player3D"
		player.position = spawn_pos
		add_child(player)


func _return_to_main_menu() -> void:
	if SceneManager:
		SceneManager.change_scene_to_file(MAIN_MENU_SCENE_PATH, true)
	else:
		get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)
