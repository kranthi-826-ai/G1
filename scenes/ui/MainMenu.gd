class_name MainMenu
extends Control
## AAA Main Menu screen featuring tactical sidebar navigation, player profile card, and seamless sub-screen overlays.

@export var play_btn: Button
@export var custom_room_btn: Button
@export var settings_btn: Button
@export var profile_btn: Button
@export var exit_btn: Button

@export var profile_card: Control
@export var version_label: Label

const TRAINING_FACILITY_SCENE_PATH: String = "res://scenes/maps/TrainingFacility01.tscn"
const LOBBY_SCENE_PATH: String = "res://scenes/lobby/LobbyUI.tscn"
const SETTINGS_SCENE_PATH: String = "res://scenes/settings/SettingsUI.tscn"


func _ready() -> void:
	if GameManager:
		GameManager.change_state(GameManager.GameState.MAIN_MENU)
	
	_connect_buttons()
	_animate_menu_entry()


func _connect_buttons() -> void:
	if play_btn:
		play_btn.pressed.connect(_on_play_pressed)
	if custom_room_btn:
		custom_room_btn.pressed.connect(_on_custom_room_pressed)
	if settings_btn:
		settings_btn.pressed.connect(_on_settings_pressed)
	if profile_btn:
		profile_btn.pressed.connect(_on_profile_pressed)
	if exit_btn:
		exit_btn.pressed.connect(_on_exit_pressed)


func _animate_menu_entry() -> void:
	modulate.a = 0.0
	var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 1.0, 0.4)


func _on_play_pressed() -> void:
	print("[MainMenu] Play button pressed. Launching TrainingFacility01 Tactical Compound...")
	if SceneManager:
		SceneManager.change_scene_to_file(TRAINING_FACILITY_SCENE_PATH, true)
	else:
		get_tree().change_scene_to_file(TRAINING_FACILITY_SCENE_PATH)


func _on_custom_room_pressed() -> void:
	print("[MainMenu] Custom Room button pressed. Navigating to Lobby...")
	if SceneManager:
		SceneManager.change_scene_to_file(LOBBY_SCENE_PATH, true)


func _on_settings_pressed() -> void:
	print("[MainMenu] Settings button pressed.")
	if SceneManager:
		SceneManager.change_scene_to_file(SETTINGS_SCENE_PATH, false)


func _on_profile_pressed() -> void:
	print("[MainMenu] Profile button pressed (Placeholder action).")


func _on_exit_pressed() -> void:
	print("[MainMenu] Exit button pressed. Quitting application...")
	get_tree().quit()
