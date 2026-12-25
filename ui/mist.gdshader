shader_type canvas_item;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
void fragment() {
	float a = texture(grain, UV * 1.3 + vec2(TIME * 0.004, 0.0)).r;
	float b = texture(grain, UV * 2.3 - vec2(TIME * 0.007, TIME * 0.002)).r;
	vec2 q = abs(UV - 0.5) * 2.0;
	float rim = smoothstep(0.66, 0.80, max(q.x, q.y));
	float drift = smoothstep(0.55, 0.9, a * 0.6 + b * 0.5);
	COLOR = vec4(mix(vec3(0.75, 0.82, 0.78), vec3(0.075, 0.06, 0.045), step(0.01, rim)), clamp(rim * (0.7 + a * 0.7) + drift * 0.07 * (1.0 - rim), 0.0, 1.0));
}
