shader_type canvas_item;
// Wild ground in earth tones, broken into small texels. Spirit grass spreads where feng shui is good.
uniform sampler2D map : filter_linear;      // r rock, g water, b ley line, a spirit grass
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float sight = 0.0;
uniform vec2 tiles = vec2(60.0);

float speck(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 t = floor(UV * tiles * 10.0) / 10.0;
	float n = texture(grain, t * 0.035).r;
	float o = texture(grain, t * 0.05 + 0.41).r;
	float f = texture(grain, t * 0.23).r;
	float s = speck(t);
	vec2 warp = (vec2(texture(grain, t * 0.13).r, texture(grain, t * 0.13 + 0.37).r) - 0.5) * 1.1;
	vec4 m = texture(map, (t + warp) / tiles);

	vec3 col = mix(vec3(0.33, 0.27, 0.14), vec3(0.37, 0.24, 0.13), smoothstep(0.42, 0.62, o));
	col = mix(col, vec3(0.50, 0.43, 0.13), smoothstep(0.56, 0.62, n + (f - 0.5) * 0.25));
	col = mix(col, vec3(0.25, 0.27, 0.13), smoothstep(0.44, 0.36, n + (f - 0.5) * 0.25));
	col *= 0.92 + f * 0.30 + s * 0.16;

	float lush = smoothstep(0.30, 0.36, m.a + (f - 0.5) * 0.45);
	vec3 jade = mix(vec3(0.30, 0.64, 0.58), vec3(0.47, 0.80, 0.70), f) * (0.86 + s * 0.2);
	jade = mix(jade, vec3(0.20, 0.47, 0.44), smoothstep(0.46, 0.32, m.a + (f - 0.5) * 0.45) * 0.7);
	col = mix(col, jade, lush);

	float shore = smoothstep(0.26, 0.32, m.g);
	vec3 beach = vec3(0.60, 0.50, 0.29) * (0.88 + s * 0.2);
	col = mix(col, beach, shore);
	float water = step(0.48, m.g);
	vec3 deep = mix(vec3(0.29, 0.45, 0.49), vec3(0.20, 0.34, 0.45), step(0.86, m.g + (f - 0.5) * 0.2));
	float wave = sin(t.y * 5.0 + sin(t.x * 1.3 + TIME * 0.4) * 1.5 + TIME * 0.6) + (f - 0.5) * 1.6;
	deep += step(1.12, wave) * 0.07 + (s - 0.5) * 0.02;
	col = mix(col, deep, water);

	float rim = smoothstep(0.16, 0.22, m.r) * (1.0 - water);
	col = mix(col, vec3(0.64, 0.52, 0.29) * (0.84 + f * 0.2 + s * 0.12), rim);
	float rock = step(0.5, m.r);
	vec3 crag = mix(vec3(0.21, 0.155, 0.095), vec3(0.145, 0.11, 0.075), smoothstep(0.6, 1.0, m.r)) * (0.75 + f * 0.4 + s * 0.2);
	vec2 cell = abs(fract(t * 0.5) - 0.5);
	crag *= 1.0 - 0.22 * step(0.44, max(cell.x, cell.y));
	float below = texture(map, (t + warp + vec2(0.0, 0.55)) / tiles).r;
	crag = mix(crag, vec3(0.36, 0.26, 0.15) * (0.8 + s * 0.3), (1.0 - step(0.5, below)));
	float above = texture(map, (t + warp - vec2(0.0, 0.2)) / tiles).r;
	crag = mix(crag, vec3(0.44, 0.34, 0.19), 1.0 - step(0.5, above));
	col = mix(col, crag, rock);

	if (sight > 0.0) {
		float grey = dot(col, vec3(0.3, 0.5, 0.2));
		vec3 dim = mix(col, vec3(grey) * vec3(0.6, 0.72, 0.85), 0.75);
		float flow = 0.75 + 0.25 * sin(TIME * 2.0 - m.b * 9.0);
		dim += vec3(1.0, 0.74, 0.30) * smoothstep(0.12, 1.0, m.b) * flow * 0.8;
		col = mix(col, dim, sight);
	}
	COLOR = vec4(col, 1.0);
}
