shader_type canvas_item;
// Painterly 24-bit mineral-pigment valley ground locked to the 1-world-unit isometric texel grid.
// Supports smooth seasonal shifts, worn southern mountain-gate path, animated jade river, sculpted crags, and dragon-vein sight.
uniform sampler2D map : filter_linear;      // r rock, g water, b ley line, a spirit grass
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float sight = 0.0;
uniform vec2 tiles = vec2(96.0);
uniform vec4 season_w = vec4(1.0, 0.0, 0.0, 0.0); // spring, summer, autumn, winter
uniform vec2 center_tile = vec2(48.0, 48.0);
uniform float cloudy = 0.0; // 1 in the upper realm, where what would be water is drifting cloud

float speck(vec2 p) { vec2 w = mod(p, 256.0); return fract(sin(dot(w, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	// One texel per world-unit of the isometric projection so terrain matches 1x pixel sprites seamlessly.
	vec2 q = UV * tiles;
	vec2 px = floor(vec2(q.x - q.y, (q.x + q.y) * 0.5) * 32.0) + 0.5;
	vec2 t = vec2(px.y / 32.0 + px.x / 64.0, px.y / 32.0 - px.x / 64.0);
	float n = texture(grain, t * 0.035).r;
	float o = texture(grain, t * 0.052 + 0.41).r;
	float f = texture(grain, t * 0.22).r;
	float s = speck(t);
	vec2 warp = (vec2(texture(grain, t * 0.13).r, texture(grain, t * 0.13 + 0.37).r) - 0.5) * 1.05;
	vec4 m = texture(map, (t + warp) / tiles);

	// Four seasonal mineral-pigment grass palettes (Spring, Summer, Autumn, Winter).
	float hi = smoothstep(0.50, 0.66, n + (f - 0.5) * 0.28);
	float lo = smoothstep(0.46, 0.34, n + (f - 0.5) * 0.28);
	float patch_m = smoothstep(0.42, 0.62, o);

	vec3 spr = mix(vec3(0.32, 0.48, 0.22), vec3(0.43, 0.55, 0.25), patch_m);
	spr = mix(spr, vec3(0.52, 0.61, 0.29), hi);
	spr = mix(spr, vec3(0.22, 0.38, 0.20), lo);
	// Delicate spring meadow wildflowers on sunlit patches.
	float flower = step(0.988, speck(floor(px * 0.5) + 19.0)) * smoothstep(0.42, 0.58, n);
	spr = mix(spr, mix(vec3(0.94, 0.78, 0.80), vec3(0.96, 0.92, 0.78), step(0.5, s)), flower * 0.75);

	vec3 sum_c = mix(vec3(0.26, 0.43, 0.19), vec3(0.39, 0.49, 0.21), patch_m);
	sum_c = mix(sum_c, vec3(0.52, 0.54, 0.24), hi);
	sum_c = mix(sum_c, vec3(0.19, 0.34, 0.18), lo);

	vec3 aut = mix(vec3(0.54, 0.44, 0.21), vec3(0.62, 0.41, 0.20), patch_m);
	aut = mix(aut, vec3(0.71, 0.53, 0.24), hi);
	aut = mix(aut, vec3(0.38, 0.34, 0.18), lo);

	vec3 win = mix(vec3(0.76, 0.82, 0.87), vec3(0.86, 0.90, 0.93), patch_m);
	win = mix(win, vec3(0.92, 0.95, 0.97), hi);
	win = mix(win, vec3(0.62, 0.69, 0.76), lo);
	// Frost-rimmed meadow grass peeking through wind-swept snow slopes.
	win = mix(win, vec3(0.54, 0.60, 0.56), smoothstep(0.66, 0.74, o + (f - 0.5) * 0.25) * 0.45);

	vec3 col = spr * season_w.x + sum_c * season_w.y + aut * season_w.z + win * season_w.w;
	// Subtle warm earth clearings blended down in winter.
	float earth_patch = smoothstep(0.61, 0.66, o + (f - 0.5) * 0.32) * (1.0 - season_w.w * 0.75);
	col = mix(col, vec3(0.60, 0.49, 0.31), earth_patch * 0.65);
	col *= 0.93 + f * 0.14 + (s - 0.5) * 0.08;

	// Fine inked grass blades (softened in snow).
	float blade = step(0.962, speck(vec2(px.x, floor(px.y / 3.0)) + 7.0)) * (1.0 - season_w.w * 0.75);
	col *= 1.0 - blade * 0.18;

	// Worn southern mountain-gate flagstone/dirt trail (visual only; player floors render over it).
	float path_y = smoothstep(center_tile.y + 1.5, center_tile.y + 4.5, t.y) * (1.0 - smoothstep(center_tile.y + 24.0, center_tile.y + 29.0, t.y));
	float path_x = center_tile.x + sin((t.y - center_tile.y) * 0.24) * 0.5 + (n - 0.5) * 0.6;
	float path_m = (1.0 - smoothstep(0.75, 1.55, abs(t.x - path_x))) * path_y * (1.0 - smoothstep(0.22, 0.36, max(m.r, m.g)));
	vec3 path_col = mix(vec3(0.64, 0.55, 0.39), vec3(0.78, 0.81, 0.84), season_w.w * 0.55) * (0.92 + f * 0.14 + (s - 0.5) * 0.08);
	col = mix(col, path_col, path_m * 0.72);

	// Spirit grass: luminous mineral-jade radiance around auspicious halls.
	float lush = smoothstep(0.28, 0.38, m.a + (f - 0.5) * 0.38);
	vec3 jade = mix(vec3(0.30, 0.62, 0.43), vec3(0.49, 0.79, 0.55), f) * (0.90 + s * 0.12);
	jade = mix(jade, vec3(0.22, 0.48, 0.34), smoothstep(0.46, 0.30, m.a + (f - 0.5) * 0.38) * 0.55);
	jade = mix(jade, vec3(0.56, 0.84, 0.78), season_w.w * 0.35);
	col = mix(col, jade, lush);

	// Sandy pebble riverbank & multi-layered animated jade-cerulean water.
	float shore = smoothstep(0.24, 0.34, m.g);
	vec3 bank = mix(vec3(0.63, 0.54, 0.35), vec3(0.74, 0.79, 0.84), season_w.w * 0.75) * (0.90 + s * 0.14);
	col = mix(col, bank, shore);
	float water = smoothstep(0.46, 0.50, m.g);
	vec3 shallow = mix(vec3(0.26, 0.59, 0.62), vec3(0.46, 0.69, 0.76), season_w.w * 0.55);
	vec3 deep_c = mix(vec3(0.14, 0.34, 0.50), vec3(0.20, 0.38, 0.55), season_w.w * 0.4);
	vec3 wcol = mix(shallow, deep_c, smoothstep(0.54, 0.88, m.g + (f - 0.5) * 0.18));
	float wave1 = sin(t.y * 4.6 + sin(t.x * 1.2 + TIME * 0.38) * 1.4 + TIME * 0.55) + (f - 0.5) * 1.3;
	float wave2 = sin(t.x * 3.4 - t.y * 2.1 + TIME * 0.45) + (o - 0.5) * 1.2;
	float ripple = smoothstep(1.02, 1.32, wave1) * 0.14 + smoothstep(1.15, 1.45, wave2) * 0.08;
	float foam = smoothstep(0.47, 0.53, m.g) * (1.0 - smoothstep(0.53, 0.62, m.g)) * (0.65 + 0.35 * sin(t.x * 3.0 + TIME * 0.9));
	wcol += vec3(0.75, 0.92, 0.94) * (ripple + foam * 0.22);
	float puff = texture(grain, t * 0.09 + vec2(TIME * 0.006, -TIME * 0.002)).r * 0.6 + texture(grain, t * 0.21 - vec2(TIME * 0.009, 0.0)).r * 0.4;
	wcol = mix(wcol, mix(vec3(0.66, 0.74, 0.88), vec3(0.97, 0.98, 1.0), smoothstep(0.34, 0.62, puff)), cloudy);
	col = mix(col, wcol, water);

	// Sculpted Shan-Shui mountain crags with ink crevices, mossy crowns, and winter snowcaps.
	float rim = smoothstep(0.15, 0.24, m.r) * (1.0 - water);
	vec3 talus = mix(vec3(0.56, 0.47, 0.32), vec3(0.72, 0.77, 0.82), season_w.w * 0.65) * (0.88 + f * 0.18 + s * 0.08);
	col = mix(col, talus, rim * 0.85);
	float rock = smoothstep(0.48, 0.52, m.r);
	vec3 crag_lit = mix(vec3(0.49, 0.44, 0.36), vec3(0.62, 0.66, 0.71), season_w.w * 0.5);
	vec3 crag_mid = mix(vec3(0.34, 0.32, 0.28), vec3(0.42, 0.47, 0.54), season_w.w * 0.55);
	vec3 crag = mix(crag_lit, crag_mid, smoothstep(0.58, 0.98, m.r)) * (0.84 + f * 0.28 + s * 0.10);
	// Stepped mineral rock strata & ink-brush seams.
	vec2 cell = abs(fract(t * 0.5 + (n - 0.5) * 0.12) - 0.5);
	crag *= 1.0 - 0.20 * smoothstep(0.42, 0.47, max(cell.x, cell.y));
	float below = texture(map, (t + warp + vec2(0.62, 0.62)) / tiles).r;
	float cliff_tex = 0.82 + s * 0.14 + 0.24 * smoothstep(0.48, 0.62, texture(grain, vec2(px.x * 0.021, px.y * 0.004)).r);
	vec3 cliff_col = mix(vec3(0.24, 0.21, 0.19), vec3(0.26, 0.30, 0.37), season_w.w * 0.65) * cliff_tex;
	crag = mix(crag, cliff_col, 1.0 - smoothstep(0.46, 0.54, below));
	float above = texture(map, (t + warp - vec2(0.18, 0.18)) / tiles).r;
	vec3 crown_col = mix(mix(vec3(0.44, 0.54, 0.34), vec3(0.64, 0.54, 0.35), season_w.z), vec3(0.89, 0.93, 0.96), season_w.w);
	crag = mix(crag, crown_col, (1.0 - smoothstep(0.46, 0.54, above)) * 0.85);
	col = mix(col, crag, rock);

	// Feng Shui dragon-vein sight: serene blue-ink wash with glowing gold-and-jade currents.
	if (sight > 0.0) {
		float grey = dot(col, vec3(0.30, 0.50, 0.20));
		vec3 wash = mix(col, vec3(grey) * vec3(0.48, 0.62, 0.78), 0.78);
		float pulse = 0.70 + 0.30 * sin(TIME * 2.2 - m.b * 10.0 + n * 4.0);
		float vein_core = smoothstep(0.12, 0.95, m.b);
		vec3 vein_col = mix(vec3(0.32, 0.86, 0.72), vec3(1.0, 0.78, 0.34), smoothstep(0.38, 0.85, m.b));
		wash += vein_col * vein_core * pulse * 0.88;
		col = mix(col, wash, sight);
	}

	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
