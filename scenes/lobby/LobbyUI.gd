class_name LobbyUI
extends Control
## Tactical Room Lobby interface managing team slots, player readiness, invite modals, and host start controls.

@export var room_code_label: Label
@export var ready_btn: Button
@export var start_btn: Button
@export var invite_btn: Button
@export var back_btn: Button

@export var alpha_team_container: VBoxContainer
@export var bravo_team_container: VBoxContainer

const TRAINING_FACILITY_SCENE_PATH: String = "res://scenes/maps/TrainingFacility01.tscn"
const MAIN_MENU_SCENE_PATH: String = "res://scenes/ui/MainMenu.tscn"

var _is_ready: bool = false
var _room_code: String = "PRISM-7777"


func _ready() -> void:
	if GameManager:
		GameManager.change_state(GameManager.GameState.LOBBY)
	
	_setup_room()
	_connect_signals()


func _setup_room() -> void:
	if room_code_label:
		room_code_label.text = "ROOM CODE: %s" % _room_code
	
	_populate_dummy_teams()


func _connect_signals() -> void:
	if ready_btn:
		ready_btn.pressed.connect(_on_ready_pressed)
	if start_btn:
		start_btn.pressed.connect(_on_start_pressed)
	if invite_btn:
		invite_btn.pressed.connect(_on_invite_pressed)
	if back_btn:
		back_btn.pressed.connect(_on_back_pressed)


func _on_ready_pressed() -> void:
	_is_ready = not _is_ready
	print("[LobbyUI] Player ready status changed to: %s" % _is_ready)
	if ready_btn:
		ready_btn.text = "UNREADY" if _is_ready else "READY"
		ready_btn.modulate = Color(0.0, 0.81, 0.79) if _is_ready else Color.WHITE


func _on_start_pressed() -> void:
	print("[LobbyUI] Host started match. Transitioning to TrainingFacility01 Tactical Compound...")
	if SceneManager:
		SceneManager.change_scene_to_file(TRAINING_FACILITY_SCENE_PATH, true)
	else:
		get_tree().change_scene_to_file(TRAINING_FACILITY_SCENE_PATH)


func _on_invite_pressed() -> void:
	print("[LobbyUI] Invite button pressed. Copying room code: %s" % _room_code)
	DisplayServer.clipboard_set(_room_code)


func _on_back_pressed() -> void:
	print("[LobbyUI] Returning to Main Menu...")
	if SceneManager:
		SceneManager.change_scene_to_file(MAIN_MENU_SCENE_PATH, true)
	else:
		get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)


func _populate_dummy_teams() -> void:
	# Populate team slot cards visually
	if alpha_team_container:
		_add_player_slot(alpha_team_container, "COMMANDER (HOST)", true, true)
		_add_player_slot(alpha_team_container, "VIPER_01", true, false)
		_add_player_slot(alpha_team_container, "EMPTY SLOT", false, false)
		_add_player_slot(alpha_team_container, "EMPTY SLOT", false, false)
	
	if bravo_team_container:
		_add_player_slot(bravo_team_container, "PHANTOM", true, false)
		_add_player_slot(bravo_team_container, "SPECTRE_9", true, false)
		_add_player_slot(bravo_team_container, "EMPTY SLOT", false, false)
		_add_player_slot(bravo_team_container, "EMPTY SLOT", false, false)


func _add_player_slot(container: VBoxContainer, p_name: String, is_occupied: bool, is_host: bool) -> void:
	var slot_panel: PanelContainer = PanelContainer.new()
	slot_panel.custom_minimum_size = Vector2(0, 40)
	
	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override(&"separation", 12)
	
	var name_lbl: Label = Label.new()
	name_lbl.text = p_name
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.modulate = Color.WHITE if is_occupied else Color(0.5, 0.5, 0.6, 0.5)
	hbox.add_child(name_lbl)
	
	if is_host:
		var host_tag: Label = Label.new()
		host_tag.text = "[HOST]"
		host_tag.modulate = Color(0.99, 0.8, 0.43)
		hbox.add_child(host_tag)
	
	slot_panel.add_child(hbox)
	container.add_child(slot_panel)
