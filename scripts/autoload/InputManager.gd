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
	_verify_input_map()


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
	var default_key_bindings: Dictionary = {
		ACTION_MOVE_FORWARD: [KEY_W],
		ACTION_MOVE_BACKWARD: [KEY_S],
		ACTION_MOVE_LEFT: [KEY_A],
		ACTION_MOVE_RIGHT: [KEY_D],
		ACTION_JUMP: [KEY_SPACE],
		ACTION_CROUCH: [KEY_C],
		ACTION_SPRINT: [KEY_SHIFT],
		ACTION_RELOAD: [KEY_R],
		ACTION_GRENADE: [KEY_G],
		ACTION_WEAPON_NEXT: [KEY_Q, KEY_1],
		ACTION_WEAPON_PREVIOUS: [KEY_2],
		ACTION_PAUSE: [KEY_ESCAPE],
		ACTION_INTERACT: [KEY_F]
	}
	
	for act in default_key_bindings.keys():
		if not InputMap.has_action(act):
			InputMap.add_action(act)
		if InputMap.action_get_events(act).is_empty():
			for key_code in default_key_bindings[act]:
				var ev := InputEventKey.new()
				ev.physical_keycode = key_code
				ev.keycode = key_code
				InputMap.action_add_event(act, ev)
	
	# Fire -> Mouse Left Click
	if not InputMap.has_action(ACTION_FIRE):
		InputMap.add_action(ACTION_FIRE)
	if InputMap.action_get_events(ACTION_FIRE).is_empty():
		var fire_ev := InputEventMouseButton.new()
		fire_ev.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event(ACTION_FIRE, fire_ev)
	
	# Aim -> Mouse Right Click
	if not InputMap.has_action(ACTION_AIM):
		InputMap.add_action(ACTION_AIM)
	if InputMap.action_get_events(ACTION_AIM).is_empty():
		var aim_ev := InputEventMouseButton.new()
		aim_ev.button_index = MOUSE_BUTTON_RIGHT
		InputMap.action_add_event(ACTION_AIM, aim_ev)
