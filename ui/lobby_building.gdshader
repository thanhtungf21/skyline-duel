shader_type canvas_item;
render_mode unshaded;

uniform float saturation = 1.0;
uniform float darken = 0.0;
uniform bool outline = false;

void fragment() {
	vec4 sprite = texture(TEXTURE, UV);
	float gray = dot(sprite.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 adjusted = mix(vec3(gray), sprite.rgb, saturation) * (1.0 - darken);
	if (outline) {
		vec2 d = TEXTURE_PIXEL_SIZE * 3.0;
		float edge = 0.0;
		for (int i = 0; i < 12; i++) {
			float angle = float(i) * TAU / 12.0;
			edge = max(edge, texture(TEXTURE, UV + d * vec2(cos(angle), sin(angle))).a);
		}
		float ring = clamp(edge - sprite.a, 0.0, 1.0);
		float alpha = sprite.a + ring;
		COLOR = vec4((adjusted * sprite.a + vec3(1.0, 0.90, 0.52) * ring) / max(0.001, alpha), alpha);
	} else {
		COLOR = vec4(adjusted, sprite.a);
	}
}
