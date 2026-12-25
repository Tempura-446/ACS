shader_type canvas_item;
// Subtle painterly guofeng state overlays: elemental backdrop mist, mood tone, and high-realm aura.
uniform vec3 el_color = vec3(0.0);
uniform float el_strength = 0.0;
uniform float mood_desat = 0.0;
uniform float mood_warmth = 0.0;
uniform float realm_glow = 0.0;
uniform vec3 realm_color = vec3(0.96, 0.80, 0.42);

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 col = tex.rgb;
	float luma = dot(col, vec3(0.299, 0.587, 0.114));
	// Concentrate elemental mist and realm halo in the darker ink backdrop and lower edge so skin stays natural.
	float bg_mask = 1.0 - smoothstep(0.14, 0.44, luma);
	float lower_mist = smoothstep(0.66, 1.0, UV.y) * (0.35 + 0.65 * bg_mask);

	if (el_strength > 0.001) {
		float mist = clamp(bg_mask * 0.55 + lower_mist * 0.65, 0.0, 1.0) * el_strength;
		col = mix(col, mix(col, el_color, 0.58) + el_color * 0.16, mist);
	}

	if (realm_glow > 0.001) {
		vec2 p = (UV - vec2(0.5, 0.34)) * vec2(1.0, 1.25);
		float d = length(p);
		float halo = exp(-d * d * 5.2) * (0.28 + 0.72 * bg_mask);
		float ring = smoothstep(0.46, 0.38, abs(d - 0.36)) * 0.22 * bg_mask;
		col += realm_color * (halo * 0.32 + ring) * realm_glow;
	}

	if (mood_desat > 0.001) {
		float g = dot(col, vec3(0.299, 0.587, 0.114));
		vec3 cool = vec3(g * 0.90, g * 0.93, g * 1.02);
		col = mix(col, cool, mood_desat);
		float vig = smoothstep(0.45, 0.95, length((UV - 0.5) * vec2(1.1, 1.0)));
		col *= 1.0 - vig * mood_desat * 0.35;
	} else if (mood_warmth > 0.001) {
		col = mix(col, col * vec3(1.04, 1.01, 0.96) + vec3(0.03, 0.02, 0.0), mood_warmth);
	}

	COLOR = vec4(clamp(col, 0.0, 1.0), tex.a);
}
