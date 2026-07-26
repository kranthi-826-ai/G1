class_name CameraRig3D
extends Node3D
## Third-person camera rig featuring SpringArm3D collision avoidance, shoulder offset,
## smooth target tracking, zoom/ADS support, and camera shake framework.

@export var target_node: Node3D
@export var spring_arm: SpringArm3D
@export var camera: Camera3D

@export_group("Camera Parameters")
@export var mouse_sensitivity: float = 0.003
@export var touch_sensitivity: float = 0.005
@export var min_pitch: float = -60.0 # Degrees
@export var max_pitch: float = 50.0  # Degrees
@export var default_distance: float = 3.5
@export var shoulder_offset: Vector3 = Vector3(0.5, 0.3, 0.0)
@export var follow_speed: float = 12.0

## Camera State
var is_ads: bool = false
var _pitch: float = -10.0
var _yaw: float = 0.0

## Camera Shake Variables
var _shake_intensity: float = 0.0
var _shake_timer: float = 0.0
var _shake_offset: Vector3 = Vector3.ZERO


func _ready() -> void:
	if spring_arm:
		spring_arm.spring_length = default_distance
		if get_parent() is Node3D:
			spring_arm.add_excluded_object(get_parent().get_rid())
	
	set_process_internal(true)


func _unhandled_input(event: InputEvent) -> void:
	# Mouse look when captured or mouse button clicked
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_yaw -= event.relative.x * mouse_sensitivity
		_pitch -= event.relative.y * mouse_sensitivity
		_pitch = clampf(_pitch, deg_to_rad(min_pitch), deg_to_rad(max_pitch))
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# Touch screen drag camera look (Right half of screen)
	elif event is InputEventScreenDrag:
		var vp_width: float = get_viewport().get_visible_rect().size.x
		if event.position.x > (vp_width * 0.35):
			apply_touch_look(event.relative)


func _process(delta: float) -> void:
	# Smooth follow target position
	if target_node:
		var target_pos: Vector3 = target_node.global_position + shoulder_offset
		global_position = global_position.lerp(target_pos, delta * follow_speed)
	
	# Apply pitch & yaw rotations
	rotation.y = _yaw
	if spring_arm:
		spring_arm.rotation.x = _pitch
	
	# Process camera shake
	_process_camera_shake(delta)


## Applies camera rotation angles from touch drag input.
func apply_touch_look(relative_delta: Vector2) -> void:
	_yaw -= relative_delta.x * touch_sensitivity
	_pitch -= relative_delta.y * touch_sensitivity
	_pitch = clampf(_pitch, deg_to_rad(min_pitch), deg_to_rad(max_pitch))


## Triggers a camera shake effect.
func shake(intensity: float = 0.3, duration: float = 0.25) -> void:
	_shake_intensity = intensity
	_shake_timer = duration


## Sets Aim Down Sights (ADS) zoom state.
func set_ads_state(ads: bool) -> void:
	is_ads = ads
	var target_len: float = 1.8 if is_ads else default_distance
	if spring_arm:
		var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(spring_arm, "spring_length", target_len, 0.2)


func get_camera_forward() -> Vector3:
	return -global_transform.basis.z


func get_camera_right() -> Vector3:
	return global_transform.basis.x


func _process_camera_shake(delta: float) -> void:
	if _shake_timer > 0.0:
		_shake_timer -= delta
		_shake_offset = Vector3(
			randf_range(-1.0, 1.0),
			randf_range(-1.0, 1.0),
			randf_range(-1.0, 1.0)
		) * _shake_intensity
		
		if camera:
			camera.h_offset = _shake_offset.x
			camera.v_offset = _shake_offset.y
	else:
		_shake_offset = Vector3.ZERO
		if camera:
			camera.h_offset = 0.0
			camera.v_offset = 0.0
