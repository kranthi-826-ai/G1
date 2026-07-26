class_name PrismVirtualJoystick
extends Control
## Multi-touch virtual joystick component returning normalized 2D movement vectors.

@export var max_distance: float = 64.0
@export var deadzone: float = 0.1

@export var base_rect: Control
@export var handle_rect: Control

## Signals
signal joystick_vector_changed(vector: Vector2)

var output_vector: Vector2 = Vector2.ZERO
var _touch_index: int = -1
var _center_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	if base_rect:
		_center_pos = base_rect.position + base_rect.size / 2.0
	else:
		_center_pos = size / 2.0
	
	_reset_handle()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1 and _is_inside_base(event.position):
			_touch_index = event.index
			_update_handle(event.position)
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			_reset_handle()
	
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update_handle(event.position)


func _is_inside_base(pos: Vector2) -> bool:
	var global_center: Vector2 = global_position + _center_pos
	return pos.distance_to(global_center) <= max_distance * 1.5


func _update_handle(pos: Vector2) -> void:
	var global_center: Vector2 = global_position + _center_pos
	var diff: Vector2 = pos - global_center
	
	if diff.length() > max_distance:
		diff = diff.normalized() * max_distance
	
	if handle_rect:
		handle_rect.position = _center_pos + diff - (handle_rect.size / 2.0)
	
	var norm: Vector2 = diff / max_distance
	if norm.length() < deadzone:
		output_vector = Vector2.ZERO
	else:
		output_vector = norm
	
	joystick_vector_changed.emit(output_vector)
	if InputManager:
		InputManager.touch_move_vector = output_vector


func _reset_handle() -> void:
	output_vector = Vector2.ZERO
	if handle_rect:
		handle_rect.position = _center_pos - (handle_rect.size / 2.0)
	
	joystick_vector_changed.emit(Vector2.ZERO)
	if InputManager:
		InputManager.touch_move_vector = Vector2.ZERO
