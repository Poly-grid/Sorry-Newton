shader_type canvas_item;

group_uniforms Pixelation_And_Jitter;
uniform float pixel_size : hint_range(1.0, 10.0, 0.5) = 2.0;
uniform float jitter_amount : hint_range(0.0, 5.0, 0.1) = 1.2;
uniform float jitter_speed : hint_range(1.0, 30.0, 1.0) = 12.0;

group_uniforms Color_And_Dithering;
uniform float color_depth : hint_range(2.0, 32.0, 1.0) = 16.0;
uniform float dither_intensity : hint_range(0.0, 1.0, 0.05) = 0.25;

group_uniforms Animation;
uniform float pulse_speed : hint_range(0.0, 10.0, 0.5) = 3.0;

// 4x4 Bayer matrix for ordered dithering
const mat4 BAYER_MATRIX = mat4(
	vec4(0.0 / 16.0,  8.0 / 16.0,  2.0 / 16.0, 10.0 / 16.0),
	vec4(12.0 / 16.0, 4.0 / 16.0, 14.0 / 16.0,  6.0 / 16.0),
	vec4(3.0 / 16.0, 11.0 / 16.0,  1.0 / 16.0,  9.0 / 16.0),
	vec4(15.0 / 16.0, 7.0 / 16.0, 13.0 / 16.0,  5.0 / 16.0)
);

void vertex() {
	// Simulate PSX fixed-point vertex precision jitter
	float time_step = floor(TIME * jitter_speed);
	vec2 jitter = vec2(
		sin(time_step * 12.9898 + VERTEX.y * 0.1),
		cos(time_step * 78.233 + VERTEX.x * 0.1)
	) * jitter_amount;

	// Snap vertices to a virtual pixel grid
	VERTEX += jitter;
	VERTEX = floor(VERTEX / pixel_size) * pixel_size;
}

void fragment() {
	// Calculate pixelated screen coordinates for ordered dithering
	vec2 screen_pos = floor(FRAGCOORD.xy / pixel_size);
	int x = int(mod(screen_pos.x, 4.0));
	int y = int(mod(screen_pos.y, 4.0));
	float dither = (BAYER_MATRIX[x][y] - 0.5) * dither_intensity;

	vec4 tex_color = texture(TEXTURE, UV) * COLOR;

	// Subtle brightness pulse for loading text
	float pulse = 0.85 + 0.15 * sin(TIME * pulse_speed);
	tex_color.rgb *= pulse;

	// Apply dithering and quantize color to simulate 15-bit PSX color depth
	vec3 quantized_color = tex_color.rgb + dither;
	quantized_color = floor(quantized_color * color_depth + 0.5) / color_depth;

	// Hard alpha cutoff to prevent smooth anti-aliasing
	float alpha = step(0.4, tex_color.a);

	COLOR = vec4(quantized_color, alpha);
}
