class_name DynamicCrosshair
extends Control
## Dynamic reticle crosshair expanding on movement, contracting on ADS, and highlighting red on target hover.

@export var top_line: ColorRect
@export var bottom_line: ColorRect
@export var left_line: ColorRect
@export var right_line: ColorRect

@export var default_gap: float = 12.0
@export var max_gap: float = 36.0
@export var ads_gap: float = 4.0

var _current_gap: float = 12.0
var _target_color: Color = Color(0.0, 0.81, 0.79, 0.95)


func _process(delta: float) -> void:
	_update_crosshair_expansion(delta)
	_update_crosshair_raycast_target()


## Updates crosshair gap expansion based on movement velocity and ADS state.
func _update_expansion_with_speed(speed: float, is_aiming: bool) -> void:
	var target_g: float = default_gap
	if is_aiming:
		target_g = ads_gap
	else:
		target_g = default_gap + (speed * 2.5)
		target_g = clampf(target_g, default_gap, max_gap)
	
	_current_gap = lerp(_current_gap, target_g, 0.15)


func _update_crosshair_expansion(delta: float) -> void:
	_current_gap = lerp(_current_gap, _current_gap, delta * 14.0)
	
	if top_line:
		top_line.position.y = -_current_gap - top_line.size.y
		top_line.color = _target_color
	if bottom_line:
		bottom_line.position.y = _current_gap
		bottom_line.color = _target_color
	if left_line:
		left_line.position.x = -_current_gap - left_line.size.x
		left_line.color = _target_color
	if right_line:
		right_line.position.x = _current_gap
		right_line.color = _target_color


func set_target_state(is_targeting_enemy: bool) -> void:
	if is_targeting_enemy:
		_target_color = Color(1.0, 0.28, 0.34, 0.95) # Red target highlight
	else:
		_target_color = Color(0.0, 0.81, 0.79, 0.95) # Cyan default


func _update_crosshair_raycast_target() -> void:
	var viewport: Viewport = get_viewport()
	if not viewport:
		return
	
	var cam: Camera3D = viewport.get_camera_3d()
	if not cam:
		return
	
	var center: Vector2 = viewport.get_visible_rect().size * 0.5
	var ray_origin: Vector3 = cam.project_ray_origin(center)
	var ray_dir: Vector3 = cam.project_ray_normal(center)
	
	var space_state: PhysicsDirectSpaceState3D = cam.get_world_3d().direct_space_state
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_origin + ray_dir * 100.0,
		1 | 4
	)
	
	var result: Dictionary = space_state.intersect_ray(query)
	if result:
		var collider: Object = result.collider
		if collider and (collider.has_method("take_damage") or (collider.get_parent() and collider.get_parent().has_method("take_damage"))):
			set_target_state(true)
			return
	
	set_target_state(false)
