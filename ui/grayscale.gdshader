shader_type canvas_item;
// Desaturates a locked item icon (ui/item_icon.gd) and darkens it a little.

void fragment() {
	vec4 colour = texture(TEXTURE, UV) * COLOR;
	float grey = dot(colour.rgb, vec3(0.299, 0.587, 0.114)) * 0.8;
	COLOR = vec4(vec3(grey), colour.a);
}
