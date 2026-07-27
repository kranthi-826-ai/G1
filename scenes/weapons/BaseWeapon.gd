class_name BaseWeapon
extends Node3D
## Base class for all modular weapons in PRISM.
##
## Manages weapon data stats, raycast shooting, hit detection, muzzle flash,
## bullet tracers, impact VFX, ammo tracking, and reload state machine.

signal ammo_changed(current: int, reserve: int)
signal reloading_state_changed(is_reloading: bool, duration: float)
signal shot_fired

@export var weapon_data: WeaponData
@export var raycast: RayCast3D
@export var muzzle_point: Marker3D
@export var muzzle_light: OmniLight3D
@export var muzzle_mesh: MeshInstance3D

var current_ammo: int = 0
var reserve_ammo: int = 0
var is_reloading: bool = false

var _fire_timer: float = 0.0
var _muzzle_flash_timer: float = 0.0


func _ready() -> void:
	if weapon_data:
		setup_weapon(weapon_data)


func _process(delta: float) -> void:
	if _fire_timer > 0.0:
		_fire_timer -= delta
	
	if _muzzle_flash_timer > 0.0:
		_muzzle_flash_timer -= delta
		if _muzzle_flash_timer <= 0.0:
			_hide_muzzle_flash()


## Initializes weapon stats from WeaponData resource.
func setup_weapon(data: WeaponData) -> void:
	weapon_data = data
	current_ammo = weapon_data.magazine_capacity
	reserve_ammo = weapon_data.max_reserve_ammo
	
	if raycast:
		raycast.target_position = Vector3(0, 0, -weapon_data.effective_range)
		raycast.enabled = true
	
	_hide_muzzle_flash()
	ammo_changed.emit(current_ammo, reserve_ammo)


## Returns true if weapon is ready to fire.
func can_fire() -> bool:
	return _fire_timer <= 0.0 and not is_reloading and current_ammo > 0


## Executes a single shot.
func fire(cam_transform: Transform3D) -> bool:
	if not can_fire():
		if current_ammo <= 0 and not is_reloading:
			if AudioManager:
				AudioManager.play_sfx("res://assets/audio/sfx/empty_click.wav", 1.0, -4.0)
		return false
	
	current_ammo -= 1
	_fire_timer = weapon_data.get_fire_interval()
	
	# Show muzzle flash
	_show_muzzle_flash()
	
	# Play firing audio sfx
	if AudioManager:
		AudioManager.play_sfx("res://assets/audio/sfx/weapon_fire.wav", 1.0, -2.0)
	
	shot_fired.emit()
	ammo_changed.emit(current_ammo, reserve_ammo)
	
	# Perform raycast shooting
	_perform_raycast_shot(cam_transform)
	return true


## Reloads magazine from reserve ammo.
func reload() -> void:
	if is_reloading or current_ammo >= weapon_data.magazine_capacity or reserve_ammo <= 0:
		return
	
	is_reloading = true
	reloading_state_changed.emit(true, weapon_data.reload_duration)
	
	if AudioManager:
		AudioManager.play_sfx("res://assets/audio/sfx/weapon_reload.wav", 1.0, -3.0)
	
	get_tree().create_timer(weapon_data.reload_duration).timeout.connect(func():
		var needed: int = weapon_data.magazine_capacity - current_ammo
		var add_amt: int = min(needed, reserve_ammo)
		current_ammo += add_amt
		reserve_ammo -= add_amt
		is_reloading = false
		reloading_state_changed.emit(false, 0.0)
		ammo_changed.emit(current_ammo, reserve_ammo)
	)


func _perform_raycast_shot(cam_transform: Transform3D) -> void:
	# Calculate origin and direction
	var origin: Vector3 = cam_transform.origin
	var forward: Vector3 = -cam_transform.basis.z
	
	# Add slight spread
	var spread: Vector3 = Vector3(
		randf_range(-weapon_data.spread_angle, weapon_data.spread_angle),
		randf_range(-weapon_data.spread_angle, weapon_data.spread_angle),
		0.0
	)
	var dir: Vector3 = (forward + cam_transform.basis * spread).normalized()
	
	# Collect parent player RID for exclusion
	var exclude_rids: Array[RID] = []
	var p: Node = get_parent()
	while p:
		if p is CharacterBody3D:
			exclude_rids.append((p as CharacterBody3D).get_rid())
			break
		p = p.get_parent()
	
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		origin,
		origin + dir * weapon_data.effective_range,
		1 | 4, # Hit environment & targets
		exclude_rids
	)
	
	var result: Dictionary = space_state.intersect_ray(query)
	var hit_point: Vector3 = origin + dir * weapon_data.effective_range
	
	if result:
		hit_point = result.position
		var collider: Object = result.collider
		var normal: Vector3 = result.normal
		
		# Check headshot
		var is_headshot: bool = false
		if collider is CollisionShape3D and "head" in collider.name.to_lower():
			is_headshot = true
		
		var final_damage: float = weapon_data.base_damage * (weapon_data.headshot_multiplier if is_headshot else 1.0)
		
		# Apply damage if target implements damage handling
		if collider and collider.has_method("take_damage"):
			collider.take_damage(final_damage, is_headshot, hit_point, normal)
		elif collider and collider.get_parent() and collider.get_parent().has_method("take_damage"):
			collider.get_parent().take_damage(final_damage, is_headshot, hit_point, normal)
		
		_spawn_impact_vfx(hit_point, normal)
	
	_spawn_tracer_vfx(muzzle_point.global_position if muzzle_point else global_position, hit_point)


func _show_muzzle_flash() -> void:
	_muzzle_flash_timer = 0.05
	if muzzle_light:
		muzzle_light.visible = true
	if muzzle_mesh:
		muzzle_mesh.visible = true


func _hide_muzzle_flash() -> void:
	if muzzle_light:
		muzzle_light.visible = false
	if muzzle_mesh:
		muzzle_mesh.visible = false


func _spawn_tracer_vfx(start_pos: Vector3, end_pos: Vector3) -> void:
	var tracer: MeshInstance3D = MeshInstance3D.new()
	var immediate_mesh: ImmediateMesh = ImmediateMesh.new()
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	
	mat.albedo_color = Color(1.0, 0.85, 0.4, 0.8)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.85, 0.4, 1)
	mat.emission_energy_multiplier = 3.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	
	tracer.mesh = immediate_mesh
	tracer.material_override = mat
	
	get_tree().root.add_child(tracer)
	
	immediate_mesh.clear_surfaces()
	immediate_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	immediate_mesh.surface_add_vertex(start_pos)
	immediate_mesh.surface_add_vertex(end_pos)
	immediate_mesh.surface_end()
	
	var tween: Tween = create_tween()
	tween.tween_property(mat, "albedo_color:a", 0.0, 0.08)
	tween.tween_callback(tracer.queue_free)


func _spawn_impact_vfx(hit_pos: Vector3, hit_norm: Vector3) -> void:
	var spark: MeshInstance3D = MeshInstance3D.new()
	var sphere: SphereMesh = SphereMesh.new()
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	
	sphere.radius = 0.08
	sphere.height = 0.16
	mat.albedo_color = Color(1.0, 0.7, 0.2, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.7, 0.2, 1)
	mat.emission_energy_multiplier = 4.0
	
	spark.mesh = sphere
	spark.material_override = mat
	spark.global_position = hit_pos + hit_norm * 0.05
	
	get_tree().root.add_child(spark)
	
	var tween: Tween = create_tween()
	tween.tween_property(spark, "scale", Vector3.ZERO, 0.15)
	tween.tween_callback(spark.queue_free)
