extends RefCounted
## Shared art for the authored horizontal rig. Measurements are in atlas pixels
## until converted into the reference pose, then world units.

const HeadLayers = preload("res://equipment/head_layers.gd")
const BODY = preload("res://art/equipment/profile/atlas-ao.png")
const HEAD_ATLAS = preload("res://art/equipment/profile/atlas-dau.png")
const SCOUT = preload("res://art/equipment/profile/atlas-ao-trinh-sat.png")
const ACCESSORIES = preload("res://art/equipment/profile/atlas-phu-kien.png")
const FRONT = preload("res://art/equipment/profile/atlas-chinh-dien.png")
const ACTION = preload("res://art/equipment/profile/atlas-cam-vu-khi.png")
const FRONT_FACE = preload("res://art/equipment/wardrobe_faces.png")
const BATTLE_SCALE := 0.24
const BATTLE_OFFSET := Vector2(4, 0)
const FRONT_NECK := Vector2(0, -33.0)
const FRONT_HEAD_SHIFT := Vector2(0, -3.6)
const FRONT_BODY_WIDTH := 0.133
const SHOULDER := Vector2(-0.5, -14.5)
const BACK_MOUNT := Vector2(-13, -18.5)

const TARGET_NECK := Vector2(0, -81)
const HEAD_SEAT := TARGET_NECK + Vector2(-2, 2)
const HEAD_SCALE := 0.29
const BODY_SCALE_X := 0.66
const SKULL := Vector2(272, 115)
const NECK := Vector2(230, 448)
const EYE := Vector2(356, 338)
const EAR := Vector2(188, 369)
const WEAPON_MOUNT := Vector2(-55, -75)
const FACE_DETAIL := Color("#774030")
# Painted skin and eye ink of the side head, sampled from atlas-dau.png around EYE.
const FACE_SKIN := Color("#fcc8a8")
const FACE_INK := Color("#2a1812")
const HURT_EYE := Vector2(359, 343)

const HEAD := Rect2(70, 102, 372, 375)
const HAIR := [
	[Rect2(521, 81, 493, 386), Vector2(762, 106), Vector2(0.252, 0.252), Vector2(-4, -1)],
	[Rect2(1053, 85, 477, 382), Vector2(1285, 104), Vector2(0.272, 0.257), Vector2(-8, -1)],
	[Rect2(42, 580, 454, 358), Vector2(279, 605), Vector2(0.267, 0.28), Vector2(-6, -2)],
]
const GLASSES := [
	[Rect2(45, 652, 422, 204), Vector2(351, 755), Vector2(78, 788)],
	[Rect2(550, 675, 435, 166), Vector2(849, 757), Vector2(580, 788)],
	[Rect2(550, 678, 425, 155), Vector2(847, 756), Vector2(586, 782)],
]
const WEAPON := Rect2(1090, 577, 357, 347)

# Crown fit and the brow-to-nape edge below which hair remains visible.
const HATS := [
	[Rect2(70, 93, 403, 370), Vector2(271, 114), Vector2(0.34, 0.31), Vector2(2, -8),
		[Vector2(-105, -109), Vector2(-43, -108), Vector2(-17, -123), Vector2(17, -133), Vector2(94, -129)]],
	[Rect2(550, 102, 440, 297), Vector2(735, 125), Vector2(0.31, 0.29), Vector2(-4, -8),
		[Vector2(-105, -111), Vector2(-44, -111), Vector2(-18, -120), Vector2(20, -132), Vector2(94, -124)]],
	[Rect2(1052, 91, 439, 311), Vector2(1242, 135), Vector2(0.31, 0.30), Vector2(-4, -9),
		[Vector2(-105, -110), Vector2(-42, -109), Vector2(-18, -119), Vector2(23, -131), Vector2(94, -123)]],
]

# Source rectangles, visible collar centers and supporting soles.
const OUTFITS := [
	[
		[Rect2(43, 259, 419, 154), Vector2(326, 285), 405.0],
		[Rect2(522, 257, 471, 156), Vector2(827, 285), 405.0],
		[Rect2(1025, 262, 480, 151), Vector2(1337, 292), 405.0],
	],
	[
		[Rect2(46, 742, 417, 156), Vector2(324, 771), 890.0],
		[Rect2(522, 741, 471, 159), Vector2(826, 769), 892.0],
		[Rect2(1026, 748, 480, 150), Vector2(1337, 777), 891.0],
	],
	[
		[Rect2(43, 257, 419, 159), Vector2(325, 284), 405.0],
		[Rect2(521, 255, 473, 161), Vector2(826, 283), 406.0],
		[Rect2(1025, 261, 480, 155), Vector2(1336, 290), 405.0],
	],
]

const KITS := {
	"shirt_pilot": ["outfit_male_pilot", 0],
	"piece_outfit_male_pilot_shirt": ["outfit_male_pilot", 0],
	"shirt_commander": ["outfit_male_captain", 1],
	"shirt_utility": ["outfit_male_scout", 2],
	"piece_outfit_male_scout_shirt": ["outfit_male_scout", 2],
}
const SETS := {"outfit_male_pilot": 0, "outfit_male_captain": 1, "outfit_male_scout": 2,
	"outfit_male_wind_ninja": 3}
## A Set covers the head like a DDTank suit; the worn hat, hair and glasses stay saved underneath.
const SET_HEADS := {
	"outfit_male_pilot": {"hair": "hair_short", "hat": "hat_aviator"},
	"outfit_male_captain": {"hair": "hair_swept", "hat": "hat_captain"},
	"outfit_male_scout": {"hair": "hair_short"},
	"outfit_male_wind_ninja": {"hair": "hair_ninja"},
}
# hair_ninja (bun and mask) only comes with the Nhẫn Giả Gió Set; it is not sold on its own.
## Hair a female head wears when the hair slot is empty (MB-6 T1, honey bob with low curls). Like
## hair_ninja it is a layer, not a catalog item; a male head with no hair wears hair_short (look 0).
const FEMALE_DEFAULT_HAIR := "hair_female_default"
## Item id → hair and hat numbers come from the model B layer table (equipment/head_layers.gd).
static var HAIR_IDS: Dictionary = HeadLayers.ids("hair")
const GLASSES_IDS := {"": -1, "glasses_round": 0, "glasses_lam": 1, "glasses_purple": 2}
const HAT_CHIEFTAIN := 4
const HAT_NY := 5
static var HAT_IDS: Dictionary = HeadLayers.ids("hat")

# Frontal crop, collar center and supporting sole for each weapon-free outfit.
const FRONT_BODIES := [
	[Rect2(75, 66, 238, 257), Vector2(194, 88), 314.0],
	[Rect2(75, 404, 238, 257), Vector2(192, 424), 651.0],
	[Rect2(75, 738, 238, 257), Vector2(193, 756), 986.0],
]
const FRONT_HAIR := [
	[Rect2(415, 70, 310, 226), Vector2(570, 95)],
	[Rect2(416, 408, 310, 221), Vector2(570, 432)],
	[Rect2(416, 739, 310, 229), Vector2(570, 765)],
]
const FRONT_GLASSES := [
	[Rect2(832, 134, 257, 107), Vector2(960, 188), 0.079],
	[Rect2(832, 474, 257, 96), Vector2(960, 522), 0.079],
	[Rect2(832, 818, 257, 88), Vector2(960, 861), 0.079],
]
const FRONT_HATS := [
	[Rect2(1199, 58, 286, 242), Vector2(1341, 79), Vector2(0.105, 0.092), Vector2(0, -52.8), -44.0],
	[Rect2(1185, 426, 310, 178), Vector2(1341, 449), Vector2(0.093, 0.083), Vector2(0, -53.1), -43.5],
	[Rect2(1181, 745, 316, 189), Vector2(1341, 774), Vector2(0.090, 0.082), Vector2(0, -53.6), -44.1],
]
const ACTION_BODIES := [
	[Rect2(76, 94, 472, 202), Vector2(488, 119), 286.0],
	[Rect2(76, 405, 472, 205), Vector2(490, 433), 601.0],
	[Rect2(76, 722, 472, 208), Vector2(490, 749), 922.0],
]
const ACTION_ARMS := [
	[Rect2(708, 122, 277, 136), Vector2(777, 198), Vector2(917, 206),
		Rect2(1172, 151, 274, 114), Vector2(1229, 205), Vector2(1388, 212)],
	[Rect2(708, 436, 277, 141), Vector2(777, 508), Vector2(916, 522),
		Rect2(1172, 467, 274, 118), Vector2(1229, 522), Vector2(1388, 530)],
	[Rect2(708, 751, 277, 147), Vector2(777, 830), Vector2(916, 841),
		Rect2(1172, 784, 274, 122), Vector2(1229, 839), Vector2(1388, 847)],
]


## Model B look of a loadout: body, hair, glasses and hat numbers, and female for the female head
## (SD-11 MB-6: both models share body B, only the head differs). {} when something has no art.
static func look(loadout: Dictionary) -> Dictionary:
	var frame: String = loadout.get("frame", "male")
	if frame not in ["male", "female"]:
		return {}
	var female := frame == "female"
	var outfit: String = loadout.get("outfit", "")
	var body: int = kit_index(loadout) if outfit.is_empty() else SETS.get(outfit, -1)
	if body < 0:
		return {}
	var head: Dictionary = SET_HEADS.get(outfit, loadout)
	var hair_id: String = head.get("hair", "")
	if hair_id.is_empty() and female:
		hair_id = FEMALE_DEFAULT_HAIR
	var hair: int = HAIR_IDS.get(hair_id, -2)
	var glasses: int = GLASSES_IDS.get(head.get("glasses", ""), -2)
	var hat: int = HAT_IDS.get(head.get("hat", ""), -2)
	if -2 in [hair, glasses, hat]:
		return {}
	if hat == HAT_CHIEFTAIN and body not in [0, 1, 2]:
		return {}
	var result := {"body": body, "hair": hair, "glasses": glasses, "hat": hat}
	if female:
		result.female = true
	return result


static func kit_index(loadout: Dictionary) -> int:
	var kit: Array = KITS.get(loadout.get("shirt", ""), [])
	if not kit.is_empty() and loadout.get("pants") == "piece_%s_pants" % kit[0] \
			and loadout.get("boots") == "piece_%s_boots" % kit[0]:
		return kit[1]
	return -1


static func icon_region(art: String) -> Rect2:
	if GLASSES_IDS.has(art) and not art.is_empty():
		return FRONT_GLASSES[GLASSES_IDS[art]][0]
	if HAT_IDS.has(art) and not art.is_empty() and HAT_IDS[art] <= FRONT_HATS.size():
		return FRONT_HATS[HAT_IDS[art] - 1][0]
	return Rect2()


static func battle_space(world: Transform2D) -> Transform2D:
	return world * Transform2D(0.0, Vector2.ONE * BATTLE_SCALE, 0.0, BATTLE_OFFSET)


static func draw_front(canvas: CanvasItem, actor: Transform2D, gear: Dictionary, tint: Color) -> void:
	draw_front_body(canvas, actor, gear.body, tint)
	canvas.draw_set_transform_matrix(actor.translated_local(FRONT_HEAD_SHIFT))
	canvas.draw_texture_rect_region(FRONT_FACE, Rect2(-12.4, -51.8, 24.8, 23.5), Rect2(216, 69, 641, 589), tint, false, true)
	canvas.draw_polyline(PackedVector2Array([Vector2(-1.1, -35.0), Vector2(-0.65, -34.7),
		Vector2(0.5, -34.7), Vector2(1.0, -35.0)]), FACE_DETAIL.lightened(0.18) * tint, 0.44, true)
	canvas.draw_polyline(PackedVector2Array([Vector2(-2.05, -32.55), Vector2(-1.2, -32.05),
		Vector2(0.75, -32.0), Vector2(1.9, -32.5)]), FACE_DETAIL * tint, 0.70, true)
	var hair: Array = FRONT_HAIR[gear.hair]
	var hair_source: Rect2 = hair[0]
	var hair_bounds := image_bounds(hair_source, hair[1], Vector2(0, -51.4), Vector2(0.099, 0.087))
	if gear.hat > 0:
		var brim: float = FRONT_HATS[gear.hat - 1][4]
		draw_clipped(canvas, FRONT, hair_source, hair_bounds, PackedVector2Array([
			Vector2(-30, brim), Vector2(30, brim), Vector2(30, 0), Vector2(-30, 0)]), tint)
	else:
		canvas.draw_texture_rect_region(FRONT, hair_bounds, hair_source, tint, false, true)
	if gear.glasses >= 0:
		var glasses: Array = FRONT_GLASSES[gear.glasses]
		paint(canvas, FRONT, glasses[0], glasses[1], Vector2(0, -38.0), Vector2.ONE * glasses[2], tint)
	if gear.hat > 0:
		var hat: Array = FRONT_HATS[gear.hat - 1]
		paint(canvas, FRONT, hat[0], hat[1], hat[3], hat[2], tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static func draw_front_body(canvas: CanvasItem, actor: Transform2D, outfit: int, tint: Color) -> void:
	canvas.draw_set_transform_matrix(actor)
	var body: Array = FRONT_BODIES[outfit]
	var source: Rect2 = body[0]
	var collar: Vector2 = body[1]
	var scale := Vector2(FRONT_BODY_WIDTH, -FRONT_NECK.y / (float(body[2]) - collar.y))
	paint(canvas, FRONT, source, collar, FRONT_NECK, scale, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static func draw_body(canvas: CanvasItem, actor: Transform2D, outfit: int, pose: int, action: bool,
		tint: Color) -> void:
	canvas.draw_set_transform_matrix(actor)
	var frame: Array = ACTION_BODIES[outfit] if action else OUTFITS[outfit][pose]
	var atlas := ACTION if action else (SCOUT if outfit == 2 else BODY)
	var collar: Vector2 = frame[1]
	var scale := Vector2(0.48 if action else BODY_SCALE_X, -TARGET_NECK.y / (float(frame[2]) - collar.y))
	paint(canvas, atlas, frame[0], collar, TARGET_NECK, scale, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static func draw_head(canvas: CanvasItem, actor: Transform2D, gear: Dictionary, tint: Color, tilt: float,
		hurt := false) -> void:
	var head := actor * Transform2D(tilt, TARGET_NECK) * Transform2D(0.0, -TARGET_NECK)
	canvas.draw_set_transform_matrix(head)
	paint(canvas, HEAD_ATLAS, HEAD, NECK, HEAD_SEAT, Vector2.ONE * HEAD_SCALE, tint)
	canvas.draw_polyline(PackedVector2Array([head_point(Vector2(399, 356)), head_point(Vector2(395, 368)),
		head_point(Vector2(405, 378)), head_point(Vector2(397, 384))]), FACE_DETAIL.lightened(0.22) * tint, 2.65, true)
	if hurt:
		_draw_hurt_face(canvas, tint)
	else:
		canvas.draw_polyline(PackedVector2Array([head_point(Vector2(354, 424)), head_point(Vector2(365, 429)),
			head_point(Vector2(381, 428)), head_point(Vector2(393, 422))]), FACE_DETAIL * tint, 3.2, true)
	var hair: Array = HAIR[gear.hair]
	var atlas := ACCESSORIES if gear.hair == 2 else HEAD_ATLAS
	var at: Vector2 = head_point(SKULL) + hair[3]
	if gear.hat == 0:
		paint(canvas, atlas, hair[0], hair[1], at, hair[2], tint)
	else:
		var source: Rect2 = hair[0]
		var hair_window := PackedVector2Array(HATS[gear.hat - 1][4])
		hair_window.append_array(PackedVector2Array([Vector2(94, 10), Vector2(-105, 10)]))
		for index in range(hair_window.size()):
			hair_window[index] += HEAD_SEAT - Vector2(0, -67)
		draw_clipped(canvas, atlas, source, image_bounds(source, hair[1], at, hair[2]), hair_window, tint)
	if gear.glasses >= 0:
		var glasses: Array = GLASSES[gear.glasses]
		canvas.draw_set_transform_matrix(head * glasses_mount(gear.glasses))
		paint(canvas, ACCESSORIES if gear.glasses == 2 else HEAD_ATLAS, glasses[0], glasses[1],
			Vector2.ZERO, Vector2.ONE, tint)
	if gear.hat > 0:
		var hat: Array = HATS[gear.hat - 1]
		canvas.draw_set_transform_matrix(head)
		paint(canvas, ACCESSORIES, hat[0], hat[1], head_point(SKULL) + hat[3], hat[2], tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static func draw_arm(canvas: CanvasItem, world: Transform2D, outfit: int, shoulder: Vector2,
		palm: Vector2, far: bool, tint: Color, width_k := 1.0) -> void:
	var reach := palm - shoulder
	var bend := Vector2(-reach.y, reach.x).normalized()
	if bend.y < 0.0:
		bend = -bend
	var elbow := shoulder.lerp(palm, 0.48) + bend * (2.0 if far else 3.8)
	var arm: Array = ACTION_ARMS[outfit]
	limb(canvas, world, arm[0], arm[1], arm[2], shoulder, elbow, 0.061 * width_k if far else 0.066 * width_k, tint)
	limb(canvas, world, arm[3], arm[4], arm[5], elbow, palm, 0.057 * width_k if far else 0.063 * width_k, tint)


static func limb(canvas: CanvasItem, world: Transform2D, source: Rect2, from: Vector2, to: Vector2,
		start: Vector2, end: Vector2, width: float, tint: Color) -> void:
	var rest := to - from
	var reach := end - start
	var angle := reach.angle()
	var xform := Transform2D(angle, Vector2(maxf(reach.length(), 0.8) / rest.length(), width), 0.0, start)
	canvas.draw_set_transform_matrix(world * xform * Transform2D(-rest.angle(), Vector2.ZERO))
	paint(canvas, ACTION, source, from, Vector2.ZERO, Vector2.ONE, tint)


static func draw_clipped(canvas: CanvasItem, atlas: Texture2D, source: Rect2, bounds: Rect2,
		mask: PackedVector2Array, tint: Color) -> void:
	var rectangle := PackedVector2Array([bounds.position, Vector2(bounds.end.x, bounds.position.y),
		bounds.end, Vector2(bounds.position.x, bounds.end.y)])
	for contour: PackedVector2Array in Geometry2D.intersect_polygons(rectangle, mask):
		draw_mesh(canvas, atlas, source, bounds, contour, tint)


static func draw_mesh(canvas: CanvasItem, atlas: Texture2D, source: Rect2, bounds: Rect2,
		contour: PackedVector2Array, tint: Color) -> void:
	var uv := PackedVector2Array()
	for point: Vector2 in contour:
		uv.append((source.position + (point - bounds.position) * source.size / bounds.size) / atlas.get_size())
	canvas.draw_polygon(contour, PackedColorArray([tint]), uv, atlas)


static func paint(canvas: CanvasItem, texture: Texture2D, source: Rect2, anchor: Vector2, at: Vector2,
		scale: Vector2, tint: Color) -> void:
	canvas.draw_texture_rect_region(texture, image_bounds(source, anchor, at, scale), source, tint, false, true)


static func image_bounds(source: Rect2, anchor: Vector2, at: Vector2, scale: Vector2) -> Rect2:
	return Rect2(at + (source.position - anchor) * scale, source.size * scale)


## Squeezed eye and a small open grimace over the painted side face, while a hit lands.
static func _draw_hurt_face(canvas: CanvasItem, tint: Color) -> void:
	var lid := PackedVector2Array()
	for index in range(18):
		var turn := TAU * index / 18.0
		lid.append(head_point(HURT_EYE + Vector2(cos(turn) * 25.0, sin(turn) * 40.0)))
	canvas.draw_colored_polygon(lid, FACE_SKIN * tint)
	canvas.draw_polyline(PackedVector2Array([head_point(Vector2(343, 322)), head_point(Vector2(372, 342)),
		head_point(Vector2(345, 361))]), FACE_INK * tint, 3.4, true)
	var mouth := PackedVector2Array()
	for index in range(12):
		var turn := TAU * index / 12.0
		mouth.append(head_point(Vector2(376, 428) + Vector2(cos(turn) * 9.0, sin(turn) * 7.0)))
	canvas.draw_colored_polygon(mouth, FACE_DETAIL * tint)


static func head_point(point: Vector2) -> Vector2:
	return HEAD_SEAT + (point - NECK) * HEAD_SCALE


static func glasses_mount(index: int) -> Transform2D:
	var item: Array = GLASSES[index]
	var source_line: Vector2 = item[2] - item[1]
	var target_line := head_point(EAR) - head_point(EYE)
	return Transform2D(source_line.angle_to(target_line), Vector2.ONE * (target_line.length() / source_line.length()),
		0.0, head_point(EYE))
