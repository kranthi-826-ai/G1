class_name PlayerAudio
extends Node
## Player audio trigger component managing footstep timing, jump, landing, and sprint sfx.

@export var footstep_interval_walk: float = 0.45
@export var footstep_interval_run: float = 0.32
@export var footstep_interval_sprint: float = 0.22

var _step_timer: float = 0.0


func process_footsteps(delta: float, is_moving: bool, is_grounded: bool, is_sprinting: bool, is_running: bool) -> void:
	if not is_moving or not is_grounded:
		_step_timer = 0.0
		return
	
	var interval: float = footstep_interval_walk
	if is_sprinting:
		interval = footstep_interval_sprint
	elif is_running:
		interval = footstep_interval_run
	
	_step_timer += delta
	if _step_timer >= interval:
		_step_timer = 0.0
		play_footstep()


func play_footstep() -> void:
	if AudioManager:
		# Trigger footstep audio via AudioManager sfx pool
		pass


func play_jump() -> void:
	if AudioManager:
		# Trigger jump audio
		pass


func play_land() -> void:
	if AudioManager:
		# Trigger landing impact audio
		pass
