extends Node
## Root application shell scene for PRISM.
##
## Architectural role: Primary container for high-level state orchestration and sub-system initialization.


func _ready() -> void:
	print("[MainScene] Application main shell initialized.")
	if GameManager:
		GameManager.change_state(GameManager.GameState.MAIN_MENU)
	
	if SceneManager:
		SceneManager.change_scene_to_file("res://scenes/ui/MainMenu.tscn", false)
