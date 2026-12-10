extends SceneTree
## Prints the model B body sheet layout as JSON, read straight from StyleB, for
## tools/pack_body_sheet.py (mannequins, fit kinds, packing) and tests/body_fit.gd.
##
##   godot --headless --path . --script res://tools/body_fit_layout.gd
##
## Every point and rect is in sheet canvas pixels: the coordinates StyleB uses, where a sheet
## texture pixel covers TEXTURE_SCALE canvas pixels and the texture's top left sits on `origin`.

const StyleB = preload("res://equipment/style_b_art.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")


func _init() -> void:
	print(JSON.stringify(layout()))
	quit()


static func layout() -> Dictionary:
	var canvases := {}
	for index in StyleB.GROUND_FRAMES.size():
		canvases["body_ground_%d" % index] = _canvas("ground", [StyleB.GROUND_FRAMES[index]],
			StyleB.GROUND_NECKS[index], StyleB.GROUND_SOLE, StyleB.ground_scale(index), {})
	var upper: Array = StyleB.UPPER_ARM
	var fore: Array = StyleB.FOREARM
	canvases["body_hold"] = _canvas("hold", [StyleB.HOLD_TORSO, upper[0], fore[0]], StyleB.HOLD_NECK,
		StyleB.HOLD_SOLE, StyleB.hold_scale(), {"vai": _point(StyleB.HOLD_SHOULDER),
			"khuỷu trên": _point(upper[1]), "cổ tay trên": _point(upper[2]),
			"khuỷu dưới": _point(fore[1]), "cổ tay dưới": _point(fore[2])})
	return {
		"texture_scale": StyleB.TEXTURE_SCALE,
		"sheets": {
			"ground": {"origin": _point(StyleB.GROUND_ORIGIN), "pilot": "body_ground.png"},
			"hold": {"origin": _point(StyleB.HOLD_ORIGIN), "pilot": "body_hold.png"},
		},
		"head": {"mannequin": "head_side.png", "neck": _point(StyleB.SIDE_NECK)},
		"canvases": canvases,
	}


## One body canvas. The head is placed the way StyleB.draw_head seats it over draw_body: both
## share the actor transform, so the head neck lands at `seat` and one head canvas pixel spans
## head_scale / body_scale body canvas pixels.
static func _canvas(sheet: String, frames: Array, neck: Vector2, sole: float, body_scale: float,
		joints: Dictionary) -> Dictionary:
	var seat: Vector2 = Vector2(-2, 2) + Vector2(0, StyleB.SINK * StyleB.ground_scale(0))
	var head_scale: float = (ProfileArt.NECK.y - ProfileArt.SKULL.y) * ProfileArt.HEAD_SCALE \
		/ (StyleB.SIDE_NECK.y - StyleB.SIDE_SKULL_Y) * StyleB.HEAD_K
	var rects := []
	for rect: Rect2 in frames:
		rects.append([rect.position.x, rect.position.y, rect.size.x, rect.size.y])
	return {
		"sheet": sheet,
		"frames": rects,
		"neck": _point(neck),
		"sole": {"y": sole, "frame": 0},
		"joints": joints,
		"head": {"scale": head_scale / body_scale, "neck_at": _point(neck + seat / body_scale)},
	}


static func _point(point: Vector2) -> Array:
	return [point.x, point.y]
