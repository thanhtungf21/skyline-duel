extends RefCounted
## The wardrobe shares one set of neck, waist and ankle landmarks. Wearable cuts
## come from the approved full-body sprites and keep the sleeves and hands aligned. Only the male Pilot
## sprite is left; the other nine Sets were archived in SD-11 MB-22 A3.

const DATA = preload("res://equipment/catalog.json")
const FACES = preload("res://art/equipment/wardrobe_faces.png")
const HAIR = preload("res://art/equipment/wardrobe_hair.png")
const BODY = preload("res://art/equipment/wardrobe_body.png")
const ICONS = preload("res://art/equipment/wardrobe_icons.png")
const MALE_FACE := Rect2(216, 69, 641, 589)
const FEMALE_FACE := Rect2(1302, 69, 643, 589)
const FACE_TARGET := Rect2(-12.4, -51.8, 24.8, 23.5)
const HAIRSTYLES := {
	"hair_short": [Rect2(13, 165, 408, 327), Rect2(-15.6, -54.2, 31.2, 20.2)],
	"hair_tousled": [Rect2(872, 170, 428, 321), Rect2(-16.0, -54.7, 32.0, 20.8)],
	"hair_bob": [Rect2(1300, 189, 426, 347), Rect2(-15.1, -54.8, 30.2, 23.2)],
	"hair_swept": [Rect2(1744, 171, 422, 320), Rect2(-15.9, -54.8, 31.8, 20.8)],
}
const NEUTRAL := {
	"shirt": [Rect2(281, 275, 582, 459), Rect2(-15, -29.6, 30, 18.0)],
	"pants": [Rect2(393, 599, 364, 354), Rect2(-9.8, -17.0, 19.6, 11.6)],
	"boots": [Rect2(350, 931, 447, 242), Rect2(-11.2, -6.9, 22.4, 7.0)],
}
const NEUTRAL_HEM := [Vector2(281, 275), Vector2(864, 275), Vector2(864, 735), Vector2(727, 735),
	Vector2(720, 624), Vector2(686, 606), Vector2(460, 606), Vector2(424, 630), Vector2(423, 735), Vector2(281, 735)]
const NEUTRAL_ARM := [Vector2(650, 346), Vector2(864, 310), Vector2(884, 754), Vector2(728, 754),
	Vector2(712, 610), Vector2(677, 473)]

static var _garments := {}
static var _hairstyles := {}


static func garment(kind: String, art: String) -> Dictionary:
	var key := "%s/%s" % [kind, art]
	if _garments.has(key):
		return _garments[key]
	var data: Dictionary
	var arm := PackedVector2Array()
	if is_piece(art):
		data = clip(art)
		if kind == "shirt":
			var source := art.trim_prefix("piece_").rsplit("_", false, 1)[0]
			for point: Array in DATA.data.art[source].arm:
				arm.append(Vector2(point[0], point[1]))
	else:
		var neutral: Array = NEUTRAL[kind]
		var shirt := kind == "shirt"
		data = {"texture": BODY, "region": neutral[0], "target": neutral[1],
			"polygon": PackedVector2Array(NEUTRAL_HEM) if shirt else PackedVector2Array()}
		if shirt:
			arm = PackedVector2Array(NEUTRAL_ARM)
	var polygon: PackedVector2Array = data.polygon
	var main: Array[PackedVector2Array] = [_quad(data.region) if polygon.is_empty() else polygon]
	var sleeve: Array[PackedVector2Array] = []
	var far_sleeve: Array[PackedVector2Array] = []
	if not arm.is_empty():
		sleeve = Geometry2D.intersect_polygons(main[0], arm)
		main = Geometry2D.clip_polygons(main[0], arm)
		var center: float = data.region.get_center().x
		for index in range(arm.size()):
			arm[index].x = 2.0 * center - arm[index].x
		var torso: Array[PackedVector2Array] = []
		for section in main:
			far_sleeve.append_array(Geometry2D.intersect_polygons(section, arm))
			torso.append_array(Geometry2D.clip_polygons(section, arm))
		main = torso
	var result := {"texture": data.texture, "main": _meshes(data, main), "arm": _meshes(data, sleeve),
		"far_arm": _meshes(data, far_sleeve)}
	if kind == "pants" or kind == "boots":
		var left_rect: Rect2 = data.region
		left_rect.size.x *= 0.5
		var right_rect := Rect2(left_rect.position + Vector2(left_rect.size.x, 0), left_rect.size)
		result.left = _meshes(data, [_quad(left_rect)])
		result.right = _meshes(data, [_quad(right_rect)])
		if kind == "pants":
			var knee: float = data.region.position.y + data.region.size.y * (KNEE - data.target.position.y) / data.target.size.y
			var overlap: float = data.region.size.y * 0.035
			for side: String in ["left", "right"]:
				var source := left_rect if side == "left" else right_rect
				var thigh := source
				thigh.end.y = knee + overlap
				var shin := source
				shin.position.y = knee - overlap
				shin.end.y = source.end.y
				result[side + "_thigh"] = _meshes(data, [_quad(thigh)])
				result[side + "_shin"] = _meshes(data, [_quad(shin)])
	_garments[key] = result
	return result


static func hairstyle(art: String) -> Dictionary:
	if _hairstyles.has(art):
		return _hairstyles[art]
	var style: Array = HAIRSTYLES.get(art, HAIRSTYLES.hair_short)
	var data := {"texture": HAIR, "region": style[0], "target": style[1]}
	var polygon := _quad(data.region)
	var main: Array[PackedVector2Array] = [polygon]
	# No kept hairstyle has a separate tail (the ponytail was archived in A3); "back" stays for the rig.
	var tail: Array[PackedVector2Array] = []
	# Profile bangs end above the near eye. The remaining hair sits behind the face.
	var fringe := PackedVector2Array([Vector2(-25, -67), Vector2(24, -67), Vector2(24, -45),
		Vector2(12, -44), Vector2(8, -44.5), Vector2(3, -42.8), Vector2(-4, -41.4), Vector2(-25, -43.0)])
	for index in range(fringe.size()):
		fringe[index] = style[0].position + style[0].size * (fringe[index] - style[1].position) / style[1].size
	var bangs: Array[PackedVector2Array] = []
	for section in main:
		bangs.append_array(Geometry2D.intersect_polygons(section, fringe))
	var result := {"texture": data.texture, "main": _meshes(data, main), "back": _meshes(data, tail),
		"profile_bangs": _meshes(data, bangs)}
	_hairstyles[art] = result
	return result


static func draw_meshes(canvas: CanvasItem, xform: Transform2D, texture: Texture2D,
		meshes: Array[Dictionary], tint: Color) -> void:
	canvas.draw_set_transform_matrix(xform)
	for mesh in meshes:
		var colors := PackedColorArray()
		colors.resize(mesh.points.size())
		colors.fill(tint)
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), mesh.indices, mesh.points,
			colors, mesh.uvs, PackedInt32Array(), PackedFloat32Array(), texture.get_rid())


static func _quad(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end,
		Vector2(rect.position.x, rect.end.y)])


static func _meshes(data: Dictionary, polygons: Array[PackedVector2Array]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var texture_size: Vector2 = data.texture.get_size()
	var source: Rect2 = data.region
	var target: Rect2 = data.target
	for polygon in polygons:
		var points := PackedVector2Array()
		var uvs := PackedVector2Array()
		for vertex in polygon:
			points.append(target.position + target.size * (vertex - source.position) / source.size)
			uvs.append(vertex / texture_size)
		var indices := Geometry2D.triangulate_polygon(points)
		if not indices.is_empty():
			result.append({"points": points, "uvs": uvs, "indices": indices})
	return result
const MALE = preload("res://art/equipment/outfits_male.png")
const KINDS := ["shirt", "pants", "boots"]
const MODELS := ["male", "female"]
const NECK := Vector2(0, -28.9)
const SHOULDER := Vector2(8.0, -24.9)
const HAND := Vector2(12.0, -14.2)
const KNEE := -10.6
# Each row is [source centre, collar top, waist, longest hem, cuff top, sole, half-width of trousers].
const CUTS := {
	"outfit_male_pilot": [257, 283, 454, 463, 565, 652, 99],
}
# Chest and hem edges in sheet pixels. These contours leave both hands and the jacket
# visible while excluding the pants between and below them.
const HEMS := {
	"outfit_male_pilot": [[346, 478], [333, 454], [180, 454], [167, 478]],
}
# One row per Set style, read by the third word of the Set id. Only Pilot is left after A3 archived the
# Scout, Courier, Mechanic and Captain styles and every female Set.
const SET_STYLES := ["pilot"]
const SET_HATS := ["hat_aviator"]
const SET_HAIR := ["hair_short"]
## A Set with no style row (Nhẫn Giả Gió) used to read SET_HATS[-1], the old last row (Captain), so its hat
## piece wears the Captain hat. Kept as is until NV5 redraws the Set (plan section 2.4).
const UNLISTED_SET_HAT := "hat_captain"

static var _clips := {}
static var _icons := {}


## The loose Áo, Quần, Giày and Mũ a Set grants. A full-avatar Set (SD-11) grants none.
static func parts(parent: Dictionary) -> Array[Dictionary]:
	if parent.get("full_avatar", false):
		return []
	var id: String = parent.item_id
	var title: String = parent.name
	var result: Array[Dictionary] = []
	for slot: String in KINDS:
		var label: String = {"shirt": "Áo", "pants": "Quần", "boots": "Giày"}[slot]
		result.append(_definition(id, title, slot, label, part_id(id, slot)))
	var style := SET_STYLES.find(id.get_slice("_", 2))
	var hat: String = SET_HATS[style] if style >= 0 else UNLISTED_SET_HAT
	if not hat.is_empty():
		result.append(_definition(id, title, "hat", "Mũ", hat))
	return result


static func _definition(id: String, title: String, slot: String, label: String, art: String) -> Dictionary:
	return {"item_id": part_id(id, slot), "name": "%s %s" % [label, title],
		"appearance_id": art, "slot_type": slot, "kind": "cosmetic", "wardrobe_set": id}


static func part_id(parent: String, slot: String) -> String:
	return "piece_%s_%s" % [parent, slot]


static func is_piece(art: String) -> bool:
	return art.begins_with("piece_")


static func model(outfit: String) -> String:
	return "female" if outfit.get_slice("_", 1) == "female" else "male"


static func set_head(outfit: String) -> Dictionary:
	var style := SET_STYLES.find(outfit.get_slice("_", 2))
	var frame := model(outfit)
	if style < 0:
		return {"frame": frame, "hair": "hair_short", "hat": "", "glasses": ""}
	return {"frame": frame, "hair": SET_HAIR[style], "hat": SET_HATS[style], "glasses": ""}


## Every kept Set piece is cut from the male sheet (the female sheet was archived in A3).
static func atlas(_source: String) -> Texture2D:
	return MALE


static func icon(art: String) -> Texture2D:
	if not _icons.has(art):
		# Cells keep the ten-Set layout of wardrobe_icons.png (male Sets 0-4, female Sets 5-9).
		var style := SET_STYLES.find(art.get_slice("_", 3))
		var outfit := style + (5 if art.get_slice("_", 2) == "female" else 0)
		var index := outfit * 4 + ["shirt", "pants", "boots", "hat"].find(art.get_slice("_", 4))
		var thumbnail := AtlasTexture.new()
		thumbnail.atlas = ICONS
		thumbnail.region = Rect2(index % 8 * 192, floori(index / 8.0) * 160, 192, 160)
		thumbnail.filter_clip = true
		_icons[art] = thumbnail
	return _icons[art]


static func clip(art: String) -> Dictionary:
	if _clips.has(art):
		return _clips[art]
	var source := art.trim_prefix("piece_").rsplit("_", false, 1)[0]
	var set_data: Array = CUTS[source]
	var slot := art.get_slice("_", 4)
	var x := float(set_data[0])
	var top := float(set_data[1])
	var waist := float(set_data[2])
	var ankle := float(set_data[4])
	var sole := float(set_data[5])
	var span := float(set_data[6])
	var region := Rect2()
	var target := Rect2()
	var polygon := PackedVector2Array()
	match slot:
		"hat":
			# This region is the cap drawn on the Courier figure of the male sheet. Every male hat piece
			# still falls back to it in the layered rig; kept unchanged in A3 (only the female branch went).
			region = Rect2(946, 16, 223, 122)
			polygon = PackedVector2Array([Vector2(946, 16), Vector2(1168, 16), Vector2(1168, 112),
				Vector2(1113, 119), Vector2(1060, 121), Vector2(1009, 134), Vector2(946, 138)])
			target = Rect2(-12.6, -54.5, 25.2, 13.3)
		"shirt":
			region = Rect2(x - 160, top, 320, 503 - top)
			target = Rect2(-15, -29.3, 30, (503 - top) * 13.2 / (waist - top))
			polygon.append(Vector2(region.position.x, top + 54))
			polygon.append(Vector2(x - 101, top + 44))
			polygon.append(Vector2(x - 63, top + 23))
			polygon.append(Vector2(x - 29, top))
			polygon.append(Vector2(x + 29, top))
			polygon.append(Vector2(x + 63, top + 23))
			polygon.append(Vector2(x + 101, top + 44))
			polygon.append(Vector2(region.end.x, top + 54))
			polygon.append(Vector2(region.end.x, 498))
			for point: Array in HEMS[source]:
				polygon.append(Vector2(point[0], point[1]))
			polygon.append(Vector2(region.position.x, 498))
		"pants":
			region = Rect2(x - span, waist - 9, span * 2, ankle - waist + 16)
			target = Rect2(-9.8, -17.0, 19.6, 11.6)
		"boots":
			region = Rect2(x - 122, ankle, 244, sole - ankle + 1)
			target = Rect2(-11.2, -6.9, 22.4, 7.0)
	var result := {"texture": atlas(source), "region": region, "target": target, "polygon": polygon}
	_clips[art] = result
	return result
