shader_type canvas_item;
render_mode unshaded;

uniform float saturation = 1.0;
uniform float darken = 0.0;
uniform bool outline = false;
// Idle motion for one cut-out (all off by default). The airship floats inside the zone right of
// bob_zone.x and above bob_zone.y; the wind cave twists its portal around swirl_center.
uniform float bob_px = 0.0;
uniform vec2 bob_zone = vec2(0.4, 0.65);
uniform vec2 layer_px = vec2(1.0);
uniform vec2 swirl_center = vec2(0.5);
uniform float swirl_radius = 0.0;
uniform float swirl_amount = 0.0;

vec2 moved(vec2 uv) {
	if (bob_px > 0.0) {
		float mask = smoothstep(bob_zone.x - 0.06, bob_zone.x + 0.04, uv.x)
			* (1.0 - smoothstep(bob_zone.y - 0.1, bob_zone.y + 0.03, uv.y));
		uv.y -= sin(TIME * 1.4) * bob_px / layer_px.y * mask;
		uv.x -= sin(TIME * 0.9) * bob_px * 0.5 / layer_px.x * mask;
	}
	if (swirl_radius > 0.0) {
		vec2 d = (uv - swirl_center) * layer_px;
		float t = clamp(1.0 - length(d) / swirl_radius, 0.0, 1.0);
		float a = swirl_amount * sin(TIME * 1.6) * t * t;
		d = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * d;
		uv = swirl_center + d / layer_px;
	}
	return uv;
}

void fragment() {
	vec2 at = moved(UV);
	vec4 sprite = texture(TEXTURE, at);
	float gray = dot(sprite.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 adjusted = mix(vec3(gray), sprite.rgb, saturation) * (1.0 - darken);
	if (outline) {
		vec2 d = TEXTURE_PIXEL_SIZE * 3.0;
		float edge = 0.0;
		for (int i = 0; i < 12; i++) {
			float angle = float(i) * TAU / 12.0;
			edge = max(edge, texture(TEXTURE, at + d * vec2(cos(angle), sin(angle))).a);
		}
		float ring = clamp(edge - sprite.a, 0.0, 1.0);
		float alpha = sprite.a + ring;
		COLOR = vec4((adjusted * sprite.a + vec3(1.0, 0.90, 0.52) * ring) / max(0.001, alpha), alpha);
	} else {
		COLOR = vec4(adjusted, sprite.a);
	}
}
