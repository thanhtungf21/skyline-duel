extends SceneTree

## SD-11 MB-20 bước 4: in-world art keeps one texel density and one outline width.
## - Model B head layers (art/equipment/body/chuan/layers.json) use scale 2, the head density.
## - Item icons in art/items/illustrated are 192×192 cells.
## - Arsenal weapon sprites draw at 4–6.5 source texels per screen pixel at 1080p
##   (nominal ratio = 1 / (2 × catalog scale): 1 world unit = 2 screen px at 1920×1080).
## - Their baked outline is 1.2–2.0 screen px at 1080p (median at the silhouette).
## - So is the outline of the model B heads and faces (head_*.png, face_*.png), at the battle head
##   density HEAD_RATIO (measured with tools/captures/sd11_mb20_do_texel.gd).
## Standard and tools: docs/workflow/asset-requests.md. Run with:
## godot --headless --path . --script res://tests/art_density.gd
## Fix: crop head layers with tools/align_to_mannequin.py crop --scale 2; fit icons with the
## skyline-item-icon cell snippet; thicken outlines with tools/thicken_outline.py or thin them with
## tools/thin_outline.py (width = 1.5 × ratio); measure with tools/measure_outline.py.

const LAYERS := "res://art/equipment/body/chuan/layers.json"
const CATALOG := "res://equipment/catalog.json"
const ICONS := "res://art/items/illustrated"
const ARSENAL := "res://art/equipment/arsenal"
const HEADS := "res://art/equipment/body/chuan"
## Source texels per screen pixel of the side head in battle at 1080p.
const HEAD_RATIO := 5.54
## Style A atlas, kept until the legacy weapons are removed (sd-11-model-b-migration, Dọn model cũ).
const LEGACY_SHEETS := ["weapon"]
const RATIO_MIN := 4.0
const RATIO_MAX := 6.5
const OUTLINE_MIN := 1.2
const OUTLINE_MAX := 2.0
## Outline pixels are near-black; an edge pixel brighter than this has no baked outline.
const DARK := 70.0 / 255.0
const DARK_STEP := 18.0 / 255.0

var failures: PackedStringArray = []


func _initialize() -> void:
	var layers := _check_layers()
	var icons := _check_icons()
	var weapons := _check_weapons()
	var heads := _check_heads()
	for failure in failures:
		push_error(failure)
	if failures.is_empty():
		print("PASS: %d head layers at scale 2, %d item icons at 192 px, %d arsenal weapons at 4–6.5 texels per pixel with 1.2–2.0 px outlines, %d heads with 1.2–2.0 px outlines" % [layers, icons, weapons, heads])
	quit(int(not failures.is_empty()))


func _check_layers() -> int:
	var count := [0]
	_walk_layers(JSON.parse_string(FileAccess.get_file_as_string(LAYERS)), "", count)
	return count[0]


func _walk_layers(node: Variant, path: String, count: Array) -> void:
	if node is Dictionary:
		if node.has("origin") and node.has("scale"):
			count[0] += 1
			if float(node.scale) != 2.0:
				failures.append("Head layer %s has scale %s, not 2 (twice or half the head density)" % [path, node.scale])
		for key in node:
			_walk_layers(node[key], "%s/%s" % [path, key], count)
	elif node is Array:
		for index in node.size():
			_walk_layers(node[index], "%s[%d]" % [path, index], count)


func _check_icons() -> int:
	var count := 0
	for file in DirAccess.get_files_at(ICONS):
		if not file.ends_with(".png"):
			continue
		count += 1
		var image := Image.load_from_file(ICONS.path_join(file))
		if image.get_size() != Vector2i(192, 192):
			failures.append("Item icon %s is %s, not the 192×192 cell" % [file, image.get_size()])
	return count


func _check_weapons() -> int:
	var art: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CATALOG)).art
	var count := 0
	for id in art:
		var entry: Dictionary = art[id]
		if not String(id).begins_with("weapon_") or entry.sheet in LEGACY_SHEETS:
			continue
		count += 1
		var ratio := 1.0 / (2.0 * float(entry.scale))
		if ratio < RATIO_MIN or ratio > RATIO_MAX:
			failures.append("%s draws at %.2f texels per screen pixel, outside %.1f–%.1f" % [id, ratio, RATIO_MIN, RATIO_MAX])
		var region: Array = entry.region
		var image := Image.load_from_file(ARSENAL.path_join("%s.png" % entry.sheet))
		image = image.get_region(Rect2i(region[0], region[1], region[2], region[3]))
		var width := _outline_width(image) / ratio
		if width < OUTLINE_MIN or width > OUTLINE_MAX:
			failures.append("%s outline is %.2f screen px at 1080p, outside %.1f–%.1f (thicken with tools/thicken_outline.py, width %.1f)" % [id, width, OUTLINE_MIN, OUTLINE_MAX, 1.5 * ratio])
	return count


func _check_heads() -> int:
	var count := 0
	for file in DirAccess.get_files_at(HEADS):
		if not file.ends_with(".png") or not (file.begins_with("head_") or file.begins_with("face_")):
			continue
		count += 1
		var width := _outline_width(Image.load_from_file(HEADS.path_join(file))) / HEAD_RATIO
		if width < OUTLINE_MIN or width > OUTLINE_MAX:
			failures.append("Head %s outline is %.2f screen px at 1080p, outside %.1f–%.1f (tools/thin_outline.py or tools/thicken_outline.py, width %.1f)" % [file, width, OUTLINE_MIN, OUTLINE_MAX, 1.5 * HEAD_RATIO])
	return count


## Median baked outline width in source pixels: from every silhouette pixel, walk inward along
## each axis that faces transparency while pixels stay as dark as the edge; keep the shortest walk.
## Same method as tools/measure_outline.py.
func _outline_width(image: Image) -> float:
	var size := image.get_size()
	var widths: Array[int] = []
	for y in size.y:
		for x in size.x:
			if not _opaque(image, x, y):
				continue
			var shortest := -1
			for step in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if _opaque(image, x - step.x, y - step.y):
					continue
				var edge := image.get_pixel(x, y).get_luminance()
				if edge >= DARK:
					shortest = 0
					break
				var limit := minf(edge + DARK_STEP, DARK)
				var walk := 0
				var at := Vector2i(x, y)
				while walk < 200 and _opaque(image, at.x, at.y) and image.get_pixel(at.x, at.y).get_luminance() < limit:
					walk += 1
					at += step
				shortest = walk if shortest < 0 else mini(shortest, walk)
			if shortest > 0:
				widths.append(shortest)
	if widths.is_empty():
		return 0.0
	widths.sort()
	return widths[widths.size() / 2]


func _opaque(image: Image, x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height() and image.get_pixel(x, y).a >= 0.5
