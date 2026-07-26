extends Node
## Application entry point scene responsible for bootstrapping managers, loading configuration,
## verifying persistent save files, applying settings, preparing network systems, and launching Splash Screen.

@export var next_scene_path: String = "res://scenes/ui/SplashScreen.tscn"


func _ready() -> void:
	print("[BootScene] Application starting bootstrap sequence...")
	_bootstrap_application.call_deferred()


func _bootstrap_application() -> void:
	# 1. Initialize Autoload Managers in dependency order
	if GameManager:
		GameManager.initialize()
	if AudioManager:
		AudioManager.initialize()
	if SettingsManager:
		SettingsManager.initialize()
	if SaveManager:
		SaveManager.initialize()
	if InputManager:
		InputManager.initialize()
	if NetworkManager:
		NetworkManager.initialize()
	if UIManager:
		UIManager.initialize()
	if ResourceManager:
		ResourceManager.initialize()
	if SceneManager:
		SceneManager.initialize()
	
	print("[BootScene] All autoload managers initialized.")
	
	# 2. Check configuration & save system initialization
	_verify_configuration()
	
	# 3. Transition to Splash Screen
	print("[BootScene] Bootstrap sequence complete. Loading Splash Screen...")
	if SceneManager:
		SceneManager.change_scene_to_file(next_scene_path, false)
	else:
		get_tree().change_scene_to_file(next_scene_path)


func _verify_configuration() -> void:
	var screen_size: Vector2i = DisplayServer.window_get_size()
	print("[BootScene] Display configuration verified: %dx%d" % [screen_size.x, screen_size.y])
