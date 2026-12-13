shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

uniform vec2 retro_resolution = vec2(426.0, 240.0);
uniform float pixelation : hint_range(0.0, 1.0) = 0.75;

uniform float color_steps : hint_range(3.0, 32.0) = 16.0;
uniform float quantization_strength : hint_range(0.0, 1.0) = 0.25;
uniform float dithering : hint_range(0.0, 1.0) = 0.16;
uniform float grain : hint_range(0.0, 0.15) = 0.018;

uniform float brown_tint : hint_range(0.0, 1.0) = 0.32;
uniform float contrast : hint_range(0.5, 2.0) = 1.12;
uniform float saturation : hint_range(0.0, 2.0) = 0.92;
uniform float brightness : hint_range(0.0, 2.0) = 1.0;
uniform float blood_red_boost : hint_range(0.0, 1.5) = 0.65;

uniform float vignette_strength : hint_range(0.0, 1.0) = 0.28;
uniform float chromatic_aberration : hint_range(0.0, 0.01) = 0.0012;

const vec3 LUMA = vec3(0.299, 0.587, 0.114);

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 grid_uv = floor(uv * retro_resolution);
	vec2 pixel_uv = mix(uv, grid_uv / retro_resolution, pixelation);

	vec2 offset = vec2(chromatic_aberration, 0.0);
	vec3 src = vec3(
		texture(screen_texture, clamp(pixel_uv + offset, 0.001, 0.999)).r,
		texture(screen_texture, clamp(pixel_uv, 0.001, 0.999)).g,
		texture(screen_texture, clamp(pixel_uv - offset, 0.001, 0.999)).b
	);

	vec3 col = (src - 0.5) * contrast + 0.5;
	col = mix(vec3(dot(col, LUMA)), col, saturation);

	float luma = dot(col, LUMA);
	vec3 sepia = vec3(luma * 1.18, luma * 0.91, luma * 0.70);
	col = mix(col, sepia, brown_tint);

	float red_mask = smoothstep(0.08, 0.32, src.r - max(src.g, src.b));
	vec3 red_shift = src * vec3(1.12, 0.55, 0.48);
	col = mix(col, red_shift, clamp(red_mask * blood_red_boost, 0.0, 1.0));
	col *= brightness;

	float steps = max(color_steps, 3.0);
	col = mix(col, floor(col * steps + 0.5) / steps, quantization_strength);

	col += (hash12(grid_uv) - 0.5) * (dithering / steps);
	col += (hash12(grid_uv + vec2(TIME * 17.0, TIME * 11.0)) - 0.5) * grain;

	vec2 vig_uv = uv * (1.0 - uv.yx);
	float vig = pow(clamp(vig_uv.x * vig_uv.y * 16.0, 0.0, 1.0), 0.30);
	col *= mix(1.0 - vignette_strength, 1.0, vig);

	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
