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
		vec3 near_rgb = vec3(0.0);
		float near_w = 0.0;
		float sun_rim = 0.0;
		if (edge) {
			vec4 nr = cell(p + ivec2(1, 0));
			vec4 nl = cell(p - ivec2(1, 0));
			vec4 nd = cell(p + ivec2(0, 1));
			vec4 nu = cell(p - ivec2(0, 1));
			near = max(max(nr.a, nl.a), max(nd.a, nu.a));
			if (nr.a >= 0.5) { near_rgb += nr.rgb / nr.a; near_w += 1.0; sun_rim += 1.0; }
			if (nd.a >= 0.5) { near_rgb += nd.rgb / nd.a; near_w += 1.0; sun_rim += 1.0; }
			if (nl.a >= 0.5) { near_rgb += nl.rgb / nl.a; near_w += 1.0; }
			if (nu.a >= 0.5) { near_rgb += nu.rgb / nu.a; near_w += 1.0; }
		}
		if (near >= 0.5) {
			vec3 base = near_w > 0.0 ? (near_rgb / near_w) : vec3(0.11, 0.07, 0.06);
			float luma = dot(base, vec3(0.299, 0.587, 0.114));
			// Selective outlining (Sel-Out): darken local hue & shift gently toward cool ink,
			// keeping top-left sunlit rims softer on snow/blossoms/steam while grounding shadow rims.
			float rim_k = mix(0.24, 0.44, smoothstep(0.42, 0.92, luma));
			float dir_k = sun_rim > 0.0 ? 1.14 : 0.88;
			vec3 sel = mix(base * rim_k * dir_k, vec3(0.08, 0.07, 0.11), 0.24);
			COLOR = vec4(clamp(sel, 0.04, 0.48), 1.0);
		} else {
			COLOR = vec4(0.05, 0.03, 0.05, c.a > 0.12 ? 0.42 : 0.0);
		}
	}
}
