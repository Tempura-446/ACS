shader_type canvas_item;
// Blue-green landscape painting: silk washes, malachite and azurite crags, gold contour lines.
uniform sampler2D map : filter_linear;      // r rock, g water, b ley line
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float sight = 0.0;
uniform vec2 tiles = vec2(44.0);

void fragment() {
	vec2 t = UV * tiles;
	float n = texture(grain, t * 0.045).r;
	float f = texture(grain, t * 0.21).r;
	vec2 warp = (vec2(texture(grain, t * 0.09).r, texture(grain, t * 0.09 + 0.37).r) - 0.5) * 1.3;
	vec3 m = texture(map, (t + warp) / tiles).rgb;
	vec3 grass = mix(vec3(0.30, 0.50, 0.38), vec3(0.62, 0.62, 0.40), smoothstep(0.3, 0.75, n));
	grass *= 0.88 + f * 0.24;
	vec3 col = grass;

	float shore = smoothstep(0.28, 0.5, m.g);
	col = mix(col, vec3(0.80, 0.73, 0.50), shore * 0.7);
	float water = smoothstep(0.46, 0.54, m.g);
	float wave = sin(t.y * 7.0 + sin(t.x * 1.7 + TIME * 0.5) * 1.6 + TIME * 0.7);
	vec3 deep = mix(vec3(0.17, 0.44, 0.58), vec3(0.09, 0.27, 0.47), smoothstep(0.5, 1.0, m.g));
	deep += smoothstep(0.93, 1.0, wave) * 0.16;
	col = mix(col, deep, water);

	float foot = smoothstep(0.25, 0.5, m.r);
	col = mix(col, col * 0.62, foot * (1.0 - water));
	float rock = smoothstep(0.47, 0.52, m.r);
	float height = clamp((m.r - 0.5) * 1.6 + (n - 0.5) * 0.5, 0.0, 1.0);
	vec3 crag = mix(vec3(0.50, 0.50, 0.33), vec3(0.23, 0.43, 0.35), smoothstep(0.0, 0.3, height));
	crag = mix(crag, vec3(0.19, 0.38, 0.40), smoothstep(0.4, 0.9, height));
	crag *= 0.82 + f * 0.36;
	col = mix(col, crag, rock);
	float edge = smoothstep(0.035, 0.0, abs(m.r - 0.5));
	col = mix(col, vec3(0.88, 0.72, 0.38), edge * 0.8);

	if (sight > 0.0) {
		float grey = dot(col, vec3(0.3, 0.5, 0.2));
		vec3 dim = mix(col, vec3(grey) * vec3(0.45, 0.62, 0.78), 0.7);
		float flow = 0.75 + 0.25 * sin(TIME * 2.0 - m.b * 9.0);
		dim += vec3(1.0, 0.78, 0.36) * smoothstep(0.12, 1.0, m.b) * flow * 0.85;
		col = mix(col, dim, sight);
	}
	COLOR = vec4(col, 1.0);
}
