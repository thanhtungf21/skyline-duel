extends RefCounted
## Cổng B · texture đã duyệt, trộn normal và vẽ trước rig.
const HEIGHT := 53.0
const CENTRE_FROM_FEET := 0.625
const DIAMETER := 1.05
const LOD_LIMIT := 180.0
const PERIODS := [22.0, 14.0, 9.0]
const FILES := ["nimbus_lam", "nimbus_la", "nimbus_do_vanh", "nimbus_do_an"]
const FIRST_LAYER := [0, 1, 2]
var sources := {}
var ratios := {}


func _init(directory: String) -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(directory.path_join("ti-le.json")))
	for resolution: int in [256, 512]:
		var suffix := "_256" if resolution == 256 else ""
		var textures: Array[ImageTexture] = []
		for name: String in FILES:
			var image := Image.load_from_file(directory.path_join(name + suffix + ".png"))
			assert(image != null and image.get_width() == resolution and image.get_height() == resolution)
			assert(image.generate_mipmaps() == OK)
			textures.append(ImageTexture.create_from_image(image))
		sources[resolution] = textures
		ratios[resolution] = data[str(resolution)].tier_visible_ratio


static func screen_scale(canvas: CanvasItem) -> float:
	return canvas.get_viewport().get_stretch_transform().x.length() * canvas.get_global_transform().x.length()


static func angle(tier: int, time: float, inner := false) -> float:
	var direction := -1.0 if tier == 3 and not inner else 1.0
	return direction * TAU * time / PERIODS[tier - 1]


static func center(feet: Vector2, scale: float) -> Vector2:
	return feet - Vector2(0, HEIGHT * CENTRE_FROM_FEET * scale)


func figure_aura(canvas: CanvasItem, feet: Vector2, scale: float, tier: int, time: float, front: bool) -> void:
	if front or tier <= 0 or tier > 3:
		return
	draw_preview(canvas, feet, scale, tier, time)


func draw_preview(canvas: CanvasItem, feet: Vector2, scale: float, tier: int, time: float,
		breathing := false, part := -1) -> void:
	var d := HEIGHT * DIAMETER * scale
	var resolution := 256 if d * screen_scale(canvas) < LOD_LIMIT else 512
	var texture_side: float = d / ratios[resolution][tier - 1]
	var x := Vector2.ONE * texture_side / 2
	var rect := Rect2(-x, 2 * x)
	var pivot := center(feet, scale)
	var alpha := 0.92 + 0.08 * sin(TAU * time / 2.5) if breathing else 1.0
	var tint := Color(1, 1, 1, alpha)
	canvas.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var first: int = FIRST_LAYER[tier - 1]
	if part != 1:
		canvas.draw_set_transform(pivot, angle(tier, time))
		canvas.draw_texture_rect(sources[resolution][first], rect, false, tint)
	if tier == 3 and part != 0:
		canvas.draw_set_transform(pivot, angle(tier, time, true))
		canvas.draw_texture_rect(sources[resolution][first + 1], rect, false, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
