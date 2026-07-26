shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float wave_frequency : hint_range(1.0, 50.0) = 15.0;
uniform float wave_amplitude : hint_range(0.0, 0.1) = 0.03;
uniform vec4 glass_tint : source_color = vec4(0.54, 0.36, 0.96, 0.3); // #8B5CF6 with alpha
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	vec2 uv = SCREEN_UV;
	
	// Create circular ripple refraction centered on screen
	vec2 center = vec2(0.5, 0.5);
	float dist = distance(uv, center);
	
	float wave = sin(dist * wave_frequency - progress * 10.0) * wave_amplitude * (1.0 - progress);
	vec2 refracted_uv = uv + vec2(wave, wave);
	
	vec4 screen = textureLod(screen_texture, refracted_uv, 1.5 * (1.0 - progress));
	vec4 final_color = mix(screen, glass_tint, progress * 0.4);
	
	// Edge highlight during refraction wave
	float rim = smoothstep(progress - 0.1, progress, dist) * (1.0 - smoothstep(progress, progress + 0.1, dist));
	final_color.rgb += vec3(rim * 0.4);
	
	COLOR = final_color;
}
