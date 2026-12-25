shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Turns a drawing made at four times the size into low-colour pixel art with a dark edge.
uniform sampler2D src : filter_nearest;
uniform bool edge = true;
uniform float levels = 17.0;
uniform float dither = 0.8;
const int K = 4;

vec4 cell(ivec2 p) {
	ivec2 size = textureSize(src, 0);
	vec4 sum = vec4(0.0);
	for (int y = 0; y < K; y++) for (int x = 0; x < K; x++) {
		ivec2 q = p * K + ivec2(x, y);
		if (q.x >= 0 && q.y >= 0 && q.x < size.x && q.y < size.y) sum += texelFetch(src, q, 0);
	}
	return sum / float(K * K);
}

float bayer(ivec2 p) {
	int x = p.x & 3;
	int y = p.y & 3;
	int v = ((x ^ y) & 1) * 8 + (y & 1) * 4 + (((x ^ y) >> 1) & 1) * 2 + ((y >> 1) & 1);
	return (float(v) + 0.5) / 16.0;
}

void fragment() {
	ivec2 p = ivec2(floor(UV * vec2(textureSize(src, 0) / K)));
	vec4 c = cell(p);
	if (c.a >= 0.5) {
		vec3 rgb = c.rgb / c.a;
		rgb = pow(rgb, vec3(0.97, 1.0, 1.05));
		rgb = floor(rgb * levels + 0.5 + (bayer(p) - 0.5) * dither) / levels;
		COLOR = vec4(rgb, 1.0);
	} else {
		float near = 0.0;
		if (edge) near = max(max(cell(p + ivec2(1, 0)).a, cell(p - ivec2(1, 0)).a), max(cell(p + ivec2(0, 1)).a, cell(p - ivec2(0, 1)).a));
		COLOR = near >= 0.5 ? vec4(0.11, 0.07, 0.06, 1.0) : vec4(0.05, 0.03, 0.05, c.a > 0.12 ? 0.42 : 0.0);
	}
}
