shader_type canvas_item;
// Wild ground in earth tones, broken into small texels. Spirit grass spreads where feng shui is good.
uniform sampler2D map : filter_linear;      // r rock, g water, b ley line, a spirit grass
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float sight = 0.0;
uniform vec2 tiles = vec2(60.0);

float speck(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	// one texel per screen-space pixel of the slanted view
	vec2 q = UV * tiles;
	vec2 px = floor(vec2(q.x - q.y, (q.x + q.y) * 0.5) * 32.0) + 0.5;
	vec2 t = vec2(px.y / 32.0 + px.x / 64.0, px.y / 32.0 - px.x / 64.0);
	float n = texture(grain, t * 0.035).r;
	float o = texture(grain, t * 0.05 + 0.41).r;
	float f = texture(grain, t * 0.23).r;
	float s = speck(t);
	vec2 warp = (vec2(texture(grain, t * 0.13).r, texture(grain, t * 0.13 + 0.37).r) - 0.5) * 1.1;
	vec4 m = texture(map, (t + warp) / tiles);

	vec3 col = mix(vec3(0.36, 0.46, 0.17), vec3(0.44, 0.50, 0.19), smoothstep(0.42, 0.62, o));
	col = mix(col, vec3(0.55, 0.56, 0.23), smoothstep(0.55, 0.60, n + (f - 0.5) * 0.3));
	col = mix(col, vec3(0.26, 0.38, 0.17), smoothstep(0.45, 0.40, n + (f - 0.5) * 0.3));
	col = mix(col, vec3(0.62, 0.50, 0.30), smoothstep(0.60, 0.63, o + (f - 0.5) * 0.35));
	col *= 0.90 + f * 0.22 + (s - 0.5) * 0.16;
	// short blades of grass
	float blade = step(0.965, speck(vec2(px.x, floor(px.y / 3.0)) + 7.0));
	col *= 1.0 - blade * 0.26;

	float lush = smoothstep(0.30, 0.36, m.a + (f - 0.5) * 0.45);
	vec3 jade = mix(vec3(0.36, 0.66, 0.42), vec3(0.52, 0.80, 0.52), f) * (0.86 + s * 0.2);
	jade = mix(jade, vec3(0.26, 0.52, 0.32), smoothstep(0.46, 0.32, m.a + (f - 0.5) * 0.45) * 0.7);
	col = mix(col, jade, lush);

	float shore = smoothstep(0.26, 0.32, m.g);
	vec3 beach = vec3(0.60, 0.50, 0.29) * (0.88 + s * 0.2);
	col = mix(col, beach, shore);
	float water = step(0.48, m.g);
	vec3 deep = mix(vec3(0.27, 0.50, 0.66), vec3(0.16, 0.34, 0.56), step(0.86, m.g + (f - 0.5) * 0.2));
	float wave = sin(t.y * 5.0 + sin(t.x * 1.3 + TIME * 0.4) * 1.5 + TIME * 0.6) + (f - 0.5) * 1.6;
	deep += step(1.12, wave) * 0.13 + (s - 0.5) * 0.02;
	col = mix(col, deep, water);

	float rim = smoothstep(0.16, 0.22, m.r) * (1.0 - water);
	col = mix(col, vec3(0.64, 0.52, 0.29) * (0.84 + f * 0.2 + s * 0.12), rim);
	float rock = step(0.5, m.r);
	vec3 crag = mix(vec3(0.46, 0.40, 0.31), vec3(0.36, 0.31, 0.25), smoothstep(0.6, 1.0, m.r)) * (0.75 + f * 0.4 + s * 0.2);
	vec2 cell = abs(fract(t * 0.5) - 0.5);
	crag *= 1.0 - 0.22 * step(0.44, max(cell.x, cell.y));
	float below = texture(map, (t + warp + vec2(0.62, 0.62)) / tiles).r;
	crag = mix(crag, vec3(0.27, 0.20, 0.16) * (0.75 + s * 0.2 + 0.35 * step(0.55, texture(grain, vec2(px.x * 0.021, px.y * 0.004)).r)), (1.0 - step(0.5, below)));
	float above = texture(map, (t + warp - vec2(0.16, 0.16)) / tiles).r;
	crag = mix(crag, vec3(0.66, 0.58, 0.42), 1.0 - step(0.5, above));
	col = mix(col, crag, rock);

	if (sight > 0.0) {
		float grey = dot(col, vec3(0.3, 0.5, 0.2));
		vec3 dim = mix(col, vec3(grey) * vec3(0.6, 0.72, 0.85), 0.75);
		float flow = 0.75 + 0.25 * sin(TIME * 2.0 - m.b * 9.0);
		dim += vec3(1.0, 0.74, 0.30) * smoothstep(0.12, 1.0, m.b) * flow * 0.8;
		col = mix(col, dim, sight);
	}
	// VGA-like steps with an ordered dither
	ivec2 b = ivec2(int(mod(px.x, 4.0)), int(mod(px.y, 4.0)));
	float d = (float(((b.x ^ b.y) & 1) * 8 + (b.y & 1) * 4 + (((b.x ^ b.y) >> 1) & 1) * 2 + ((b.y >> 1) & 1)) + 0.5) / 16.0;
	COLOR = vec4(floor(col * 15.0 + 0.5 + (d - 0.5) * 0.9) / 15.0, 1.0);
}
