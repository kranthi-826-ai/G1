class_name TouchHUD
extends CanvasLayer
## Premium mobile HUD container supporting multi-touch joysticks, dynamic crosshair, ammo panel, and animated action buttons.

@export var joystick: PrismVirtualJoystick

@export var sprint_btn: Button
@export var fire_btn: Button
@export var aim_btn: Button
@export var jump_btn: Button
@export var reload_btn: Button
@export var grenade_btn: Button
@export var switch_weapon_btn: Button
@export var crouch_btn: Button
@export var pause_btn: Button

@export_group("Combat HUD Binds")
@export var weapon_name_label: Label
@export var ammo_label: Label
@export var reload_progress_bar: ProgressBar

## Action Signals
signal action_pressed(action_name: String)
signal action_released(action_name: String)


func _ready() -> void:
	layer = 50
	_setup_touch_buttons()
	_connect_weapon_manager_deferred.call_deferred()


func _setup_touch_buttons() -> void:
	_bind_button(sprint_btn, "sprint")
	_bind_button(fire_btn, "fire")
	_bind_button(aim_btn, "aim")
	_bind_button(jump_btn, "jump")
	_bind_button(reload_btn, "reload")
	_bind_button(grenade_btn, "grenade")
	_bind_button(switch_weapon_btn, "weapon_next")
	_bind_button(crouch_btn, "crouch")
	_bind_button(pause_btn, "pause")


func _bind_button(btn: Button, action_name: String) -> void:
	if not btn:
		return
	
	btn.button_down.connect(func():
		Input.action_press(action_name)
		action_pressed.emit(action_name)
		_animate_btn_feedback(btn, true)
	)
	
	btn.button_up.connect(func():
		Input.action_release(action_name)
		action_released.emit(action_name)
		_animate_btn_feedback(btn, false)
	)


func _animate_btn_feedback(btn: Button, pressed: bool) -> void:
	var tween: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var target_scale: Vector2 = Vector2(0.9, 0.9) if pressed else Vector2.ONE
	tween.tween_property(btn, "scale", target_scale, 0.1)


func _connect_weapon_manager_deferred() -> void:
	var parent: Node = get_parent()
	if parent and parent.has_node("WeaponManager"):
		var wm: WeaponManager = parent.get_node("WeaponManager") as WeaponManager
		if wm:
			wm.weapon_switched.connect(update_weapon_name)
			wm.ammo_updated.connect(update_ammo)
			wm.reload_progress.connect(update_reload_progress)
			if wm.active_weapon and wm.active_weapon.weapon_data:
				update_weapon_name(wm.active_weapon.weapon_data.weapon_name, wm.current_slot)
				update_ammo(wm.active_weapon.current_ammo, wm.active_weapon.reserve_ammo)


func update_weapon_name(w_name: String, _slot: int) -> void:
	if weapon_name_label:
		weapon_name_label.text = w_name.to_upper()


func update_ammo(current: int, reserve: int) -> void:
	if ammo_label:
		ammo_label.text = "%d / %d" % [current, reserve]


func update_reload_progress(is_reloading: bool, duration: float) -> void:
	if reload_progress_bar:
		reload_progress_bar.visible = is_reloading
		if is_reloading:
			reload_progress_bar.value = 0.0
			var tween: Tween = create_tween()
			tween.tween_property(reload_progress_bar, "value", 100.0, duration)
