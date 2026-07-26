class_name CharacterModel
extends Node3D
## Modular 3D humanoid character mesh representation featuring procedural limb swinging,
## movement tilt/lean, head rotation, weapon socket anchor, and state-machine animation blending.

@export_group("Limb Nodes")
@export var anim_root: Node3D
@export var head_node: Node3D
@export var chest_node: Node3D
@export var left_arm: Node3D
@export var right_arm: Node3D
@export var left_leg: Node3D
@export var right_leg: Node3D
@export var weapon_anchor: Marker3D

## Animation State Enum
enum AnimState {
	IDLE,
	WALK,
	RUN,
	SPRINT,
	JUMP,
	FALL,
	LAND,
	CROUCH,
	AIM,
	RELOAD,
	DEATH,
	VICTORY
}

var current_state: AnimState = AnimState.IDLE
var _target_rotation_y: float = 0.0
var _lean_amount: float = 0.0
var _movement_speed: float = 0.0
var _anim_time: float = 0.0


func _process(delta: float) -> void:
	# Smoothly blend Y rotation towards target facing angle
	rotation.y = lerp_angle(rotation.y, _target_rotation_y, delta * 14.0)
	
	# Apply procedural lean/tilt during lateral movement
	rotation.z = lerp(rotation.z, _lean_amount, delta * 8.0)
	
	# Update procedural limb swinging animations
	_process_procedural_animations(delta)


## Updates target facing rotation angle (radians).
func set_facing_direction(direction: Vector3) -> void:
	if direction.length_squared() > 0.01:
		_target_rotation_y = atan2(direction.x, direction.z)


## Sets procedural side-leaning amount based on lateral velocity.
func set_lean(amount: float) -> void:
	_lean_amount = clampf(amount, -0.15, 0.15)


## Updates current horizontal movement speed for procedural animation rate.
func update_movement_speed(speed: float) -> void:
	_movement_speed = speed


## Transitions character animation state.
func set_anim_state(new_state: AnimState) -> void:
	if current_state == new_state:
		return
	
	current_state = new_state


func _process_procedural_animations(delta: float) -> void:
	if not anim_root:
		return
	
	_anim_time += delta * (_movement_speed * 1.8 + 2.0)
	
	var swing_angle: float = 0.0
	var bob_amount: float = 0.0
	
	match current_state:
		AnimState.IDLE:
			swing_angle = sin(_anim_time * 0.4) * 0.05
			bob_amount = sin(_anim_time * 0.4) * 0.02
			if anim_root:
				anim_root.position.y = lerp(anim_root.position.y, bob_amount, delta * 8.0)
		
		AnimState.WALK:
			swing_angle = sin(_anim_time) * 0.4
			bob_amount = abs(sin(_anim_time)) * 0.05
			if anim_root:
				anim_root.position.y = lerp(anim_root.position.y, bob_amount, delta * 10.0)
		
		AnimState.RUN:
			swing_angle = sin(_anim_time * 1.2) * 0.65
			bob_amount = abs(sin(_anim_time * 1.2)) * 0.08
			if anim_root:
				anim_root.position.y = lerp(anim_root.position.y, bob_amount, delta * 12.0)
		
		AnimState.SPRINT:
			swing_angle = sin(_anim_time * 1.5) * 0.85
			bob_amount = abs(sin(_anim_time * 1.5)) * 0.12
			if anim_root:
				anim_root.position.y = lerp(anim_root.position.y, bob_amount, delta * 14.0)
		
		AnimState.CROUCH:
			swing_angle = sin(_anim_time * 0.8) * 0.25
			if anim_root:
				anim_root.position.y = lerp(anim_root.position.y, -0.3, delta * 10.0)
		
		AnimState.JUMP, AnimState.FALL:
			swing_angle = 0.2
			if anim_root:
				anim_root.position.y = lerp(anim_root.position.y, 0.1, delta * 8.0)
		
		AnimState.LAND:
			swing_angle = 0.0
			if anim_root:
				anim_root.position.y = lerp(anim_root.position.y, -0.15, delta * 12.0)
	
	# Apply limb swinging to arms and legs
	if left_arm and right_arm:
		left_arm.rotation.x = lerp(left_arm.rotation.x, swing_angle, delta * 12.0)
		right_arm.rotation.x = lerp(right_arm.rotation.x, -swing_angle, delta * 12.0)
	
	if left_leg and right_leg:
		left_leg.rotation.x = lerp(left_leg.rotation.x, -swing_angle * 0.8, delta * 12.0)
		right_leg.rotation.x = lerp(right_leg.rotation.x, swing_angle * 0.8, delta * 12.0)
