shader_type canvas_item;

uniform float scanline_opacity : hint_range(0.0, 0.5) = 0.14;
uniform float scanline_density : hint_range(100.0, 800.0) = 360.0;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.35;
uniform float flicker_speed : hint_range(0.0, 20.0) = 4.0;

void fragment() {
	vec2 uv = UV;
	float wave = sin(uv.y * scanline_density * 3.14159265 + TIME * flicker_speed);
	float scan = (wave * 0.5 + 0.5) * scanline_opacity;

	vec2 centered = uv - vec2(0.5);
	float dist = dot(centered, centered);
	float vignette = clamp(dist * vignette_strength * 2.2, 0.0, 0.55);

	float alpha = clamp(scan + vignette, 0.0, 0.65);
	COLOR = vec4(0.01, 0.04, 0.08, alpha);
}
