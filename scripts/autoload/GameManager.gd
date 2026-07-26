extends Node
## Central manager controlling overall application state, lifecycle, and global game events.
##
## Architectural role: Core state controller for application flow.

## Signals
signal state_changed(old_state: GameState, new_state: GameState)
signal game_paused(is_paused: bool)
signal game_error_occurred(error_code: int, error_message: String)

## Application State Enum
enum GameState {
	BOOT,
	MAIN_MENU,
	LOBBY,
	LOADING,
	IN_GAME,
	PAUSED
}

## Public Properties
var current_state: GameState = GameState.BOOT:
	get = get_current_state

var is_initialized: bool = false:
	get = get_is_initialized

## Private Storage
var _previous_state: GameState = GameState.BOOT
var _is_paused: bool = false


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS


## Initializes the GameManager foundation.
func initialize() -> void:
	if is_initialized:
		return
	
	_is_paused = false
	_previous_state = GameState.BOOT
	current_state = GameState.BOOT
	is_initialized = true
	
	print("[GameManager] Initialized successfully.")


## Requests a game state transition.
func change_state(new_state: GameState) -> void:
	if current_state == new_state:
		return
	
	_previous_state = current_state
	current_state = new_state
	
	print("[GameManager] State changed from %s to %s" % [_get_state_name(_previous_state), _get_state_name(current_state)])
	state_changed.emit(_previous_state, current_state)


## Toggles or sets the global pause state.
func set_paused(paused: bool) -> void:
	if _is_paused == paused:
		return
	
	_is_paused = paused
	get_tree().paused = _is_paused
	print("[GameManager] Game pause state set to: %s" % _is_paused)
	game_paused.emit(_is_paused)


## Queries current application state.
func get_current_state() -> GameState:
	return current_state


## Queries initialization status.
func get_is_initialized() -> bool:
	return is_initialized


## Queries pause status.
func is_game_paused() -> bool:
	return _is_paused


## Helper to convert GameState enum to string name.
func _get_state_name(state: GameState) -> String:
	match state:
		GameState.BOOT:
			return "BOOT"
		GameState.MAIN_MENU:
			return "MAIN_MENU"
		GameState.LOBBY:
			return "LOBBY"
		GameState.LOADING:
			return "LOADING"
		GameState.IN_GAME:
			return "IN_GAME"
		GameState.PAUSED:
			return "PAUSED"
		_:
			return "UNKNOWN"
