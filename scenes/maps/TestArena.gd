class_name TestArena
extends Node3D
## Playable 3D Test Arena environment for testing player movement, slope handling, jumping, and camera collisions.

@export var player_spawn: Marker3D
@export var player_node: Player3D
@export var player_prefab: PackedScene = preload("res://scenes/player/Player3D.tscn")

const MAIN_MENU_SCENE_PATH: String = "res://scenes/ui/MainMenu.tscn"


func _ready() -> void:
	if GameManager:
		GameManager.change_state(GameManager.GameState.IN_GAME)
	
	_ensure_player_spawned()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_return_to_main_menu()


func _ensure_player_spawned() -> void:
	# If Player3D is pre-instantiated in scene tree, snap to spawn marker
	if player_node:
		if player_spawn:
			player_node.global_position = player_spawn.global_position
		print("[TestArena] Pre-instantiated Player3D initialized at position: %s" % player_node.global_position)
		return
	
	# Fallback runtime instantiation if Player3D is not in scene tree
	if has_node("Player3D"):
		player_node = get_node("Player3D") as Player3D
		if player_spawn and player_node:
			player_node.global_position = player_spawn.global_position
		print("[TestArena] Found Player3D in scene tree.")
		return
	
	if player_prefab:
		var spawn_pos: Vector3 = player_spawn.global_position if player_spawn else Vector3(0, 1.5, 0)
		player_node = player_prefab.instantiate() as Player3D
		player_node.name = "Player3D"
		player_node.position = spawn_pos
		add_child(player_node)
		print("[TestArena] Automatically spawned Player3D at position: %s" % spawn_pos)


func _return_to_main_menu() -> void:
	if SceneManager:
		SceneManager.change_scene_to_file(MAIN_MENU_SCENE_PATH, true)
	else:
		get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)
