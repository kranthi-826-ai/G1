class_name BackdropParticles
extends Control
## Animated tactical background backdrop featuring glowing particles, animated grid lines, and ambient gradient motion.

@export var particle_count: int = 24
@export var float_speed: float = 20.0

var _particles: Array[Dictionary] = []


func _ready() -> void:
	set_process(true)
	_initialize_particles()


func _initialize_particles() -> void:
	_particles.clear()
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size == Vector2.ZERO:
		vp_size = Vector2(1280, 720)
	
	for i in range(particle_count):
		var p: Dictionary = {
			"pos": Vector2(randf() * vp_size.x, randf() * vp_size.y),
			"size": randf_range(3.0, 8.0),
			"speed": randf_range(0.5, 1.5) * float_speed,
			"alpha": randf_range(0.2, 0.7),
			"color": Color(0.42, 0.36, 0.91) if randf() > 0.4 else Color(0.0, 0.81, 0.79)
		}
		_particles.append(p)


func _process(delta: float) -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size == Vector2.ZERO:
		vp_size = Vector2(1280, 720)
	
	for p in _particles:
		p["pos"].y -= p["speed"] * delta
		if p["pos"].y < -20:
			p["pos"].y = vp_size.y + 20
			p["pos"].x = randf() * vp_size.x
	
	queue_redraw()


func _draw() -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	
	# Draw subtle background grid
	var grid_spacing: float = 60.0
	var grid_color: Color = Color(0.12, 0.15, 0.25, 0.15)
	
	var x: float = 0.0
	while x < vp_size.x:
		draw_line(Vector2(x, 0), Vector2(x, vp_size.y), grid_color, 1.0)
		x += grid_spacing
	
	var y: float = 0.0
	while y < vp_size.y:
		draw_line(Vector2(0, y), Vector2(vp_size.x, y), grid_color, 1.0)
		y += grid_spacing
	
	# Draw floating particles with glowing alpha
	for p in _particles:
		var col: Color = p["color"]
		col.a = p["alpha"]
		draw_circle(p["pos"], p["size"], col)
