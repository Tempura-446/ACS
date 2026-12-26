shader_type canvas_item;
// Layered Shan-Shui cloud-sea curling along the valley borders and dissolving cleanly into the dark lacquer void (#130f0b).
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;

void fragment() {
	float a = texture(grain, UV * 1.45 + vec2(TIME * 0.0045, -TIME * 0.0015)).r;
	float b = texture(grain, UV * 2.70 - vec2(TIME * 0.0065, TIME * 0.0025)).r;
	float puffs = clamp(a * 0.62 + b * 0.48, 0.0, 1.0);

	// Valley sits inside UV [18/132 .. 114/132] -> |UV - 0.5| * 2 == 0.727 at valley border.
	vec2 q = abs(UV - 0.5) * 2.0;
	float d = max(q.x, q.y) + (puffs - 0.5) * 0.10;

	// Inner rolling pale cloud-sea rim curling around the outer crags.
	float cloud_in = smoothstep(0.63, 0.76, d);
	// Outer dissolution into exact project.godot default_clear_color (0.075, 0.06, 0.045).
	float void_out = smoothstep(0.78, 0.94, d);

	vec3 cloud_lit = vec3(0.85, 0.90, 0.87);
	vec3 cloud_mid = vec3(0.63, 0.72, 0.71);
	vec3 cloud_col = mix(cloud_mid, cloud_lit, smoothstep(0.32, 0.78, puffs));
	vec3 lacquer = vec3(0.075, 0.06, 0.045);

	vec3 col = mix(cloud_col, lacquer, void_out);
	float interior_wisp = smoothstep(0.58, 0.92, puffs) * 0.055 * (1.0 - cloud_in);
	float alpha = clamp(max(cloud_in * (0.76 + puffs * 0.24), void_out) + interior_wisp, 0.0, 1.0);
	COLOR = vec4(col, alpha);
}
