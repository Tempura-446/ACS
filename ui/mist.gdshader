shader_type canvas_item;
// Layered Shan-Shui cloud-sea curling over the valley borders and fading alpha cleanly to 0.0 outward
// so the outer rim merges seamlessly into project.godot's unmodulated clear color under any CanvasModulate sky tint.
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float wide = 96.0; // tiles along one side of the ground; the bank of cloud keeps its width on a larger one

void fragment() {
	float span = (wide + 36.0) / 132.0;
	float a = texture(grain, UV * span * 1.45 + vec2(TIME * (16.0 / 3600.0), -TIME * (5.0 / 3600.0))).r;
	float b = texture(grain, UV * span * 2.70 - vec2(TIME * (23.0 / 3600.0), TIME * (9.0 / 3600.0))).r;
	float puffs = clamp(a * 0.62 + b * 0.48, 0.0, 1.0);

	// Valley ground ends at |UV - 0.5| * 2 == 96 / 132 == 0.727.
	vec2 q = abs(UV - 0.5) * 2.0;
	float d = 0.7273 + (max(q.x, q.y) * (wide + 36.0) - wide) / 132.0 + (puffs - 0.5) * 0.085;

	// Inner cloud bank reaches full opacity BEFORE 0.727 so the straight ground border is 100% hidden.
	float cloud_in = smoothstep(0.55, 0.67, d);
	// Outer alpha dissolution fades clouds smoothly to 0.0 so the unmodulated dark lacquer void shows cleanly at all hours.
	float alpha_out = 1.0 - smoothstep(0.76, 0.94, d);

	vec3 cloud_lit = vec3(0.84, 0.89, 0.86);
	vec3 cloud_mid = vec3(0.56, 0.65, 0.65);
	vec3 cloud_col = mix(cloud_mid, cloud_lit, smoothstep(0.28, 0.78, puffs));
	float interior_wisp = smoothstep(0.58, 0.92, puffs) * 0.055 * (1.0 - cloud_in);
	float alpha = clamp((cloud_in + interior_wisp) * alpha_out, 0.0, 1.0);
	COLOR = vec4(cloud_col, alpha);
}
