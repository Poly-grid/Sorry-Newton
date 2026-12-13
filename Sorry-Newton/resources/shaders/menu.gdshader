shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

uniform vec2 retro_resolution = vec2(320.0, 180.0); // Resolución más baja = píxeles más grandes
uniform float pixelation : hint_range(0.0, 1.0) = 0.90;
uniform float color_steps : hint_range(3.0, 32.0) = 12.0; // Menos pasos = bandas de color más marcadas
uniform float quantization_strength : hint_range(0.0, 1.0) = 0.45;
uniform float dithering : hint_range(0.0, 1.0) = 0.28;
uniform float grain : hint_range(0.0, 0.15) = 0.032;

uniform float brown_tint : hint_range(0.0, 1.0) = 0.45;
uniform float contrast : hint_range(0.5, 2.0) = 1.24;
uniform float saturation : hint_range(0.0, 2.0) = 0.85;
uniform float brightness : hint_range(0.0, 2.0) = 1.02;
uniform float blood_red_boost : hint_range(0.0, 1.5) = 0.90;

uniform float vignette_strength : hint_range(0.0, 1.0) = 0.45;
uniform float chromatic_aberration : hint_range(0.0, 0.01) = 0.0024;

// --- PARÁMETROS DE MONITOR ---
uniform float crt_curvature : hint_range(0.0, 0.2) = 0.065;
uniform float scanline_strength : hint_range(0.0, 1.0) = 0.32;
uniform float grille_strength : hint_range(0.0, 1.0) = 0.18;

const vec3 LUMA = vec3(0.299, 0.587, 0.114);

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Función para abombar ligeramente las esquinas como un tubo CRT
vec2 curve_uv(vec2 uv) {
	vec2 centered = uv * 2.0 - 1.0;
	vec2 offset = centered.yx * centered.yx * crt_curvature;
	centered += centered * offset;
	return centered * 0.5 + 0.5;
}

void fragment() {
	// 1. Aplicar curvatura de monitor
	vec2 uv = curve_uv(SCREEN_UV);

	// Si la curvatura saca las coordenadas fuera de la pantalla, pintar borde negro
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	} else {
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

		// 2. Líneas de escaneo horizontales (Scanlines)
		float scanline = sin(uv.y * retro_resolution.y * 3.14159265 * 2.0) * 0.5 + 0.5;
		col *= mix(1.0, 0.55 + 0.45 * scanline, scanline_strength);

		// 3. Rejilla vertical de fósforo RGB (Aperture Grille)
		float subpixel = mod(FRAGCOORD.x, 3.0);
		vec3 grille = vec3(
			subpixel < 1.0 ? 1.08 : 0.92,
			(subpixel >= 1.0 && subpixel < 2.0) ? 1.08 : 0.92,
			subpixel >= 2.0 ? 1.08 : 0.92
		);
		col *= mix(vec3(1.0), grille, grille_strength);

		// Viñeta usando las UVs curvadas
		vec2 vig_uv = uv * (1.0 - uv.yx);
		float vig = pow(clamp(vig_uv.x * vig_uv.y * 16.0, 0.0, 1.0), 0.30);
		col *= mix(1.0 - vignette_strength, 1.0, vig);

		COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
	}
}
