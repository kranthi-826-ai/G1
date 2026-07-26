class_name CharacterModel
extends Node3D
## Modular 3D character mesh representation with smooth movement tilt, directional rotation,
## weapon attachment anchor point, and state-machine animation blending.

@export var mesh_instance: MeshInstance3D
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


func _process(delta: float) -> void:
	# Smoothly blend Y rotation towards target facing angle
	rotation.y = lerp_angle(rotation.y, _target_rotation_y, delta * 14.0)
	
	# Apply procedural lean/tilt during sharp directional movement
	rotation.z = lerp(rotation.z, _lean_amount, delta * 8.0)


## Updates target facing rotation angle (radians).
func set_facing_direction(direction: Vector3) -> void:
	if direction.length_squared() > 0.01:
		_target_rotation_y = atan2(direction.x, direction.z)


## Sets procedural side-leaning amount based on lateral velocity.
func set_lean(amount: float) -> void:
	_lean_amount = clampf(amount, -0.15, 0.15)


## Transitions character animation state.
func set_anim_state(new_state: AnimState) -> void:
	if current_state == new_state:
		return
	
	current_state = new_state
	# State transition handling (e.g. state animation blend)
