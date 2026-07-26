class_name SettingsUI
extends Control
## Options and configuration menu with animated category tabs and persistent SettingsManager integration.

@export var tab_bar: TabBar
@export var graphics_container: Control
@export var audio_container: Control
@export var controls_container: Control
@export var gameplay_container: Control
@export var back_btn: Button

## Audio Sliders
@export var master_slider: HSlider
@export var music_slider: HSlider
@export var sfx_slider: HSlider
@export var voice_slider: HSlider

const MAIN_MENU_SCENE_PATH: String = "res://scenes/ui/MainMenu.tscn"


func _ready() -> void:
	_setup_tabs()
	_load_current_settings()
	_connect_signals()


func _setup_tabs() -> void:
	if tab_bar:
		tab_bar.clear_tabs()
		tab_bar.add_tab("GRAPHICS")
		tab_bar.add_tab("AUDIO")
		tab_bar.add_tab("CONTROLS")
		tab_bar.add_tab("GAMEPLAY")
		tab_bar.current_tab = 0
		_on_tab_changed(0)


func _connect_signals() -> void:
	if tab_bar:
		tab_bar.tab_changed.connect(_on_tab_changed)
	if back_btn:
		back_btn.pressed.connect(_on_back_pressed)
	
	if master_slider:
		master_slider.value_changed.connect(func(v): _on_volume_changed("master_volume", v))
	if music_slider:
		music_slider.value_changed.connect(func(v): _on_volume_changed("music_volume", v))
	if sfx_slider:
		sfx_slider.value_changed.connect(func(v): _on_volume_changed("sfx_volume", v))
	if voice_slider:
		voice_slider.value_changed.connect(func(v): _on_volume_changed("voice_volume", v))


func _load_current_settings() -> void:
	if SettingsManager:
		if master_slider:
			master_slider.value = SettingsManager.get_setting("audio", "master_volume", 1.0)
		if music_slider:
			music_slider.value = SettingsManager.get_setting("audio", "music_volume", 0.8)
		if sfx_slider:
			sfx_slider.value = SettingsManager.get_setting("audio", "sfx_volume", 1.0)
		if voice_slider:
			voice_slider.value = SettingsManager.get_setting("audio", "voice_volume", 1.0)


func _on_tab_changed(tab_idx: int) -> void:
	var containers: Array[Control] = [graphics_container, audio_container, controls_container, gameplay_container]
	for i in range(containers.size()):
		if containers[i]:
			containers[i].visible = (i == tab_idx)


func _on_volume_changed(key: String, value: float) -> void:
	if SettingsManager:
		SettingsManager.set_setting("audio", key, value)
		SettingsManager.apply_settings()


func _on_back_pressed() -> void:
	if SettingsManager:
		SettingsManager.save_settings()
	
	if SceneManager:
		SceneManager.change_scene_to_file(MAIN_MENU_SCENE_PATH, true)
	else:
		get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)
