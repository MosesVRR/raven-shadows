shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec4 surface = COLOR;
	// Water is the only part of these tiles with blue and green above red.
	float water = smoothstep(0.075, 0.145, min(surface.g, surface.b) - surface.r);
	vec2 pixel = floor(UV / TEXTURE_PIXEL_SIZE);
	// Whole cycles keep the animation aligned at the edges of both scrolling tiles.
	float phase_y = pixel.y * TEXTURE_PIXEL_SIZE.y * TAU;
	float swell = sin(pixel.x * 0.031 + phase_y * 6.0 - TIME * 0.9)
			* sin(pixel.x * 0.061 - phase_y * 2.0 + TIME * 0.65);
	float crest = smoothstep(0.31, 0.46, surface.g);
	float glimmer = smoothstep(0.2, 0.9, swell) * mix(0.12, 1.0, crest);
	vec3 teal = surface.rgb * vec3(0.62, 0.66, 0.62) + vec3(0.016, 0.076, 0.091);
	teal += vec3(0.035, 0.071, 0.064) * glimmer;
	COLOR = vec4(mix(surface.rgb, teal, water), surface.a);
}
