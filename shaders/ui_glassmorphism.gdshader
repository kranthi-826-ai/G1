shader_type canvas_item;

uniform vec4 glass_color : source_color = vec4(0.08, 0.10, 0.15, 0.65);
uniform vec4 border_color : source_color = vec4(0.42, 0.36, 0.91, 0.5);
uniform vec4 highlight_color : source_color = vec4(0.0, 0.81, 0.79, 0.8);
uniform float border_thickness : hint_range(0.0, 10.0) = 1.5;
uniform float corner_radius : hint_range(0.0, 0.5) = 0.08;
uniform float shine_speed : hint_range(0.0, 5.0) = 0.8;
uniform float shine_width : hint_range(0.0, 1.0) = 0.15;

void fragment() {
	vec2 uv = UV;
	
	// Base glass color with subtle vertical gradient
	vec4 col = glass_color;
	col.rgb += vec3(0.03, 0.04, 0.06) * (1.0 - uv.y);
	
	// Animated diagonal sweep highlight
	float time_sweep = fract(TIME * shine_speed * 0.2);
	float sweep_line = smoothstep(time_sweep - shine_width, time_sweep, uv.x + uv.y * 0.5) - smoothstep(time_sweep, time_sweep + shine_width, uv.x + uv.y * 0.5);
	col.rgb += highlight_color.rgb * sweep_line * 0.15;
	
	// Border glow detection
	vec2 border_dist = min(uv, 1.0 - uv);
	float min_dist = min(border_dist.x, border_dist.y);
	if (min_dist < (border_thickness * 0.005)) {
		float border_alpha = smoothstep(0.0, border_thickness * 0.005, min_dist);
		col = mix(border_color, col, border_alpha);
	}
	
	COLOR = col;
}
