class_name WeaponManager
extends Node3D
## Central weapon inventory and switching manager for PRISM.
##
## Manages primary and secondary weapon slots, switching timers, input routing,
## and signals for dynamic HUD ammo displays.

signal weapon_switched(weapon_name: String, slot_index: int)
signal ammo_updated(current_ammo: int, reserve_ammo: int)
signal reload_progress(is_reloading: bool, duration: float)

@export var primary_weapon_data: WeaponData = preload("res://resources/weapons/assault_rifle.tres")
@export var secondary_weapon_data: WeaponData = preload("res://resources/weapons/pistol.tres")
@export var base_weapon_prefab: PackedScene = preload("res://scenes/weapons/BaseWeapon.tscn")

enum Slot {
	PRIMARY = 0,
	SECONDARY = 1
}

var current_slot: Slot = Slot.PRIMARY
var active_weapon: BaseWeapon
var weapons: Array[BaseWeapon] = [null, null]
var is_switching: bool = false


func _ready() -> void:
	_initialize_weapons()


func _unhandled_input(event: InputEvent) -> void:
	if is_switching:
		return
	
	if event.is_action_pressed(&"weapon_next") or (event is InputEventKey and event.pressed and event.keycode == KEY_1):
		switch_to_slot(Slot.PRIMARY)
	elif event.is_action_pressed(&"weapon_previous") or (event is InputEventKey and event.pressed and event.keycode == KEY_2):
		switch_to_slot(Slot.SECONDARY)
	elif event.is_action_pressed(&"reload"):
		reload_active_weapon()


func _physics_process(_delta: float) -> void:
	if not active_weapon or is_switching:
		return
	
	# Mouse firing only when captured; Touch firing allowed if touch is enabled
	var is_mouse_captured: bool = (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)
	var is_touch_firing: bool = Input.is_action_pressed(&"fire") and (InputManager and InputManager.is_touch_enabled)
	
	if not is_mouse_captured and not is_touch_firing:
		return
	
	var fire_pressed: bool = false
	if active_weapon.weapon_data.fire_mode == WeaponData.FireMode.AUTOMATIC:
		fire_pressed = Input.is_action_pressed(&"fire")
	else:
		fire_pressed = Input.is_action_just_pressed(&"fire")
	
	if fire_pressed:
		var cam_transform: Transform3D = Transform3D.IDENTITY
		var viewport: Viewport = get_viewport()
		if viewport and viewport.get_camera_3d():
			cam_transform = viewport.get_camera_3d().global_transform
		else:
			cam_transform = global_transform
		
		active_weapon.fire(cam_transform)


## Initializes primary and secondary weapon nodes.
func _initialize_weapons() -> void:
	if primary_weapon_data and base_weapon_prefab:
		var w1: BaseWeapon = base_weapon_prefab.instantiate() as BaseWeapon
		add_child(w1)
		w1.setup_weapon(primary_weapon_data)
		w1.ammo_changed.connect(_on_weapon_ammo_changed)
		w1.reloading_state_changed.connect(_on_weapon_reloading_changed)
		weapons[Slot.PRIMARY] = w1
	
	if secondary_weapon_data and base_weapon_prefab:
		var w2: BaseWeapon = base_weapon_prefab.instantiate() as BaseWeapon
		add_child(w2)
		w2.setup_weapon(secondary_weapon_data)
		w2.ammo_changed.connect(_on_weapon_ammo_changed)
		w2.reloading_state_changed.connect(_on_weapon_reloading_changed)
		weapons[Slot.SECONDARY] = w2
	
	switch_to_slot(Slot.PRIMARY)


## Switches active weapon slot.
func switch_to_slot(slot: Slot) -> void:
	if is_switching or (active_weapon and current_slot == slot and active_weapon.visible):
		return
	
	is_switching = true
	current_slot = slot
	
	for i in range(weapons.size()):
		if weapons[i]:
			weapons[i].visible = (i == current_slot)
	
	active_weapon = weapons[current_slot]
	
	if AudioManager:
		AudioManager.play_sfx("res://assets/audio/sfx/weapon_switch.wav", 0.0, -3.0)
	
	if active_weapon:
		weapon_switched.emit(active_weapon.weapon_data.weapon_name, current_slot)
		ammo_updated.emit(active_weapon.current_ammo, active_weapon.reserve_ammo)
	
	get_tree().create_timer(0.3).timeout.connect(func(): is_switching = false)


## Triggers reload on active weapon.
func reload_active_weapon() -> void:
	if active_weapon:
		active_weapon.reload()


func _on_weapon_ammo_changed(current: int, reserve: int) -> void:
	ammo_updated.emit(current, reserve)


func _on_weapon_reloading_changed(is_reloading: bool, duration: float) -> void:
	reload_progress.emit(is_reloading, duration)
