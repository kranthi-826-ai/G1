extends Node
## Manages scene transitions, asynchronous loading, and scene stack operations cleanly.
##
## Architectural role: Centralized scene controller for non-blocking transitions.

## Signals
signal scene_transition_started(target_scene_path: String)
signal scene_loading_progress_updated(progress: float)
signal scene_transition_finished(scene_path: String)

## Constants
const LOADING_SCENE_PATH: String = "res://scenes/loading/Loading.tscn"
const MAIN_SCENE_PATH: String = "res://scenes/main/Main.tscn"

## Public Properties
var current_scene_path: String = "":
	get = get_current_scene_path

var target_scene_path: String = "":
	get = get_target_scene_path

var is_loading: bool = false:
	get = get_is_loading

## Private Storage
var _load_progress: Array = []
var _simulated_progress: float = 0.0


func _ready() -> void:
	var root: Window = get_tree().root
	if root.get_child_count() > 0:
		current_scene_path = root.get_child(root.get_child_count() - 1).scene_file_path


## Initializes the SceneManager foundation.
func initialize() -> void:
	print("[SceneManager] Initialized successfully.")


## Requests a smooth scene transition with progress tracking.
func change_scene_to_file(scene_path: String, use_loading_screen: bool = true) -> void:
	if is_loading:
		push_warning("[SceneManager] Scene change requested while already loading another scene.")
		return
	
	if not ResourceLoader.exists(scene_path):
		push_error("[SceneManager] Target scene path does not exist: %s" % scene_path)
		return
	
	print("[SceneManager] Initiating transition to: %s" % scene_path)
	target_scene_path = scene_path
	scene_transition_started.emit(scene_path)
	
	if use_loading_screen and scene_path != LOADING_SCENE_PATH:
		start_background_load(scene_path)
		_load_scene_direct(LOADING_SCENE_PATH)
	else:
		_load_scene_direct(scene_path)


## Asynchronously background loads a resource packed scene.
func start_background_load(scene_path: String) -> void:
	target_scene_path = scene_path
	_simulated_progress = 0.0
	var error: Error = ResourceLoader.load_threaded_request(scene_path)
	if error != OK:
		push_error("[SceneManager] Failed to start threaded load for: %s (Error code: %d)" % [scene_path, error])
	
	is_loading = true


## Polls current background load status. Call during processing when background loading.
func poll_background_load(delta: float = 0.016) -> float:
	if not is_loading or target_scene_path.is_empty():
		return 1.0
	
	var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(target_scene_path, _load_progress)
	var real_progress: float = 0.0
	if _load_progress.size() > 0:
		real_progress = _load_progress[0]
	
	# Smoothly advance progress bar to prevent abrupt visual jumps
	_simulated_progress = move_toward(_simulated_progress, maxf(real_progress, _simulated_progress + (delta * 2.5)), delta * 3.0)
	_simulated_progress = clampf(_simulated_progress, 0.0, 1.0)
	
	scene_loading_progress_updated.emit(_simulated_progress)
	
	if status == ResourceLoader.THREAD_LOAD_LOADED or _simulated_progress >= 0.99:
		var packed_scene: PackedScene = ResourceLoader.load_threaded_get(target_scene_path) as PackedScene
		if not packed_scene and ResourceLoader.exists(target_scene_path):
			packed_scene = load(target_scene_path) as PackedScene
		
		if packed_scene:
			is_loading = false
			var target: String = target_scene_path
			target_scene_path = ""
			get_tree().change_scene_to_packed(packed_scene)
			current_scene_path = target
			scene_transition_finished.emit(current_scene_path)
			return 1.0
	
	if status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		push_error("[SceneManager] Threaded load failed for target: %s. Falling back to direct load." % target_scene_path)
		is_loading = false
		var fallback_target: String = target_scene_path
		target_scene_path = ""
		_load_scene_direct(fallback_target)
		return 1.0
	
	return _simulated_progress


## Direct synchronous scene switch helper.
func _load_scene_direct(scene_path: String) -> void:
	var error: Error = get_tree().change_scene_to_file(scene_path)
	if error == OK:
		current_scene_path = scene_path
		scene_transition_finished.emit(current_scene_path)
	else:
		push_error("[SceneManager] Direct scene switch failed for: %s (Error: %d)" % [scene_path, error])


func get_current_scene_path() -> String:
	return current_scene_path


func get_target_scene_path() -> String:
	return target_scene_path


func get_is_loading() -> bool:
	return is_loading
