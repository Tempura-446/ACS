shader_type canvas_item;
// Subtle painterly guofeng state overlays: deep dark-ink contrast preserved while adding
// gentle elemental backdrop mist, mood tone, and refined high-realm golden rim shimmer.
uniform vec3 el_color : source_color = vec3(0.0);
uniform float el_strength = 0.0;
uniform float mood_desat = 0.0;
uniform float mood_warmth = 0.0;
uniform float realm_glow = 0.0;
uniform vec3 realm_color : source_color = vec3(0.96, 0.80, 0.42);

varying vec4 v_mod;

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 col = tex.rgb;
	float luma = dot(col, vec3(0.299, 0.587, 0.114));
	// Strictly confine atmospheric tint and halo to dark backdrop pixels so faces and brushwork stay rich.
	float bg_mask = 1.0 - smoothstep(0.08, 0.32, luma);
	float lower_edge = smoothstep(0.76, 1.0, UV.y) * (0.25 + 0.75 * bg_mask);

	if (el_strength > 0.001) {
		float mist = clamp(bg_mask * 0.45 + lower_edge * 0.55, 0.0, 1.0) * el_strength;
		col = mix(col, col * 0.65 + el_color * 0.35, mist);
	}

	if (realm_glow > 0.001) {
		vec2 p = (UV - vec2(0.5, 0.36)) * vec2(1.0, 1.25);
		float d = length(p);
		float halo = exp(-d * d * 7.5) * bg_mask;
		float ring = smoothstep(0.05, 0.0, abs(d - 0.37)) * 0.32 * bg_mask;
		col += realm_color * (halo * 0.28 + ring * 0.55) * realm_glow;
	}

	if (mood_desat > 0.001) {
		float g = dot(col, vec3(0.299, 0.587, 0.114));
		vec3 cool = vec3(g * 0.88, g * 0.92, g * 1.02);
		col = mix(col, cool, mood_desat);
		float vig = smoothstep(0.45, 0.95, length((UV - 0.5) * vec2(1.1, 1.0)));
		col *= 1.0 - vig * mood_desat * 0.38;
	} else if (mood_warmth > 0.001) {
		col = mix(col, col * vec3(1.03, 1.01, 0.97), mood_warmth);
	}

	COLOR = vec4(clamp(col, 0.0, 1.0), tex.a) * v_mod;
}
