class_name SplashScreen
extends Control
## Animated entry splash screen featuring PRISM glowing logo pulse, loading status, and smooth transition to Main Menu.

@export var logo_label: Label
@export var subtitle_label: Label
@export var spinner: Control
@export var display_duration: float = 2.5
@export var next_scene_path: String = "res://scenes/ui/MainMenu.tscn"

var _tween: Tween


func _ready() -> void:
	if GameManager:
		GameManager.change_state(GameManager.GameState.BOOT)
	
	_start_splash_sequence()


func _process(delta: float) -> void:
	if spinner:
		spinner.rotation += delta * 3.0


func _start_splash_sequence() -> void:
	if logo_label:
		logo_label.modulate.a = 0.0
		logo_label.scale = Vector2(0.8, 0.8)
		logo_label.pivot_offset = logo_label.size / 2.0
	
	if subtitle_label:
		subtitle_label.modulate.a = 0.0
	
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	if logo_label:
		_tween.tween_property(logo_label, "modulate:a", 1.0, 1.0)
		_tween.tween_property(logo_label, "scale", Vector2.ONE, 1.0)
	
	if subtitle_label:
		_tween.tween_property(subtitle_label, "modulate:a", 0.8, 1.2)
	
	_tween.chain().tween_interval(display_duration)
	_tween.chain().tween_callback(_transition_to_main_menu)


func _transition_to_main_menu() -> void:
	var fade_tween: Tween = create_tween()
	fade_tween.tween_property(self, "modulate:a", 0.0, 0.6)
	fade_tween.tween_callback(func():
		if SceneManager:
			SceneManager.change_scene_to_file(next_scene_path, false)
		else:
			get_tree().change_scene_to_file(next_scene_path)
	)
