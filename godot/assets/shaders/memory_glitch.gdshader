shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float glitch_strength : hint_range(0.0, 1.0) = 0.0;

float rand(float n) {
	return fract(sin(n) * 43758.5453123);
}

void fragment() {
	if (glitch_strength <= 0.001) {
		discard;
	}
	vec2 uv = SCREEN_UV;
	float t = floor(TIME * 28.0);
	float band = floor(uv.y * 26.0);
	float band_noise = rand(band + t);

	// Horizontal slice displacement on random scan bands
	float tear = step(0.62, band_noise) * (rand(band * 3.1 + t) - 0.5) * 0.045 * glitch_strength;
	vec2 shifted_uv = vec2(clamp(uv.x + tear, 0.0, 1.0), uv.y);

	// RGB chromatic aberration split
	float rgb_offset = 0.012 * glitch_strength;
	float r = texture(screen_tex, vec2(clamp(shifted_uv.x + rgb_offset, 0.0, 1.0), shifted_uv.y)).r;
	float g = texture(screen_tex, shifted_uv).g;
	float b = texture(screen_tex, vec2(clamp(shifted_uv.x - rgb_offset, 0.0, 1.0), shifted_uv.y)).b;

	// Subtle cyan/white static flash lines
	float scan = step(0.88, rand(uv.y * 120.0 + t)) * 0.25 * glitch_strength;
	vec3 col = vec3(r, g, b) + vec3(0.0, 0.85, 1.0) * scan;

	COLOR = vec4(col, 0.92 * glitch_strength);
}
