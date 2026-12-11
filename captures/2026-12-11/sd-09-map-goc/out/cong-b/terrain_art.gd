extends RefCounted

const Rules = preload("preview_rules.gd")
const SIZE := Vector2i(1440, 810)
const ALPHA_SOLID := 100
const SOFT_EDGE := 1.6
const RIM_WIDTH := 6.0

var soil: Image
var soil_initial: Image
var hard: Image
var minimap: Image
var map_texture: ImageTexture
var pieces: Array[Dictionary] = []
var rims: Dictionary = {}
var temple: bool
var render: bool


func _init(folder: String, is_temple: bool, with_render: bool) -> void:
	temple = is_temple
	render = with_render
	soil = image(folder, "dat")
	soil_initial = soil.duplicate()
	hard = image(folder, "nen-cung")
	rims["round"] = image(folder, "vien-ho")
	rims["trapezoid"] = image(folder, "vien-ho-thang")
	if temple:
		rims["stone"] = image(folder, "vien-ho-da")
		rims["wood"] = image(folder, "vien-ho-go")
	if render:
		var field := Rect2i(Vector2i.ZERO, SIZE)
		var used := soil.get_used_rect()
		pieces.append({"rect": used, "origin": used.position, "tex": ImageTexture.create_from_image(soil.get_region(used))})
		minimap = Image.create_empty(144, 81, false, Image.FORMAT_RGBA8)
		_update_minimap(field)
		map_texture = ImageTexture.create_from_image(minimap)


static func image(folder: String, name: String) -> Image:
	var loaded := Image.load_from_file(ProjectSettings.globalize_path(folder.path_join(name + ".png")))
	loaded.convert(Image.FORMAT_RGBA8)
	return loaded


func draw(canvas: CanvasItem) -> void:
	for entry in pieces:
		var rect: Rect2i = entry.rect
		canvas.draw_texture_rect_region(entry.tex, Rect2(rect),
			Rect2(rect.position - entry.origin, rect.size), Color.WHITE, false, false)


func cut(blast: Dictionary) -> Rect2i:
	var center: Vector2 = blast.point
	var radius: float = blast.crater
	var depth: float = blast.crater_depth
	var extent := radius + RIM_WIDTH + 2.0
	var low := extent if depth <= 0.0 else depth * Rules.TRAPEZOID_RISE + RIM_WIDTH + 2.0
	var high := extent if depth <= 0.0 else depth * (1.0 - Rules.TRAPEZOID_RISE) + RIM_WIDTH + 2.0
	var lo := Vector2i(floori(center.x - extent), floori(center.y - low))
	var hi := Vector2i(ceili(center.x + extent), ceili(center.y + high))
	var dirty := Rect2i(lo, hi - lo).intersection(Rect2i(Vector2i.ZERO, SIZE))
	var patch := soil.get_region(dirty)
	var slope := radius * (1.0 - Rules.TRAPEZOID_FLOOR)
	var top := center.y - depth * Rules.TRAPEZOID_RISE
	for x in patch.get_width():
		var dx := dirty.position.x + x + 0.5 - center.x
		for y in patch.get_height():
			var color := patch.get_pixel(x, y)
			if color.a8 == 0:
				continue
			var world_y := dirty.position.y + y + 0.5
			var dy := world_y - center.y
			var distance := Vector2(dx, dy).length() - radius
			if depth > 0.0:
				var incline := (absf(dx) - radius + (world_y - top) * slope / depth)
				incline /= Vector2(1.0, slope / depth).length()
				distance = maxf(top - world_y, maxf(world_y - top - depth, incline))
			if distance <= -SOFT_EDGE:
				patch.set_pixel(x, y, Color.TRANSPARENT)
			elif distance <= 0.0:
				color.a8 = mini(color.a8, roundi(100.0 * (1.0 + distance / SOFT_EDGE)))
				patch.set_pixel(x, y, color)
			elif distance < RIM_WIDTH:
				var rim := _rim(center, dx, dy, world_y, depth, radius, distance)
				var alpha := color.a
				if alpha > 0.0:
					color = color.lerp(rim, (1.0 - distance / RIM_WIDTH) * rim.a * 0.88)
				color.a = alpha
				patch.set_pixel(x, y, color)
	soil.blit_rect(patch, Rect2i(Vector2i.ZERO, dirty.size), dirty.position)
	if render:
		_upload_patch(dirty, patch)
	return dirty


func refresh_minimap(dirty: Rect2i) -> void:
	if render:
		_update_minimap(dirty)
		map_texture.update(minimap)


func _rim(center: Vector2, dx: float, dy: float, y: float, depth: float, radius: float, distance: float) -> Color:
	if temple:
		var x := center.x + dx
		var wooden := y >= 484.0 and y < 624.0 and ((x >= 650.0 and x < 682.0) or (x >= 758.0 and x < 790.0))
		var kind := "wood" if wooden else ("trapezoid" if depth > 0.0 else "stone")
		var atlas: Image = rims[kind]
		var u := fposmod((Vector2(dx, dy).angle() / TAU + 0.5) * atlas.get_width(), atlas.get_width())
		# Resolve the texture across the solid lip, with the atlas providing the grain.
		var sample := atlas.get_pixel(int(u), mini(atlas.get_height() - 1, int(atlas.get_height() * (0.34 + 0.24 * distance / RIM_WIDTH))))
		var base := Color("#743d31") if wooden else Color("#665269")
		return Color(base.lerp(sample, sample.a * 0.68), 0.92)
	var atlas: Image = rims["trapezoid" if depth > 0.0 else "round"]
	var mid := Vector2(atlas.get_size()) / 2.0
	var uv := mid + Vector2(dx, dy) * (31.0 / radius)
	return atlas.get_pixelv(Vector2i(uv.clamp(Vector2.ZERO, Vector2(atlas.get_size() - Vector2i.ONE))))


# Compatibility renderer has no ImageTexture subregion upload. Split the draw
# rectangles and replace the dirty area with one small texture.
func _upload_patch(dirty: Rect2i, patch: Image) -> void:
	var kept: Array[Dictionary] = []
	for entry in pieces:
		var rect: Rect2i = entry.rect
		var overlap := rect.intersection(dirty)
		if not overlap.has_area():
			kept.append(entry)
			continue
		var strips := [
			Rect2i(rect.position, Vector2i(rect.size.x, overlap.position.y - rect.position.y)),
			Rect2i(rect.position.x, overlap.end.y, rect.size.x, rect.end.y - overlap.end.y),
			Rect2i(rect.position.x, overlap.position.y, overlap.position.x - rect.position.x, overlap.size.y),
			Rect2i(overlap.end.x, overlap.position.y, rect.end.x - overlap.end.x, overlap.size.y),
		]
		for strip: Rect2i in strips:
			if strip.has_area():
				kept.append({"rect": strip, "origin": entry.origin, "tex": entry.tex})
	var used := patch.get_used_rect()
	if used.has_area():
		var at := dirty.position + used.position
		kept.append({"rect": Rect2i(at, used.size), "origin": at,
			"tex": ImageTexture.create_from_image(patch.get_region(used))})
	pieces = kept


func _update_minimap(dirty: Rect2i) -> void:
	for my in range(dirty.position.y / 10, ceili(dirty.end.y / 10.0)):
		for mx in range(dirty.position.x / 10, ceili(dirty.end.x / 10.0)):
			var fore := 0
			var dead := 0
			for y in range(my * 10, my * 10 + 10):
				for x in range(mx * 10, mx * 10 + 10):
					fore += int(soil.get_pixel(x, y).a8 > ALPHA_SOLID)
					dead += int(hard.get_pixel(x, y).a8 > ALPHA_SOLID)
			var color := Color("#dbe6f4").lerp(Color("#ffc981"), float(fore) / maxi(1, fore + dead))
			color.a = minf(1.0, (fore + dead) / 55.0)
			minimap.set_pixel(mx, my, color)
