class_name TargetDummy
extends StaticBody3D
## Tactical 3D target dummy for testing raycast hit detection, headshots, and damage output.

@export var max_health: float = 100.0
@export var health_label: Label3D
@export var status_label: Label3D
@export var mesh_body: MeshInstance3D
@export var mesh_head: MeshInstance3D

var current_health: float = 100.0
var is_destroyed: bool = false


func _ready() -> void:
	current_health = max_health
	_update_ui("READY", 0.0, false)


## Called when hit by weapon raycast.
func take_damage(amount: float, is_headshot: bool, hit_point: Vector3, hit_normal: Vector3) -> void:
	if is_destroyed:
		return
	
	current_health = maxf(0.0, current_health - amount)
	
	_update_ui("HIT", amount, is_headshot)
	_spawn_floating_damage_text(amount, is_headshot, hit_point)
	
	if current_health <= 0.0:
		_on_destroyed()


func _on_destroyed() -> void:
	is_destroyed = true
	if status_label:
		status_label.text = "DESTROYED!"
		status_label.modulate = Color(1.0, 0.2, 0.2)
	
	if mesh_body:
		mesh_body.visible = false
	if mesh_head:
		mesh_head.visible = false
	
	# Respawn after 3 seconds
	get_tree().create_timer(3.0).timeout.connect(respawn)


func respawn() -> void:
	is_destroyed = false
	current_health = max_health
	
	if mesh_body:
		mesh_body.visible = true
	if mesh_head:
		mesh_head.visible = true
	
	_update_ui("READY", 0.0, false)


func _update_ui(state: String, last_dmg: float, is_headshot: bool) -> void:
	if health_label:
		health_label.text = "HP: %d/%d" % [int(current_health), int(max_health)]
	
	if status_label and state == "HIT":
		var hs_str: String = " HEADSHOT!" if is_headshot else ""
		status_label.text = "-%d%s" % [int(last_dmg), hs_str]
		status_label.modulate = Color(1.0, 0.3, 0.3) if is_headshot else Color(1.0, 0.8, 0.3)


func _spawn_floating_damage_text(dmg: float, is_headshot: bool, hit_pos: Vector3) -> void:
	var label3d: Label3D = Label3D.new()
	label3d.text = "-%d%s" % [int(dmg), "!" if is_headshot else ""]
	label3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label3d.modulate = Color(1.0, 0.2, 0.2) if is_headshot else Color(1.0, 0.85, 0.3)
	label3d.font_size = 28 if is_headshot else 20
	label3d.global_position = hit_pos + Vector3(0, 0.5, 0)
	
	get_tree().root.add_child(label3d)
	
	var tween: Tween = create_tween()
	tween.tween_property(label3d, "global_position:y", label3d.global_position.y + 0.6, 0.6)
	tween.parallel().tween_property(label3d, "modulate:a", 0.0, 0.6)
	tween.tween_callback(label3d.queue_free)
