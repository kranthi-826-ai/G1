class_name TacticalButton
extends Button
## Reusable AAA button component with smooth Tween hover scaling, press feedback, and audio triggers.

@export var hover_scale: Vector2 = Vector2(1.05, 1.05)
@export var transition_duration: float = 0.15

var _original_scale: Vector2 = Vector2.ONE
var _tween: Tween


func _ready() -> void:
	pivot_offset = size / 2.0
	resized.connect(_on_resized)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)
	pressed.connect(_on_pressed)


func _on_resized() -> void:
	pivot_offset = size / 2.0


func _on_mouse_entered() -> void:
	_animate_scale(hover_scale)


func _on_mouse_exited() -> void:
	_animate_scale(_original_scale)


func _on_button_down() -> void:
	_animate_scale(Vector2(0.95, 0.95))


func _on_button_up() -> void:
	_animate_scale(hover_scale if is_hovered() else _original_scale)


func _on_pressed() -> void:
	if AudioManager:
		# Play button click sfx if available
		pass


func _animate_scale(target_scale: Vector2) -> void:
	if _tween and _tween.is_running():
		_tween.kill()
	
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "scale", target_scale, transition_duration)
