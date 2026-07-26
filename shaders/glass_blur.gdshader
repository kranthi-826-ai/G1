shader_type canvas_item;

uniform float lod : hint_range(0.0, 5.0) = 2.5;
uniform vec4 tint_color : source_color = vec4(0.04, 0.05, 0.09, 0.65);
uniform vec4 border_color : source_color = vec4(1.0, 1.0, 1.0, 0.15);
uniform float corner_radius : hint_range(0.0, 50.0) = 16.0;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	vec4 screen_color = textureLod(screen_texture, SCREEN_UV, lod);
	// Blend screen texture with dark glass tint
	vec4 col = mix(screen_color, tint_color, tint_color.a);
	
	// Add subtle liquid specular highlight on upper edge
	float highlight = smoothstep(0.0, 0.05, UV.y) * (1.0 - smoothstep(0.05, 0.3, UV.y)) * 0.15;
	col.rgb += vec3(highlight);
	
	COLOR = col;
}
