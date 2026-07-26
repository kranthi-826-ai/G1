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

var is_loading: bool = false:
	get = get_is_loading

## Private Storage
var _loading_target_path: String = ""
var _load_progress: Array = []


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
	scene_transition_started.emit(scene_path)
	
	if use_loading_screen and scene_path != LOADING_SCENE_PATH:
		_loading_target_path = scene_path
		_load_scene_direct(LOADING_SCENE_PATH)
	else:
		_load_scene_direct(scene_path)


## Asynchronously background loads a resource packed scene.
func start_background_load(scene_path: String) -> void:
	_loading_target_path = scene_path
	var error: Error = ResourceLoader.load_threaded_request(scene_path)
	if error != OK:
		push_error("[SceneManager] Failed to start threaded load for: %s (Error code: %d)" % [scene_path, error])
		return
	
	is_loading = true


## Polls current background load status. Call during processing when background loading.
func poll_background_load() -> float:
	if not is_loading or _loading_target_path.is_empty():
		return 1.0
	
	var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(_loading_target_path, _load_progress)
	var progress: float = 0.0
	if _load_progress.size() > 0:
		progress = _load_progress[0]
	
	scene_loading_progress_updated.emit(progress)
	
	match status:
		ResourceLoader.THREAD_LOAD_LOADED:
			var packed_scene: PackedScene = ResourceLoader.load_threaded_get(_loading_target_path) as PackedScene
			is_loading = false
			if packed_scene:
				get_tree().change_scene_to_packed(packed_scene)
				current_scene_path = _loading_target_path
				scene_transition_finished.emit(current_scene_path)
			_loading_target_path = ""
			return 1.0
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			push_error("[SceneManager] Background loading failed for target: %s" % _loading_target_path)
			is_loading = false
			_loading_target_path = ""
			return 0.0
		_:
			return progress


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


func get_is_loading() -> bool:
	return is_loading
