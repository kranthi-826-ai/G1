class_name Player3D
extends CharacterBody3D
## Professional Third-Person Player Controller for PRISM.
##
## Features camera-relative directional movement, smooth acceleration/deceleration,
## momentum, slope handling, crouch scaling, and state-machine transitions.

@export_group("Movement Speeds")
@export var walk_speed: float = 4.0
@export var run_speed: float = 6.5
@export var sprint_speed: float = 9.5
@export var crouch_speed: float = 2.2
@export var jump_velocity: float = 5.5

@export_group("Physics Tuning")
@export var acceleration: float = 16.0
@export var deceleration: float = 22.0
@export var air_control: float = 6.0
@export var gravity_multiplier: float = 1.25

@export_group("Node Binds")
@export var camera_rig: CameraRig3D
@export var character_model: CharacterModel
@export var collision_shape: CollisionShape3D
@export var audio_component: PlayerAudio

## Player Movement State Enum
enum MoveState {
	IDLE,
	WALK,
	RUN,
	SPRINT,
	JUMP,
	FALL,
	LAND,
	CROUCH
}

var current_move_state: MoveState = MoveState.IDLE
var is_aiming: bool = false
var is_crouching: bool = false
var is_reloading: bool = false

var _was_on_floor: bool = true
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)


func _ready() -> void:
	floor_max_angle = deg_to_rad(45.0)
	floor_snap_length = 0.25


func _physics_process(delta: float) -> void:
	_handle_ground_and_gravity(delta)
	_handle_crouch(delta)
	_handle_movement(delta)
	_handle_actions()
	
	move_and_slide()
	
	_update_animation_and_audio(delta)


func _handle_ground_and_gravity(delta: float) -> void:
	var on_floor: bool = is_on_floor()
	
	if not on_floor:
		velocity.y -= _gravity * gravity_multiplier * delta
		if velocity.y < 0.0 and current_move_state != MoveState.FALL:
			current_move_state = MoveState.FALL
	else:
		if not _was_on_floor:
			# Just landed impact
			current_move_state = MoveState.LAND
			if audio_component:
				audio_component.play_land()
			if camera_rig and abs(velocity.y) > 5.5:
				camera_rig.shake(0.25, 0.2)
	
	_was_on_floor = on_floor


func _handle_movement(delta: float) -> void:
	# Retrieve movement input vector (X: Right/Left, Y: Forward/Backward)
	var move_input: Vector2 = Vector2.ZERO
	if InputManager:
		move_input = InputManager.get_movement_vector()
	
	var is_sprinting: bool = InputManager.is_action_pressed(&"sprint") if InputManager else false
	
	# Determine target speed
	var target_speed: float = run_speed
	if is_crouching:
		target_speed = crouch_speed
	elif is_sprinting and move_input.y > 0.1: # Forward sprint
		target_speed = sprint_speed
	elif move_input.length_squared() < 0.6 and not is_sprinting:
		target_speed = walk_speed
	
	# Compute camera-relative move direction
	var cam_forward: Vector3 = Vector3.ZERO
	var cam_right: Vector3 = Vector3.ZERO
	if camera_rig:
		cam_forward = camera_rig.get_camera_forward()
		cam_right = camera_rig.get_camera_right()
		cam_forward.y = 0.0
		cam_right.y = 0.0
		cam_forward = cam_forward.normalized()
		cam_right = cam_right.normalized()
	else:
		cam_forward = -global_transform.basis.z
		cam_right = global_transform.basis.x
	
	# W (input.y = +1) -> cam_forward, S (input.y = -1) -> -cam_forward
	# D (input.x = +1) -> cam_right, A (input.x = -1) -> -cam_right
	var move_dir: Vector3 = (cam_forward * move_input.y + cam_right * move_input.x).normalized()
	
	# Accelerate / Decelerate horizontal velocity
	var target_vel_x: float = move_dir.x * target_speed
	var target_vel_z: float = move_dir.z * target_speed
	
	var accel_rate: float = acceleration if is_on_floor() else air_control
	if move_dir.length_squared() < 0.01:
		accel_rate = deceleration if is_on_floor() else (air_control * 0.5)
	
	velocity.x = lerp(velocity.x, target_vel_x, accel_rate * delta)
	velocity.z = lerp(velocity.z, target_vel_z, accel_rate * delta)
	
	# Update character model facing direction & lean
	if character_model and move_dir.length_squared() > 0.01:
		character_model.set_facing_direction(move_dir)
		var local_right: Vector3 = character_model.global_transform.basis.x
		var side_dot: float = move_dir.dot(local_right)
		character_model.set_lean(-side_dot * 0.12)


func _handle_crouch(delta: float) -> void:
	var crouch_pressed: bool = InputManager.is_action_just_pressed(&"crouch") if InputManager else false
	if crouch_pressed:
		is_crouching = not is_crouching
	
	# Scale collision height dynamically when crouching
	if collision_shape and collision_shape.shape is CapsuleShape3D:
		var cap: CapsuleShape3D = collision_shape.shape as CapsuleShape3D
		var target_h: float = 1.2 if is_crouching else 1.8
		cap.height = lerp(cap.height, target_h, delta * 12.0)


func _handle_actions() -> void:
	# Jump Action
	var jump_pressed: bool = InputManager.is_action_just_pressed(&"jump") if InputManager else false
	if jump_pressed and is_on_floor():
		velocity.y = jump_velocity
		current_move_state = MoveState.JUMP
		if audio_component:
			audio_component.play_jump()
	
	# Aim Action
	var aim_held: bool = InputManager.is_action_pressed(&"aim") if InputManager else false
	if is_aiming != aim_held:
		is_aiming = aim_held
		if camera_rig:
			camera_rig.set_ads_state(is_aiming)
	
	# Reload Action
	var reload_pressed: bool = InputManager.is_action_just_pressed(&"reload") if InputManager else false
	if reload_pressed and not is_reloading:
		is_reloading = true
		get_tree().create_timer(1.8).timeout.connect(func(): is_reloading = false)


func _update_animation_and_audio(delta: float) -> void:
	var horiz_speed: float = Vector3(velocity.x, 0.0, velocity.z).length()
	var is_moving: bool = horiz_speed > 0.2
	var is_sprinting: bool = horiz_speed > (run_speed + 1.0)
	var is_running: bool = horiz_speed > (walk_speed + 0.5)
	
	# Pass footstep timing to audio component
	if audio_component:
		audio_component.process_footsteps(delta, is_moving, is_on_floor(), is_sprinting, is_running)
	
	# Pass state and speed to CharacterModel
	if character_model:
		character_model.update_movement_speed(horiz_speed)
		if not is_on_floor():
			if velocity.y > 0.0:
				character_model.set_anim_state(CharacterModel.AnimState.JUMP)
			else:
				character_model.set_anim_state(CharacterModel.AnimState.FALL)
		elif is_crouching:
			character_model.set_anim_state(CharacterModel.AnimState.CROUCH)
		elif is_sprinting:
			character_model.set_anim_state(CharacterModel.AnimState.SPRINT)
		elif is_running:
			character_model.set_anim_state(CharacterModel.AnimState.RUN)
		elif is_moving:
			character_model.set_anim_state(CharacterModel.AnimState.WALK)
		else:
			character_model.set_anim_state(CharacterModel.AnimState.IDLE)
