extends Node
## Manages persistent application settings, graphics parameters, audio levels, and control bindings.
##
## Architectural role: Runtime configuration and user preferences manager.

## Signals
signal setting_changed(section: String, key: String, value: Variant)
signal settings_saved()

## Constants
const SETTINGS_FILE_PATH: String = "user://settings.cfg"

## Default Configuration Data
var _settings_data: Dictionary = {
	"graphics": {
		"target_fps": 60,
		"msaa_3d": 0, # Off
		"shadow_quality": 1, # Medium
		"vsync_mode": 1 # Enabled
	},
	"audio": {
		"master_volume": 1.0,
		"music_volume": 0.8,
		"sfx_volume": 1.0,
		"voice_volume": 1.0
	},
	"controls": {
		"touch_sensitivity": 1.0,
		"invert_y": false
	}
}

var _config_file: ConfigFile = ConfigFile.new()


func _ready() -> void:
	pass


## Initializes the SettingsManager foundation.
func initialize() -> void:
	load_settings()
	apply_settings()
	print("[SettingsManager] Initialized successfully.")


## Loads settings from user config file.
func load_settings() -> void:
	var error: Error = _config_file.load(SETTINGS_FILE_PATH)
	if error != OK:
		print("[SettingsManager] No existing settings file found or failed to load. Saving defaults.")
		save_settings()
		return
	
	for section in _settings_data.keys():
		if _config_file.has_section(section):
			for key in _settings_data[section].keys():
				if _config_file.has_section_key(section, key):
					_settings_data[section][key] = _config_file.get_value(section, key, _settings_data[section][key])


## Saves settings to user config file.
func save_settings() -> void:
	for section in _settings_data.keys():
		for key in _settings_data[section].keys():
			_config_file.set_value(section, key, _settings_data[section][key])
	
	var error: Error = _config_file.save(SETTINGS_FILE_PATH)
	if error == OK:
		print("[SettingsManager] Settings successfully saved to: %s" % SETTINGS_FILE_PATH)
		settings_saved.emit()
	else:
		push_error("[SettingsManager] Failed to save settings to file. Error code: %d" % error)


## Applies runtime settings to engine systems.
func apply_settings() -> void:
	# FPS Limit
	var fps: int = get_setting("graphics", "target_fps", 60)
	Engine.max_fps = fps
	
	# Apply Audio Volumes
	if AudioManager:
		AudioManager.set_bus_volume(AudioManager.BUS_MASTER, get_setting("audio", "master_volume", 1.0))
		AudioManager.set_bus_volume(AudioManager.BUS_MUSIC, get_setting("audio", "music_volume", 0.8))
		AudioManager.set_bus_volume(AudioManager.BUS_SFX, get_setting("audio", "sfx_volume", 1.0))
		AudioManager.set_bus_volume(AudioManager.BUS_VOICE, get_setting("audio", "voice_volume", 1.0))


## Retrieves a specific setting value.
func get_setting(section: String, key: String, default_val: Variant = null) -> Variant:
	if _settings_data.has(section) and _settings_data[section].has(key):
		return _settings_data[section][key]
	return default_val


## Modifies a specific setting value.
func set_setting(section: String, key: String, val: Variant) -> void:
	if not _settings_data.has(section):
		_settings_data[section] = {}
	
	_settings_data[section][key] = val
	setting_changed.emit(section, key, val)
