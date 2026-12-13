shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

// Resolución retro aparente.
uniform vec2 retro_resolution = vec2(426.0, 240.0);

// Intensidad de pixelación.
uniform float pixelation : hint_range(0.0, 1.0) = 0.75;

// Cuantización de color.
uniform float color_steps : hint_range(3.0, 32.0) = 16.0;
uniform float quantization_strength : hint_range(0.0, 1.0) = 0.25;

// Dithering y grano.
uniform float dithering : hint_range(0.0, 1.0) = 0.16;
uniform float grain : hint_range(0.0, 0.15) = 0.018;

// Gradación de color.
uniform float brown_tint : hint_range(0.0, 1.0) = 0.32;
uniform float contrast : hint_range(0.5, 2.0) = 1.12;
uniform float saturation : hint_range(0.0, 2.0) = 0.92;
uniform float brightness : hint_range(0.0, 2.0) = 1.0;

// Intensidad de los tonos rojizos.
uniform float blood_red_boost : hint_range(0.0, 1.5) = 0.65;

// Efectos ópticos.
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.28;
uniform float chromatic_aberration : hint_range(0.0, 0.01) = 0.0012;

// --- Efecto Setas / Alucinógeno EXTREMO ---
uniform float trip_intensity : hint_range(0.0, 1.0) = 0.85; // Por defecto alto para que lo veas al instante
uniform float wave_speed : hint_range(0.5, 6.0) = 2.6;
uniform float wave_strength : hint_range(0.0, 0.1) = 0.042; // Ondas muy fuertes
uniform float color_shift_speed : hint_range(0.0, 5.0) = 1.8;
uniform float color_shift_amount : hint_range(0.0, 1.0) = 0.85; // Cambio de color casi total
uniform float double_vision : hint_range(0.0, 0.08) = 0.025; // Efecto de visión doble


float random_noise(vec2 p) {
	return fract(
		sin(dot(p, vec2(127.1, 311.7))) * 43758.5453
	);
}

vec3 hue_shift(vec3 color, float shift) {
	const vec3 k = vec3(0.57735, 0.57735, 0.57735);
	float cos_angle = cos(shift);
	return vec3(
		color * cos_angle +
		cross(k, color) * sin(shift) +
		k * dot(k, color) * (1.0 - cos_angle)
	);
}


void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 center_offset = uv - vec2(0.5);
	float dist_from_center = length(center_offset);

	// 1. Distorsión líquida en TODA la pantalla (el mundo se derrite y respira fuerte)
	vec2 wave_offset = vec2(
		sin(uv.y * 14.0 + TIME * wave_speed) + cos(uv.x * 8.0 - TIME * wave_speed * 1.1),
		cos(uv.x * 14.0 + TIME * wave_speed) + sin(uv.y * 8.0 - TIME * wave_speed * 1.1)
	) * wave_strength * trip_intensity;

	// Respiración de zoom agresiva y ligera torsión (swirl)
	float breathing = 1.0 + sin(TIME * wave_speed * 0.9) * 0.06 * trip_intensity;
	float angle = sin(TIME * 1.2) * 0.08 * trip_intensity * dist_from_center;
	mat2 rot = mat2(vec2(cos(angle), -sin(angle)), vec2(sin(angle), cos(angle)));
	
	vec2 tripped_uv = vec2(0.5) + (rot * center_offset * breathing) + wave_offset;

	// Pixelación con resolución retro ajustable.
	vec2 low_res_uv = (
		floor(tripped_uv * retro_resolution) / retro_resolution
	);

	vec2 pixel_uv = mix(
		tripped_uv,
		low_res_uv,
		pixelation
	);

	// 2. Aberración cromática EXTREMA y giratoria
	float dynamic_chroma = chromatic_aberration + (0.022 * trip_intensity * (0.6 + 0.4 * sin(TIME * 3.5)));
	vec2 chroma_dir = mix(
		vec2(chromatic_aberration, 0.0),
		vec2(cos(TIME * 2.1), sin(TIME * 2.1)) * dynamic_chroma,
		step(0.001, trip_intensity)
	);

	vec2 uv_red = clamp(pixel_uv + chroma_dir, vec2(0.001), vec2(0.999));
	vec2 uv_green = clamp(pixel_uv, vec2(0.001), vec2(0.999));
	vec2 uv_blue = clamp(pixel_uv - chroma_dir, vec2(0.001), vec2(0.999));

	float red = texture(screen_texture, uv_red).r;
	float green = texture(screen_texture, uv_green).g;
	float blue = texture(screen_texture, uv_blue).b;

	vec3 original = vec3(red, green, blue);

	// 3. Visión doble fantasma (Ghosting mareante)
	if (trip_intensity > 0.001) {
		vec2 ghost_offset = vec2(cos(TIME * 2.5), sin(TIME * 1.9)) * double_vision * trip_intensity;
		vec3 ghost_sample = texture(screen_texture, clamp(pixel_uv + ghost_offset, vec2(0.001), vec2(0.999))).rgb;
		original = mix(original, ghost_sample, 0.42 * trip_intensity);
	}

	vec3 color = original;

	// Contraste extremo.
	float final_contrast = contrast + (0.35 * trip_intensity);
	color = (color - 0.5) * final_contrast + 0.5;

	// Saturación neón.
	float final_saturation = saturation + (1.15 * trip_intensity);
	float luminance = dot(color, vec3(0.299, 0.587, 0.114));
	color = mix(vec3(luminance), color, final_saturation);

	// 4. Desplazamiento psicodélico de color intenso (Hue Shift psicodélico)
	if (trip_intensity > 0.001) {
		float wave_hue = (TIME * color_shift_speed) + (dist_from_center * 6.0) + sin(uv.x * 8.0 + uv.y * 8.0);
		vec3 psychedelic_color = hue_shift(color, wave_hue);
		color = mix(color, psychedelic_color, color_shift_amount * trip_intensity);
	}

	// Paleta marrón (se anula casi por completo durante el viaje para dejar paso a los colores locos)
	luminance = dot(color, vec3(0.299, 0.587, 0.114));
	vec3 brown_palette = vec3(
		luminance * 1.18,
		luminance * 0.91,
		luminance * 0.70
	);

	color = mix(
		color,
		brown_palette,
		brown_tint * (1.0 - trip_intensity * 0.9)
	);

	// Recuperar parte de los rojos para la sangre.
	float blood_mask = smoothstep(0.08, 0.32, original.r - max(original.g, original.b));
	vec3 blood_color = vec3(original.r * 1.12, original.g * 0.55, original.b * 0.48);
	color = mix(color, blood_color, clamp(blood_mask * blood_red_boost, 0.0, 1.0));

	color *= brightness;

	// Cuantización suave.
	float steps = max(color_steps, 3.0);
	vec3 quantized = floor(color * steps + 0.5) / steps;
	color = mix(color, quantized, quantization_strength);

	// Dithering.
	vec2 dither_uv = floor(uv * retro_resolution);
	float dither_value = random_noise(dither_uv) - 0.5;
	color += (dither_value * dithering / steps);

	// Grano animado.
	vec2 grain_uv = floor(uv * retro_resolution);
	float grain_value = random_noise(grain_uv + vec2(TIME * 17.0, TIME * 11.0));
	color += (grain_value - 0.5) * grain;

	// Viñeta pulsante fuerte.
	vec2 vignette_uv = uv * (1.0 - uv.yx);
	float vignette = clamp(vignette_uv.x * vignette_uv.y * 16.0, 0.0, 1.0);
	vignette = pow(vignette, 0.30);

	float dynamic_vignette = vignette_strength + (0.30 * trip_intensity * sin(TIME * 3.0));
	color *= mix(1.0 - clamp(dynamic_vignette, 0.0, 0.95), 1.0, vignette);

	COLOR = vec4(clamp(color, 0.0, 1.0), 1.0);
}
