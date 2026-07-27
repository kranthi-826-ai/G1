class_name WeaponData
extends Resource
## Data resource definition for PRISM weapons.
##
## Defines weapon stats, fire modes, damage values, magazine capacities, reload durations, and audio/visual resource paths.

enum WeaponType {
	PRIMARY,
	SECONDARY,
	MELEE
}

enum FireMode {
	AUTOMATIC,
	SEMI_AUTO,
	BURST
}

@export var weapon_id: String = "assault_rifle"
@export var weapon_name: String = "Assault Rifle"
@export var weapon_type: WeaponType = WeaponType.PRIMARY
@export var fire_mode: FireMode = FireMode.AUTOMATIC

@export_group("Damage & Combat")
@export var base_damage: float = 30.0
@export var headshot_multiplier: float = 2.0
@export var effective_range: float = 100.0
@export var spread_angle: float = 0.02 # Radians

@export_group("Ammo & Magazine")
@export var magazine_capacity: int = 30
@export var max_reserve_ammo: int = 120
@export var fire_rate_rpm: float = 600.0 # Shots per minute
@export var reload_duration: float = 2.2 # Seconds

@export_group("Visuals & Audio")
@export var weapon_mesh: Mesh
@export var weapon_icon: Texture2D


## Returns fire cooldown interval in seconds derived from RPM.
func get_fire_interval() -> float:
	if fire_rate_rpm <= 0.0:
		return 0.1
	return 60.0 / fire_rate_rpm
