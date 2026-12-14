shader_type canvas_item;
// Rainbow test map, drawn per pixel so the arch edge and crater edges stay smooth at any window size.
// layer 0 paints the sky behind everything; layer 1 paints the arch with craters cut out.
// Layout learned from Gunny's 1021 map; every colour and shape here is our own.

const int MAX_CRATERS = 128;

uniform int layer = 0;
uniform vec2 map_size = vec2(1440.0, 810.0);
uniform float apex_y = 405.0;
uniform float edge_y = 525.0;
uniform float band_depth = 12.0;
uniform vec2 sun = vec2(177.0, 123.0);
uniform int crater_count = 0;
uniform vec4 craters[128];
// GM-16: round holes are this share of the radius deep (MatchRules.CRATER_DEPTH_RATIO, set by rainbow_art.gd).
uniform float crater_depth_ratio = 0.8;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float total = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 4; i++) {
		total += noise(p) * amp;
		p *= 2.03;
		amp *= 0.5;
	}
	return total;
}

float arch_y(float x) {
	float t = (x - map_size.x * 0.5) / (map_size.x * 0.5);
	return apex_y + (edge_y - apex_y) * t * t;
}

vec3 band_colour(float t) {
	// Stops from the outer rim inward: coral red, orange, yellow, lime, green, sky blue, deep blue.
	vec3 stops[7] = vec3[7](vec3(1.0, 0.33, 0.33), vec3(1.0, 0.56, 0.2), vec3(1.0, 0.86, 0.24),
		vec3(0.66, 0.89, 0.25), vec3(0.2, 0.77, 0.43), vec3(0.15, 0.64, 0.9), vec3(0.18, 0.37, 0.8));
	float s = clamp(t, 0.0, 6.0);
	int i = int(min(floor(s), 5.0));
	float f = s - float(i);
	// Mostly flat inside a band, blended over its last 45% so bands read as soft stripes.
	return mix(stops[i], stops[i + 1], smoothstep(0.55, 1.0, f));
}

vec4 sky(vec2 pos) {
	float y = pos.y / map_size.y;
	vec3 top = vec3(0.36, 0.69, 0.94);
	vec3 mid = vec3(0.66, 0.86, 0.98);
	vec3 low = vec3(0.92, 0.97, 1.0);
	vec3 colour = y < 0.5 ? mix(top, mid, smoothstep(0.0, 0.5, y)) : mix(mid, low, smoothstep(0.5, 0.85, y));
	// Sun glow and soft rays fanning down-right.
	vec2 to_sun = pos - sun;
	float dist = length(to_sun);
	colour = mix(colour, vec3(1.0, 1.0, 0.94), exp(-dist / 70.0) * 0.75);
	float angle = atan(to_sun.y, to_sun.x);
	float rays = smoothstep(0.55, 1.0, sin(angle * 9.0 + 0.6)) * smoothstep(40.0, 120.0, dist) * exp(-dist / 520.0);
	colour = mix(colour, vec3(1.0), rays * 0.16 * step(0.0, to_sun.y + to_sun.x));
	float core = 1.0 - smoothstep(16.0, 19.0, dist);
	colour = mix(colour, vec3(1.0, 0.99, 0.9), core);
	// Wide mist banks drifting across the lower sky, as painted haze rather than shapes.
	float mist = fbm(pos * vec2(0.0045, 0.014) + vec2(3.0, 1.0));
	float mist_band = smoothstep(0.25, 0.75, y) * (1.0 - smoothstep(0.8, 0.95, y));
	colour = mix(colour, vec3(0.97, 0.99, 1.0), smoothstep(0.48, 0.72, mist) * mist_band * 0.7);
	// Distant hills in blue haze behind the arch ends.
	float hill = map_size.y * 0.5963 + 12.0 * sin(pos.x * 0.011) + 7.0 * sin(pos.x * 0.029 + 1.0);
	float hill_cover = smoothstep(hill - 0.8, hill + 0.8, pos.y);
	vec3 hill_colour = mix(vec3(0.63, 0.83, 0.74), vec3(0.78, 0.9, 0.92), smoothstep(hill, hill + 40.0, pos.y));
	colour = mix(colour, hill_colour, hill_cover * 0.85);
	return vec4(colour, 1.0);
}

vec4 arch(vec2 pos) {
	float depth = pos.y - arch_y(pos.x);
	float aa = max(fwidth(depth), 0.001);
	float alpha = clamp(depth / aa + 0.5, 0.0, 1.0);
	// Craters: subtract each blast circle; remember the nearest cut edge for the burnt rim.
	float edge = 1e6;
	for (int i = 0; i < MAX_CRATERS; i++) {
		if (i >= crater_count) {
			break;
		}
		float d;
		if (craters[i].w > 0.0) {
			// Trapezoid hole: mouth half width z, floor 75% of the mouth, depth w, mouth a third above the blast point.
			float top_y = craters[i].y - craters[i].w / 3.0;
			vec2 q = pos - vec2(craters[i].x, top_y);
			float half_floor = craters[i].z * 0.75;
			float t = clamp(q.y / craters[i].w, 0.0, 1.0);
			float half_at = mix(craters[i].z, half_floor, t);
			d = max(abs(q.x) - half_at, max(-q.y, q.y - craters[i].w));
		} else {
			// Half ellipse: full width, depth = radius × ratio. Distance ≈ (k − r) / |∇k| keeps the rim even.
			vec2 delta = pos - craters[i].xy;
			float k = max(length(vec2(delta.x, delta.y / crater_depth_ratio)), 0.0001);
			vec2 grad = vec2(delta.x, delta.y / (crater_depth_ratio * crater_depth_ratio)) / k;
			d = (k - craters[i].z) / max(length(grad), 0.0001);
		}
		alpha *= clamp(d / aa + 0.5, 0.0, 1.0);
		edge = min(edge, d);
	}
	if (alpha <= 0.0) {
		return vec4(0.0);
	}
	float bands = band_depth * 6.0;
	vec3 colour = band_colour(depth / band_depth);
	// Below the bands the inner arch deepens to a dusky blue.
	colour = mix(colour, vec3(0.24, 0.42, 0.78), smoothstep(bands, bands + 30.0, depth));
	// Brush streaks running along the arch give a painted grain.
	float grain = noise(vec2(pos.x * 0.03, depth * 0.45)) - 0.5;
	colour *= 1.0 + grain * 0.08;
	// Tube light: a soft gloss across the upper bands and a shade toward the inner edge.
	float gloss = smoothstep(bands * 0.12, bands * 0.24, depth) * (1.0 - smoothstep(bands * 0.26, bands * 0.42, depth));
	colour = mix(colour, vec3(1.0), gloss * 0.32);
	colour *= 1.0 - 0.18 * smoothstep(bands * 0.65, bands, depth);
	// Pale glow just under the outline, then the dark outline itself.
	colour = mix(colour, vec3(1.0, 0.86, 0.86), (1.0 - smoothstep(2.0, 6.0, depth)) * 0.5);
	colour = mix(colour, vec3(0.17, 0.14, 0.25), 1.0 - smoothstep(1.4, 1.4 + aa * 1.5, depth));
	// Cut edges: a dark burnt line with a lighter lip behind it.
	colour = mix(colour, colour * 0.45, 1.0 - smoothstep(1.2, 1.2 + aa * 1.5, edge));
	colour = mix(colour, vec3(1.0), (smoothstep(1.2, 2.2, edge) - smoothstep(3.0, 5.0, edge)) * 0.28);
	return vec4(colour, alpha);
}

void fragment() {
	vec2 pos = UV * map_size;
	COLOR = layer == 0 ? sky(pos) : arch(pos);
}
