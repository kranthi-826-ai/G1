extends Node
## Central input abstraction layer supporting multi-platform input mapping and touch controls.
##
## Architectural role: Input polling and action mapping controller.

## Signals
signal action_triggered(action_name: String)
signal touch_vector_updated(vector: Vector2)

## Standard Project Actions
const ACTION_MOVE_FORWARD: StringName = &"move_forward"
const ACTION_MOVE_BACKWARD: StringName = &"move_backward"
const ACTION_MOVE_LEFT: StringName = &"move_left"
const ACTION_MOVE_RIGHT: StringName = &"move_right"
const ACTION_JUMP: StringName = &"jump"
const ACTION_CROUCH: StringName = &"crouch"
const ACTION_SPRINT: StringName = &"sprint"
const ACTION_FIRE: StringName = &"fire"
const ACTION_RELOAD: StringName = &"reload"
const ACTION_GRENADE: StringName = &"grenade"
const ACTION_AIM: StringName = &"aim"
const ACTION_WEAPON_NEXT: StringName = &"weapon_next"
const ACTION_WEAPON_PREVIOUS: StringName = &"weapon_previous"
const ACTION_PAUSE: StringName = &"pause"
const ACTION_INTERACT: StringName = &"interact"

## Public Properties
var is_touch_enabled: bool = false
var touch_move_vector: Vector2 = Vector2.ZERO


func _ready() -> void:
	is_touch_enabled = DisplayServer.has_feature(DisplayServer.FEATURE_TOUCHSCREEN) or OS.get_name() == "Android" or OS.get_name() == "iOS"


## Initializes the InputManager foundation.
func initialize() -> void:
	_verify_input_map()
	print("[InputManager] Initialized successfully. Touch platform: %s" % is_touch_enabled)


## Returns 2D movement vector: X = Right(+1)/Left(-1), Y = Forward(+1)/Backward(-1).
func get_movement_vector() -> Vector2:
	if touch_move_vector != Vector2.ZERO:
		# Touch joystick returns (x: right/left, y: forward/backward)
		return Vector2(touch_move_vector.x, -touch_move_vector.y)
	
	var vec: Vector2 = Vector2.ZERO
	vec.x = Input.get_action_strength(ACTION_MOVE_RIGHT) - Input.get_action_strength(ACTION_MOVE_LEFT)
	vec.y = Input.get_action_strength(ACTION_MOVE_FORWARD) - Input.get_action_strength(ACTION_MOVE_BACKWARD)
	return vec.normalized()


## Returns true if an action is currently held down.
func is_action_pressed(action: StringName) -> bool:
	return Input.is_action_pressed(action)


## Returns true if an action was just pressed this frame.
func is_action_just_pressed(action: StringName) -> bool:
	return Input.is_action_just_pressed(action)


func _verify_input_map() -> void:
	var required_actions: Array[StringName] = [
		ACTION_MOVE_FORWARD, ACTION_MOVE_BACKWARD, ACTION_MOVE_LEFT, ACTION_MOVE_RIGHT,
		ACTION_JUMP, ACTION_CROUCH, ACTION_SPRINT, ACTION_FIRE, ACTION_RELOAD,
		ACTION_GRENADE, ACTION_AIM, ACTION_WEAPON_NEXT, ACTION_WEAPON_PREVIOUS,
		ACTION_PAUSE, ACTION_INTERACT
	]
	
	for act in required_actions:
		if not InputMap.has_action(act):
			InputMap.add_action(act)
