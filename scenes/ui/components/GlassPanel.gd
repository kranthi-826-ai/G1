class_name GlassPanel
extends PanelContainer
## Glassmorphic UI panel container with animated slide/fade entry and glowing borders.

@export var animate_on_ready: bool = true
@export var slide_offset: Vector2 = Vector2(0, 30)
@export var animation_duration: float = 0.35

var _tween: Tween


func _ready() -> void:
	if animate_on_ready:
		animate_in()


## Plays smooth slide and fade-in entry animation.
func animate_in() -> void:
	if _tween and _tween.is_running():
		_tween.kill()
	
	modulate.a = 0.0
	position += slide_offset
	
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "modulate:a", 1.0, animation_duration)
	_tween.tween_property(self, "position", position - slide_offset, animation_duration)


## Plays smooth slide and fade-out exit animation.
func animate_out(on_complete_callable: Callable = Callable()) -> void:
	if _tween and _tween.is_running():
		_tween.kill()
	
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tween.tween_property(self, "modulate:a", 0.0, animation_duration)
	_tween.tween_property(self, "position", position + slide_offset, animation_duration)
	
	if on_complete_callable.is_valid():
		_tween.chain().tween_callback(on_complete_callable)
