extends Node
## Manages secure local save system and serialization of application state.
##
## Architectural role: File I/O and persistence coordinator.

## Signals
signal save_completed(slot_name: String)
signal load_completed(slot_name: String)
signal save_failed(slot_name: String, error_message: String)

## Constants
const DEFAULT_SAVE_SLOT: String = "profile_save"
const SAVE_DIRECTORY: String = "user://save/"
const SAVE_EXTENSION: String = ".json"


func _ready() -> void:
	pass


## Initializes the SaveManager foundation.
func initialize() -> void:
	_ensure_save_directory()
	print("[SaveManager] Initialized successfully.")


## Saves a dictionary of data to a named save slot.
func save_data(slot_name: String, data: Dictionary) -> bool:
	_ensure_save_directory()
	var file_path: String = _get_slot_path(slot_name)
	var json_string: String = JSON.stringify(data, "\t")
	
	var file: FileAccess = FileAccess.open(file_path, FileAccess.WRITE)
	if not file:
		var err_code: Error = FileAccess.get_open_error()
		var msg: String = "Could not open save file for writing: %s (Error code: %d)" % [file_path, err_code]
		push_error("[SaveManager] " + msg)
		save_failed.emit(slot_name, msg)
		return false
	
	file.store_string(json_string)
	file.close()
	print("[SaveManager] Data saved successfully to slot: %s" % slot_name)
	save_completed.emit(slot_name)
	return true


## Loads data dictionary from a named save slot.
func load_data(slot_name: String) -> Dictionary:
	var file_path: String = _get_slot_path(slot_name)
	if not FileAccess.file_exists(file_path):
		print("[SaveManager] Save slot file does not exist: %s. Returning empty dictionary." % slot_name)
		return {}
	
	var file: FileAccess = FileAccess.open(file_path, FileAccess.READ)
	if not file:
		push_error("[SaveManager] Failed to read save file: %s" % file_path)
		return {}
	
	var content: String = file.get_as_text()
	file.close()
	
	var json: JSON = JSON.new()
	var parse_error: Error = json.parse(content)
	if parse_error != OK:
		push_error("[SaveManager] JSON parse error in save slot %s: %s" % [slot_name, json.get_error_message()])
		return {}
	
	if json.data is Dictionary:
		load_completed.emit(slot_name)
		return json.data as Dictionary
	
	return {}


## Checks if a save slot file exists.
func has_save(slot_name: String) -> bool:
	return FileAccess.file_exists(_get_slot_path(slot_name))


## Removes a save slot file.
func delete_save(slot_name: String) -> bool:
	var file_path: String = _get_slot_path(slot_name)
	if FileAccess.file_exists(file_path):
		var err: Error = DirAccess.remove_absolute(file_path)
		return err == OK
	return false


func _get_slot_path(slot_name: String) -> String:
	return SAVE_DIRECTORY + slot_name + SAVE_EXTENSION


func _ensure_save_directory() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIRECTORY):
		DirAccess.make_dir_recursive_absolute(SAVE_DIRECTORY)
