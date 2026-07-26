class_name TacticalFacility
extends Node3D
## Tactical Indoor Training Facility map for PRISM.
##
## Contains 12 indoor tactical zones: Entrance, Central Hall, Long Corridor,
## Room A, Room B, Storage Room, Control Room, Upper Walkway, Staircase,
## Small Balcony, Blue Spawn, and Red Spawn.

@export var spawn_blue_team: Marker3D
@export var spawn_red_team: Marker3D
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
	var spawn_pos: Vector3 = spawn_blue_team.global_position if spawn_blue_team else Vector3(-25, 1.5, 15)
	
	if player_node:
		player_node.global_position = spawn_pos
		print("[TacticalFacility] Pre-instantiated Player3D placed at Blue Spawn: %s" % spawn_pos)
		return
	
	if has_node("Player3D"):
		player_node = get_node("Player3D") as Player3D
		if player_node:
			player_node.global_position = spawn_pos
		print("[TacticalFacility] Found Player3D node at Blue Spawn.")
		return
	
	if player_prefab:
		player_node = player_prefab.instantiate() as Player3D
		player_node.name = "Player3D"
		player_node.position = spawn_pos
		add_child(player_node)
		print("[TacticalFacility] Spawned Player3D at Blue Spawn: %s" % spawn_pos)


func _return_to_main_menu() -> void:
	if SceneManager:
		SceneManager.change_scene_to_file(MAIN_MENU_SCENE_PATH, true)
	else:
		get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)
