extends Node
## Centralized user interface controller managing canvas layers, modal dialogs, and screen stacks.
##
## Architectural role: UI layer hierarchy and presentation coordinator.

## Signals
signal screen_opened(screen_name: String)
signal screen_closed(screen_name: String)
signal modal_opened(modal_name: String)
signal modal_closed(modal_name: String)

## UI Layer Node Storage
var _ui_root_canvas: CanvasLayer
var _active_screens: Dictionary = {}
var _modal_stack: Array[Control] = []


func _ready() -> void:
	_create_canvas_root()


## Initializes the UIManager foundation.
func initialize() -> void:
	print("[UIManager] Initialized successfully.")


## Registers a UI screen container node.
func register_screen(screen_name: String, screen_node: Control) -> void:
	_active_screens[screen_name] = screen_node


## Shows a registered UI screen node.
func show_screen(screen_name: String) -> void:
	if _active_screens.has(screen_name):
		var node: Control = _active_screens[screen_name]
		node.visible = true
		screen_opened.emit(screen_name)
	else:
		push_warning("[UIManager] Screen not registered: %s" % screen_name)


## Hides a registered UI screen node.
func hide_screen(screen_name: String) -> void:
	if _active_screens.has(screen_name):
		var node: Control = _active_screens[screen_name]
		node.visible = false
		screen_closed.emit(screen_name)


## Pushes a modal control onto the modal stack.
func push_modal(modal_node: Control) -> void:
	if modal_node and _ui_root_canvas:
		_ui_root_canvas.add_child(modal_node)
		_modal_stack.append(modal_node)
		modal_opened.emit(modal_node.name)


## Pops the top modal control off the modal stack.
func pop_modal() -> void:
	if _modal_stack.size() > 0:
		var modal: Control = _modal_stack.pop_back()
		modal_closed.emit(modal.name)
		modal.queue_free()


func _create_canvas_root() -> void:
	_ui_root_canvas = CanvasLayer.new()
	_ui_root_canvas.name = "GlobalUICanvas"
	_ui_root_canvas.layer = 100
	add_child(_ui_root_canvas)
