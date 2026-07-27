class_name TrainingFacility01
extends Node3D
## Professional 120m x 120m Tactical Training Facility map for PRISM 4v4 Multiplayer.
##
## Includes: Central Warehouse, Two-Story Office Building, CQB Training Rooms,
## Watch Tower, Underground Tunnel, Storage Container Yard, Parking Area, Balcony,
## Loading Dock, Interactive Doors, and NavigationRegion3D.

@export var spawn_blue_team_primary: Marker3D
@export var spawn_red_team_primary: Marker3D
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
	var default_spawn: Vector3 = Vector3(-45, 1.5, 45) # Blue spawn courtyard corner
	if spawn_blue_team_primary:
		default_spawn = spawn_blue_team_primary.global_position
	
	if player_node:
		player_node.global_position = default_spawn
		print("[TrainingFacility01] Pre-instantiated Player3D placed at position: %s" % default_spawn)
		return
	
	if has_node("Player3D"):
		player_node = get_node("Player3D") as Player3D
		if player_node:
			player_node.global_position = default_spawn
		print("[TrainingFacility01] Found Player3D node at position: %s" % default_spawn)
		return
	
	if player_prefab:
		player_node = player_prefab.instantiate() as Player3D
		player_node.name = "Player3D"
		player_node.position = default_spawn
		add_child(player_node)
		print("[TrainingFacility01] Spawned Player3D at position: %s" % default_spawn)


func _return_to_main_menu() -> void:
	if SceneManager:
		SceneManager.change_scene_to_file(MAIN_MENU_SCENE_PATH, true)
	else:
		get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)
