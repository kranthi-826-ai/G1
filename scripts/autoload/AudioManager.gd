extends Node
## Manages application audio channels, sound effects, music playback, and voice audio buses.
##
## Architectural role: Centralized audio playback and volume control system.

## Signals
signal volume_changed(bus_name: String, linear_volume: float)
signal music_started(stream_path: String)
signal music_stopped()

## Bus Constants
const BUS_MASTER: String = "Master"
const BUS_MUSIC: String = "Music"
const BUS_SFX: String = "SFX"
const BUS_VOICE: String = "Voice"

const MIN_DB: float = -80.0
const MAX_DB: float = 0.0

## Private Audio Players
var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _voice_player: AudioStreamPlayer

const MAX_POOL_SFX: int = 12


func _ready() -> void:
	_ensure_audio_buses()
	_setup_audio_players()


## Initializes the AudioManager foundation.
func initialize() -> void:
	_ensure_audio_buses()
	print("[AudioManager] Initialized successfully.")


## Plays background music track.
func play_music(stream: Variant, fade_duration: float = 0.5) -> void:
	var audio_stream: AudioStream = _resolve_audio_stream(stream)
	if not audio_stream:
		return
	
	_music_player.stream = audio_stream
	_music_player.play()
	music_started.emit(audio_stream.resource_path)
	print("[AudioManager] Playing music track: %s" % audio_stream.resource_path)


## Stops current music track.
func stop_music() -> void:
	if _music_player and _music_player.playing:
		_music_player.stop()
		music_stopped.emit()


## Plays a 2D sound effect using pooled players.
func play_sfx(stream: Variant, pitch_scale: float = 1.0, _volume_db: float = 0.0) -> void:
	var audio_stream: AudioStream = _resolve_audio_stream(stream)
	if not audio_stream:
		return
	
	var player: AudioStreamPlayer = _get_available_sfx_player()
	if player:
		player.stream = audio_stream
		player.pitch_scale = pitch_scale
		player.volume_db = _volume_db
		player.play()


func set_bus_volume(bus_name: String, linear_val: float) -> void:
	_ensure_audio_buses()
	var bus_idx: int = AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		push_warning("[AudioManager] Audio bus does not exist: %s" % bus_name)
		return
	
	var clamped_linear: float = clampf(linear_val, 0.0, 1.0)
	var db_val: float = linear_to_db(clamped_linear) if clamped_linear > 0.0001 else MIN_DB
	AudioServer.set_bus_volume_db(bus_idx, db_val)
	volume_changed.emit(bus_name, clamped_linear)


func get_bus_volume(bus_name: String) -> float:
	_ensure_audio_buses()
	var bus_idx: int = AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		return 0.0
	
	var db_val: float = AudioServer.get_bus_volume_db(bus_idx)
	return db_to_linear(db_val)


func _resolve_audio_stream(source: Variant) -> AudioStream:
	if source is AudioStream:
		return source as AudioStream
	elif source is String and ResourceLoader.exists(source as String):
		return load(source as String) as AudioStream
	return null


func _setup_audio_players() -> void:
	if not _music_player:
		_music_player = AudioStreamPlayer.new()
		_music_player.bus = BUS_MUSIC
		add_child(_music_player)
	
	if not _voice_player:
		_voice_player = AudioStreamPlayer.new()
		_voice_player.bus = BUS_VOICE
		add_child(_voice_player)
	
	if _sfx_players.size() == 0:
		for i in range(MAX_POOL_SFX):
			var p: AudioStreamPlayer = AudioStreamPlayer.new()
			p.bus = BUS_SFX
			add_child(p)
			_sfx_players.append(p)


func _get_available_sfx_player() -> AudioStreamPlayer:
	for p in _sfx_players:
		if not p.playing:
			return p
	return _sfx_players[0]


func _ensure_audio_buses() -> void:
	for bus_name in [BUS_MUSIC, BUS_SFX, BUS_VOICE]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var idx: int = AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
