class_name LoadingScene
extends Control
## Generic background loading screen interface.
##
## Architectural role: Progress display, animated visual feedback, and tips presentation.

@export var progress_bar: ProgressBar
@export var tip_label: Label
@export var status_label: Label

## Loading Tips Collection
const LOADING_TIPS: Array[String] = [
	"Tip: Communicate with your team during matches.",
	"Tip: Adjust control sensitivity in Settings for smoother aiming.",
	"Tip: Utilize cover to minimize incoming damage.",
	"Tip: Keep your weapons reloaded before entering combat zones."
]

var _current_tip_index: int = 0
var _tip_timer: float = 0.0
const TIP_ROTATION_INTERVAL: float = 4.0


func _ready() -> void:
	if GameManager:
		GameManager.change_state(GameManager.GameState.LOADING)
	
	_show_random_tip()
	set_progress(0.0)
	
	# If SceneManager target is set but background load was not active, start background load
	if SceneManager and not SceneManager.is_loading and not SceneManager.target_scene_path.is_empty():
		SceneManager.start_background_load(SceneManager.target_scene_path)


func _process(delta: float) -> void:
	# Animated loading tip rotation
	_tip_timer += delta
	if _tip_timer >= TIP_ROTATION_INTERVAL:
		_tip_timer = 0.0
		_show_next_tip()
	
	# Poll background load progress if SceneManager is loading
	if SceneManager and SceneManager.is_loading:
		var prog: float = SceneManager.poll_background_load(delta)
		set_progress(prog)


## Updates progress bar UI (0.0 to 1.0).
func set_progress(val: float) -> void:
	var percent: float = clampf(val, 0.0, 1.0) * 100.0
	if progress_bar:
		progress_bar.value = percent
	if status_label:
		status_label.text = "Loading... %d%%" % int(percent)


func _show_random_tip() -> void:
	if LOADING_TIPS.size() > 0 and tip_label:
		_current_tip_index = randi() % LOADING_TIPS.size()
		tip_label.text = LOADING_TIPS[_current_tip_index]


func _show_next_tip() -> void:
	if LOADING_TIPS.size() > 0 and tip_label:
		_current_tip_index = (_current_tip_index + 1) % LOADING_TIPS.size()
		tip_label.text = LOADING_TIPS[_current_tip_index]
