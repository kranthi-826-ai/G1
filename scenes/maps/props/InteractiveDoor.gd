class_name InteractiveDoor
extends Node3D
## Interactive Door prop featuring open/close smooth animation, collision, and proximity interaction.

signal door_state_changed(is_open: bool)

@export var is_open: bool = false
@export var open_angle_deg: float = 90.0
@export var animation_duration: float = 0.4

@onready var hinge_node: Node3D = $HingeNode
@onready var interaction_area: Area3D = $InteractionArea
@onready var prompt_label: Label3D = $PromptLabel3D

var _is_player_nearby: bool = false
var _is_animating: bool = false
var _initial_rotation_y: float = 0.0


func _ready() -> void:
	if hinge_node:
		_initial_rotation_y = hinge_node.rotation.y
		if is_open:
			hinge_node.rotation.y = _initial_rotation_y + deg_to_rad(open_angle_deg)
	
	if interaction_area:
		interaction_area.body_entered.connect(_on_body_entered)
		interaction_area.body_exited.connect(_on_body_exited)
	
	_update_prompt_visibility()


func _unhandled_input(event: InputEvent) -> void:
	if _is_player_nearby and not _is_animating:
		if event.is_action_pressed(&"interact") or (event is InputEventKey and event.pressed and event.keycode == KEY_F):
			toggle_door()
			get_viewport().set_input_as_handled()


func toggle_door() -> void:
	if _is_animating:
		return
	
	is_open = not is_open
	_animate_door()


func open_door() -> void:
	if is_open or _is_animating:
		return
	is_open = true
	_animate_door()


func close_door() -> void:
	if not is_open or _is_animating:
		return
	is_open = false
	_animate_door()


func _animate_door() -> void:
	if not hinge_node:
		return
	
	_is_animating = true
	var target_y: float = _initial_rotation_y + (deg_to_rad(open_angle_deg) if is_open else 0.0)
	
	var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(hinge_node, "rotation:y", target_y, animation_duration)
	tween.finished.connect(func():
		_is_animating = false
		door_state_changed.emit(is_open)
	)
	
	_update_prompt_text()


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") or body.name.contains("Player"):
		_is_player_nearby = true
		_update_prompt_visibility()


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") or body.name.contains("Player"):
		_is_player_nearby = false
		_update_prompt_visibility()


func _update_prompt_visibility() -> void:
	if prompt_label:
		prompt_label.visible = _is_player_nearby
		_update_prompt_text()


func _update_prompt_text() -> void:
	if prompt_label:
		prompt_label.text = "[F] Close Door" if is_open else "[F] Open Door"
