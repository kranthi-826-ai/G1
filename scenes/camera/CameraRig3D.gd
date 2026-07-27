class_name CameraRig3D
extends Node3D
## Professional Third-Person Camera Rig for PRISM.
##
## Features top-level transform decoupling, SpringArm3D wall-collision avoidance,
## smooth follow interpolation, pitch/yaw mouse look, ADS zoom support, and debug diagnostics.

@export var target_node: Node3D
@export var spring_arm: SpringArm3D
@export var camera: Camera3D

@export_group("Camera Parameters")
@export var mouse_sensitivity: float = 0.003
@export var touch_sensitivity: float = 0.005
@export var min_pitch: float = -70.0 # Degrees
@export var max_pitch: float = 70.0  # Degrees
@export var default_distance: float = 4.5
@export var shoulder_offset: Vector3 = Vector3(0.6, 1.8, 0.0)
@export var follow_speed: float = 18.0

## Camera State
var is_ads: bool = false
var _pitch: float = deg_to_rad(-15.0) # -15 Degrees initial pitch
var _yaw: float = 0.0                 # Radians
var last_mouse_input: Vector2 = Vector2.ZERO

## Camera Shake Variables
var _shake_intensity: float = 0.0
var _shake_timer: float = 0.0
var _shake_offset: Vector3 = Vector3.ZERO

## Debug Throttling
var _debug_timer: float = 0.0


func _ready() -> void:
	# Decouple rig transform from parent transform inheritance
	set_as_top_level(true)
	
	# Automatically capture mouse on start
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	if camera:
		camera.current = true
		camera.make_current()
		camera.near = 0.05
		camera.far = 250.0
		camera.fov = 75.0
	
	if spring_arm:
		spring_arm.position = shoulder_offset
		spring_arm.spring_length = default_distance
		spring_arm.margin = 0.2
		
		# Exclude target and parent collision shapes from camera raycast
		if target_node is CollisionObject3D:
			spring_arm.add_excluded_object((target_node as CollisionObject3D).get_rid())
		var parent_node: Node = get_parent()
		if parent_node is CollisionObject3D:
			spring_arm.add_excluded_object((parent_node as CollisionObject3D).get_rid())
	
	_print_camera_debug_info.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	# Mouse Motion Look
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		last_mouse_input = event.relative
		_yaw -= event.relative.x * mouse_sensitivity
		_pitch -= event.relative.y * mouse_sensitivity
		_pitch = clampf(_pitch, deg_to_rad(min_pitch), deg_to_rad(max_pitch))
	
	# Recapture mouse on click
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_RIGHT:
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# ESC releases mouse
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			get_viewport().set_input_as_handled()
	
	# Touch screen drag look support
	elif event is InputEventScreenDrag:
		var vp_width: float = get_viewport().get_visible_rect().size.x
		if event.position.x > (vp_width * 0.35):
			apply_touch_look(event.relative)


func _process(delta: float) -> void:
	if camera and not camera.current:
		camera.make_current()
	
	# Smoothly follow target global position
	if target_node:
		global_position = global_position.lerp(target_node.global_position, delta * follow_speed)
	
	# Apply Yaw rotation to rig and Pitch rotation to SpringArm
	rotation.y = _yaw
	if spring_arm:
		spring_arm.rotation.x = _pitch
	
	_process_camera_shake(delta)
	_process_debug_output(delta)


## Applies camera rotation from touch drag inputs.
func apply_touch_look(relative_delta: Vector2) -> void:
	last_mouse_input = relative_delta
	_yaw -= relative_delta.x * touch_sensitivity
	_pitch -= relative_delta.y * touch_sensitivity
	_pitch = clampf(_pitch, deg_to_rad(min_pitch), deg_to_rad(max_pitch))


## Triggers a camera shake effect.
func shake(intensity: float = 0.3, duration: float = 0.25) -> void:
	_shake_intensity = intensity
	_shake_timer = duration


## Sets Aim Down Sights (ADS) state.
func set_ads_state(ads: bool) -> void:
	is_ads = ads
	var target_len: float = 2.0 if is_ads else default_distance
	if spring_arm:
		var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(spring_arm, "spring_length", target_len, 0.2)


## Returns camera horizontal forward direction vector on XZ plane.
func get_camera_forward() -> Vector3:
	return -global_transform.basis.z


## Returns camera horizontal right direction vector on XZ plane.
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


func _process_debug_output(delta: float) -> void:
	_debug_timer += delta
	if _debug_timer >= 1.0:
		_debug_timer = 0.0
		var cam_rot_deg: Vector3 = Vector3(rad_to_deg(_pitch), rad_to_deg(_yaw), 0.0)
		var player_rot_deg: Vector3 = target_node.rotation_degrees if target_node else Vector3.ZERO
		var target_char: CharacterModel = null
		if target_node is Player3D:
			target_char = (target_node as Player3D).character_model
			if target_char:
				player_rot_deg = target_char.rotation_degrees
		
		var is_colliding: bool = spring_arm.get_hit_length() < spring_arm.spring_length if spring_arm else false
		var hit_len: float = spring_arm.get_hit_length() if spring_arm else 0.0
		var current_len: float = spring_arm.spring_length if spring_arm else 0.0
		var move_dir: Vector3 = (target_node as Player3D).current_move_direction if target_node is Player3D else Vector3.ZERO
		
		print("[CAMERA DEBUG]")
		print("  • Camera Rotation : Pitch=%.1f°, Yaw=%.1f° (%s)" % [rad_to_deg(_pitch), rad_to_deg(_yaw), cam_rot_deg])
		print("  • Player Rotation : %s" % [player_rot_deg])
		print("  • Mouse Input     : %s" % [last_mouse_input])
		print("  • Move Direction  : %s" % [move_dir])
		print("  • Camera Collision: Colliding=%s (Hit Length=%.2fm / Spring Length=%.2fm)" % [is_colliding, hit_len, current_len])


func _print_camera_debug_info() -> void:
	var cam_pos: Vector3 = camera.global_position if camera else global_position
	var cam_rot: Vector3 = camera.global_rotation if camera else global_rotation
	var current_scene: String = get_tree().current_scene.name if get_tree().current_scene else "Unknown"
	
	print("--- CAMERA & RENDERING DEBUG INFO ---")
	print("Camera Position: %s" % cam_pos)
	print("Camera Rotation: %s" % cam_rot)
	print("Current Scene: %s" % current_scene)
	print("Environment Loaded: %s" % (get_tree().root.find_child("WorldEnvironment", true, false) != null))
	print("Directional Light Loaded: %s" % (get_tree().root.find_child("DirectionalLight3D", true, false) != null))
	print("-------------------------------------")
