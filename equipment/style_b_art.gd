extends RefCounted
## Style B Pilot on the standard body "chuan" (docs/design/body-size-chuan.md).
##
## Every head layer (bald head, face frames, hair, cap) was drawn on one head canvas, so one placement
## fits them all: no per-item crop, anchor or scale. Measurements below are in canvas pixels of the
## approved art; the textures in art/equipment/body/chuan/ are those canvases cropped to a shared box
## (ORIGIN) and halved (TEXTURE_SCALE).
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")

const HEAD_SIDE = preload("res://art/equipment/body/chuan/head_side.png")
const FACE_BLINK = preload("res://art/equipment/body/chuan/face_side_blink.png")
const FACE_CRY = preload("res://art/equipment/body/chuan/face_side_cry.png")
const FACE_SAD = preload("res://art/equipment/body/chuan/face_side_sad.png")
const HAIR_SIDE = preload("res://art/equipment/body/chuan/hair_side.png")
const HAIR_SIDE_UNDER_HAT = preload("res://art/equipment/body/chuan/hair_side_under_hat.png")
const HAT_SIDE = preload("res://art/equipment/body/chuan/hat_side.png")
const HEAD_FRONT = preload("res://art/equipment/body/chuan/head_front.png")
const HAIR_FRONT = preload("res://art/equipment/body/chuan/hair_front.png")
const HAIR_FRONT_UNDER_HAT = preload("res://art/equipment/body/chuan/hair_front_under_hat.png")
const HAT_FRONT = preload("res://art/equipment/body/chuan/hat_front.png")
const NY_FRONT = preload("res://art/equipment/body/chuan/hat_ny_front.png")
const NY_SIDE = preload("res://art/equipment/body/chuan/hat_ny_side.png")
const NY_FRONT_ORIGIN := Vector2(474, 357)
const NY_SIDE_ORIGIN := Vector2(298, 177)
# Captain cap, option F approved 2026-12-07: the approved atlas cap bent onto the B head canvases
# (captures/2026-12-07/sd11-mu-thuyen-truong/). Side: band front at (905, 598) just above the brow,
# crown 124 px over the skull, back edge meeting the nape at (366, 747). Front: visor bottom y 702–706.
# Full canvas resolution, like the NY cap. Still hidden from players (Catalog.HIDDEN_HATS) until approved.
const CAPTAIN_FRONT = preload("res://art/equipment/body/chuan/hat_captain_front.png")
const CAPTAIN_SIDE = preload("res://art/equipment/body/chuan/hat_captain_side.png")
const CAPTAIN_FRONT_ORIGIN := Vector2(402, 297)
const CAPTAIN_SIDE_ORIGIN := Vector2(254, 242)
const HAT_CAPTAIN := 3
const CHIEFTAIN_FRONT = preload("res://art/equipment/body/chuan/hat_chieftain_front.png")
const CHIEFTAIN_SIDE = preload("res://art/equipment/body/chuan/hat_chieftain_side.png")
const CHIEFTAIN_FRONT_ORIGIN := Vector2(133, 9)
const CHIEFTAIN_SIDE_ORIGIN := Vector2(3, 48)
const HAIR_NINJA := 4
const HAIR_LAYERS := {
	1: {
		"side": preload("res://art/equipment/body/chuan/hair_bob_side.png"),
		"side_under_hat": preload("res://art/equipment/body/chuan/hair_bob_side_under_hat.png"),
		"front": preload("res://art/equipment/body/chuan/hair_bob_front.png"),
		"front_under_hat": preload("res://art/equipment/body/chuan/hair_bob_front_under_hat.png"),
	},
	2: {
		"side": preload("res://art/equipment/body/chuan/hair_swept_side.png"),
		"side_under_hat": preload("res://art/equipment/body/chuan/hair_swept_side_under_hat.png"),
		"front": preload("res://art/equipment/body/chuan/hair_swept_front.png"),
		"front_under_hat": preload("res://art/equipment/body/chuan/hair_swept_front_under_hat.png"),
	},
	3: {
		"side": preload("res://art/equipment/body/chuan/hair_tousled_side.png"),
		"side_under_hat": preload("res://art/equipment/body/chuan/hair_tousled_side_under_hat.png"),
		"front": preload("res://art/equipment/body/chuan/hair_tousled_front.png"),
		"front_under_hat": preload("res://art/equipment/body/chuan/hair_tousled_front_under_hat.png"),
	},
	# Set Nhẫn Giả Gió head (docs/design/set-nhan-gia-gio.md): high bun and cloth mask in one layer.
	# The bun reaches past the shared head crop, so this layer has its own canvas origins. Only the
	# Set wears it and the Set brings no hat, so there is no cut "under hat" layer.
	HAIR_NINJA: {
		"side": preload("res://art/equipment/body/chuan/hair_ninja_side.png"),
		"front": preload("res://art/equipment/body/chuan/hair_ninja_front.png"),
		"side_origin": Vector2(53, 74),
		"front_origin": Vector2(329, 79),
	},
}
const BODY_GROUND = preload("res://art/equipment/body/chuan/body_ground.png")
const BODY_HOLD = preload("res://art/equipment/body/chuan/body_hold.png")
const BODY_FRONT = preload("res://art/equipment/body/chuan/body_front.png")
## Bodies drawn on the model B sheets, by body number: [lying, holding, front]. Same canvas layout as
## the Pilot sheets, so every frame, neck and limb measurement below fits them all.
const BODY_NINJA := 3
const BODY_SHEETS := {
	BODY_NINJA: [preload("res://art/equipment/body/chuan/body_ninja_ground.png"),
		preload("res://art/equipment/body/chuan/body_ninja_hold.png"),
		preload("res://art/equipment/body/chuan/body_ninja_front.png")],
}

const TEXTURE_SCALE := 2.0
const SIDE_ORIGIN := Vector2(217, 242)
const FRONT_ORIGIN := Vector2(395, 301)
const GROUND_ORIGIN := Vector2(41, 250)
const HOLD_ORIGIN := Vector2(137, 177)
# Front body D1.3 on the front head canvas, extended down to 1705×2150: crop origin of its texture.
const FRONT_BODY_ORIGIN := Vector2(544, 1092)

# Proportion chosen 2026-12-04, Gunny-like: bigger head, smaller body, head lowered over the neck.
const HEAD_K := 1.35
const BODY_K := 0.75
# How far the head sinks below the neck top, in body canvas pixels.
const SINK := 40.0

# Side head canvas (1479×1464): skull top and the point under the jaw that meets the neck.
const SIDE_SKULL_Y := 366.0
const SIDE_NECK := Vector2(700, 1060)
# Front head canvas (1705×1625): solid bounds, mapped onto the current front face width.
const FRONT_BOUNDS := Rect2(406, 406, 893, 813)
const FRONT_FACE := Rect2(-12.4, -51.8, 24.8, 22.6)
# Eye and ear centres on the side head, and the eye line on the front head, for glasses.
const SIDE_EYE := Vector2(922, 790)
const SIDE_EAR := Vector2(605, 862)
const FRONT_EYES := Vector2(852, 895)
# Boot soles of the front body D1.3, on the same canvas.
const FRONT_SOLE_Y := 1787.0
# Screen frames were fitted to the D1.2 figure (cap top y 310 to soles y 1714). The longer D1.3
# figure is scaled about the feet to that same overall height so no portrait touches its frame.
const FRONT_FIT_TOP := 310.0
const FRONT_FIT_HEIGHT := 1714.0 - FRONT_FIT_TOP

# Lying sheet A1: idle, crawl A, crawl B; neck top where the head seats; sole line.
const GROUND_FRAMES := [Rect2(40, 250, 660, 280), Rect2(735, 250, 670, 280), Rect2(1440, 250, 690, 280)]
const GROUND_NECKS := [Vector2(454, 271), Vector2(1156, 271), Vector2(1863, 271)]
const GROUND_SOLE := 519.0
# Holding sheet A2: armless torso, upper arm (shoulder → elbow), forearm (elbow → fist).
const HOLD_TORSO := Rect2(140, 180, 660, 350)
const HOLD_NECK := Vector2(681, 203)
const HOLD_SHOULDER := Vector2(670, 395)
const HOLD_SOLE := 520.0
const UPPER_ARM := [Rect2(1100, 280, 340, 220), Vector2(1190, 390), Vector2(1390, 415)]
const FOREARM := [Rect2(1645, 330, 370, 165), Vector2(1690, 400), Vector2(1950, 415)]


## Style B has three hair styles, the Pilot kit and the Nhẫn Giả Gió Set natively.
## Bodies 1 (Thuyền trưởng) and 2 (Trinh sát) reuse the authored horizontal atlas
## shrunk to the B stature; the courier piece is re-anchored on the bigger B head and the captain
## cap has its own layers on the B head canvases. Glasses are mounted on the B eye and ear like the
## atlas mounts them. Anything else keeps the authored atlas so nothing is drawn on a head it was
## not fitted to.
static func applies(look: Dictionary) -> bool:
	return not look.is_empty() and look.body in [0, 1, 2, BODY_NINJA] \
		and (look.hair == 0 or HAIR_LAYERS.has(look.hair)) \
		and look.hat in [0, 1, 2, 3, ProfileArt.HAT_CHIEFTAIN, ProfileArt.HAT_NY]


static func target_neck() -> Vector2:
	return ProfileArt.TARGET_NECK * BODY_K


static func ground_scale(frame: int) -> float:
	return -target_neck().y / (GROUND_SOLE - GROUND_NECKS[frame].y)


static func hold_scale() -> float:
	return -target_neck().y / (HOLD_SOLE - HOLD_NECK.y)


## Rig points in the battle world (before battle_space), matching the smaller body.
static func world_point(actor_point: Vector2) -> Vector2:
	return ProfileArt.BATTLE_OFFSET + actor_point * ProfileArt.BATTLE_SCALE


static func neck() -> Vector2:
	return world_point(target_neck())


static func shoulder() -> Vector2:
	return world_point(target_neck() + (HOLD_SHOULDER - HOLD_NECK) * hold_scale())


static func back_mount() -> Vector2:
	return ProfileArt.BACK_MOUNT * BODY_K


static func draw_body(canvas: CanvasItem, actor: Transform2D, pose: int, action: bool, tint: Color,
		body := 0) -> void:
	if body > 0 and not BODY_SHEETS.has(body):
		_atlas_body(canvas, actor, body, pose, action, tint)
		return
	canvas.draw_set_transform_matrix(actor)
	if action:
		_paint(canvas, _hold_sheet(body), HOLD_ORIGIN, HOLD_TORSO, HOLD_NECK, target_neck(), hold_scale(), tint)
	else:
		_paint(canvas, _ground_sheet(body), GROUND_ORIGIN, GROUND_FRAMES[pose], GROUND_NECKS[pose], target_neck(),
			ground_scale(pose), tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static func _ground_sheet(body: int) -> Texture2D:
	return BODY_SHEETS[body][0] if BODY_SHEETS.has(body) else BODY_GROUND


static func _hold_sheet(body: int) -> Texture2D:
	return BODY_SHEETS[body][1] if BODY_SHEETS.has(body) else BODY_HOLD


## Front body of a model B body number; body 0 follows `front_body`, which captures may swap.
static func front_sheet(body: int) -> Texture2D:
	return BODY_SHEETS[body][2] if BODY_SHEETS.has(body) else front_body


## Atlas bodies at the B stature: the collar still seats on the B neck (higher, because the body
## is smaller) so the soles stay on the ground line and the big B head covers the collar.
static func _atlas_body(canvas: CanvasItem, actor: Transform2D, body: int, pose: int, action: bool,
		tint: Color) -> void:
	canvas.draw_set_transform_matrix(actor)
	var frame: Array = ProfileArt.ACTION_BODIES[body] if action else ProfileArt.OUTFITS[body][pose]
	var atlas: Texture2D = ProfileArt.ACTION if action else (ProfileArt.SCOUT if body == 2 else ProfileArt.BODY)
	var scale := Vector2(ProfileArt.BODY_SCALE_X * BODY_K,
		-target_neck().y / (float(frame[2]) - frame[1].y))
	ProfileArt.paint(canvas, atlas, frame[0], frame[1], target_neck(), scale, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Upper arm and forearm of the holding pose, stretched between shoulder, elbow and palm.
## Atlas bodies keep the authored atlas arms, narrowed to the smaller B stature.
static func draw_arm(canvas: CanvasItem, world: Transform2D, shoulder_point: Vector2, palm: Vector2,
		far: bool, tint: Color, body := 0) -> void:
	if body > 0 and not BODY_SHEETS.has(body):
		ProfileArt.draw_arm(canvas, world, body, shoulder_point, palm, far, tint, BODY_K)
		return
	var reach := palm - shoulder_point
	var bend := Vector2(-reach.y, reach.x).normalized()
	if bend.y < 0.0:
		bend = -bend
	var elbow := shoulder_point.lerp(palm, 0.48) + bend * (1.5 if far else 2.8)
	var width := hold_scale() * ProfileArt.BATTLE_SCALE * (0.92 if far else 1.0)
	var sheet := _hold_sheet(body)
	_limb(canvas, world, sheet, UPPER_ARM, shoulder_point, elbow, width, tint)
	_limb(canvas, world, sheet, FOREARM, elbow, palm, width, tint)


## The hair in use, on the head canvases (same crop and scale as the constants). Defaults to the short
## hair; capture scenarios swap in candidate hairstyles to check them in game before integration.
static var hair_side: Texture2D = HAIR_SIDE
static var hair_side_under_hat: Texture2D = HAIR_SIDE_UNDER_HAT
static var hair_front: Texture2D = HAIR_FRONT
static var hair_front_under_hat: Texture2D = HAIR_FRONT_UNDER_HAT


static func front_hair(index: int, under_hat := false) -> Texture2D:
	if index == 0:
		return hair_front_under_hat if under_hat else hair_front
	var layers: Dictionary = HAIR_LAYERS[index]
	return layers.get("front_under_hat", layers.front) if under_hat else layers.front


static func _side_hair(index: int, under_hat: bool) -> Texture2D:
	if index == 0:
		return hair_side_under_hat if under_hat else hair_side
	var layers: Dictionary = HAIR_LAYERS[index]
	return layers.get("side_under_hat", layers.side) if under_hat else layers.side


static var _earless_side_faces: Dictionary = {}


static func side_face_texture(face: String, show_ear := true) -> Texture2D:
	var texture: Texture2D = {"blink": FACE_BLINK, "cry": FACE_CRY, "sad": FACE_SAD}.get(face, HEAD_SIDE)
	if show_ear:
		return texture
	if not _earless_side_faces.has(texture):
		var image := texture.get_image()
		image.convert(Image.FORMAT_RGBA8)
		# Coordinates on the shared B head canvas. Blend just the ear drawing into the surrounding skin.
		var center := (Vector2(606, 862) - SIDE_ORIGIN) / TEXTURE_SCALE
		var radius := Vector2(137, 174) / TEXTURE_SCALE
		var sample_x := roundi((750.0 - SIDE_ORIGIN.x) / TEXTURE_SCALE)
		for y in range(floori(center.y - radius.y), ceili(center.y + radius.y)):
			var skin := image.get_pixel(sample_x, y)
			for x in range(floori(center.x - radius.x), ceili(center.x + radius.x)):
				var distance := ((Vector2(x, y) - center) / radius).length()
				if distance < 1.0:
					var pixel := image.get_pixel(x, y)
					var blended := pixel.lerp(skin, 1.0 - smoothstep(0.90, 1.0, distance))
					blended.a = pixel.a
					image.set_pixel(x, y, blended)
		_earless_side_faces[texture] = ImageTexture.create_from_image(image)
	return _earless_side_faces[texture]


## Face: "" (normal), "blink", "cry" (hit) or "sad" (low health).
static func draw_head(canvas: CanvasItem, actor: Transform2D, look: Dictionary, tint: Color, tilt: float,
		face: String) -> void:
	var seat := target_neck() + Vector2(-2, 2) + Vector2(0, SINK * ground_scale(0))
	canvas.draw_set_transform_matrix(actor * Transform2D(tilt, seat) * Transform2D(0.0, -seat))
	var scale := (ProfileArt.NECK.y - ProfileArt.SKULL.y) * ProfileArt.HEAD_SCALE \
		/ (SIDE_NECK.y - SIDE_SKULL_Y) * HEAD_K
	var chieftain: bool = look.hat == ProfileArt.HAT_CHIEFTAIN
	var layers: Array[Texture2D] = [side_face_texture(face, not chieftain and look.get("show_side_ear", true))]
	var hair_texture: Texture2D = null
	if not chieftain:
		hair_texture = _side_hair(look.hair, _hair_under_hat(look.hat))
		layers.append(hair_texture)
	if look.hat == 1:
		layers.append(HAT_SIDE)
	var head := actor * Transform2D(tilt, seat) * Transform2D(0.0, -seat)
	for texture in layers:
		if texture == HAT_SIDE and look.glasses >= 0:
			_draw_side_glasses(canvas, head, look.glasses, seat, scale, tint)
			canvas.draw_set_transform_matrix(head)
		var origin := _hair_origin(look.hair, "side", SIDE_ORIGIN) if texture == hair_texture else SIDE_ORIGIN
		_paint(canvas, texture, origin, Rect2(origin, texture.get_size() * TEXTURE_SCALE),
			SIDE_NECK, seat, scale, tint)
	if look.hat != 1 and look.glasses >= 0:
		_draw_side_glasses(canvas, head, look.glasses, seat, scale, tint)
	if chieftain:
		canvas.draw_set_transform_matrix(head)
		canvas.draw_texture_rect(CHIEFTAIN_SIDE, Rect2(seat + (CHIEFTAIN_SIDE_ORIGIN - SIDE_NECK) * scale,
			CHIEFTAIN_SIDE.get_size() * scale), false, tint)
	elif look.hat == ProfileArt.HAT_NY:
		canvas.draw_set_transform_matrix(head)
		canvas.draw_texture_rect(NY_SIDE, Rect2(seat + (NY_SIDE_ORIGIN - SIDE_NECK) * scale,
			NY_SIDE.get_size() * scale), false, tint)
	elif look.hat == HAT_CAPTAIN:
		canvas.draw_set_transform_matrix(head)
		canvas.draw_texture_rect(CAPTAIN_SIDE, Rect2(seat + (CAPTAIN_SIDE_ORIGIN - SIDE_NECK) * scale,
			CAPTAIN_SIDE.get_size() * scale), false, tint)
	elif look.hat >= 2:
		_atlas_hat(canvas, head, look.hat, seat, scale, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Head canvas origin of a hair layer's crop: the shared box, unless the layer has its own.
static func _hair_origin(index: int, view: String, shared: Vector2) -> Vector2:
	return HAIR_LAYERS.get(index, {}).get(view + "_origin", shared)


## Hats drawn over the cut "under hat" hair layer instead of the full hairstyle.
static func _hair_under_hat(hat: int) -> bool:
	return hat == 1 or hat == HAT_CAPTAIN or hat == ProfileArt.HAT_NY


## Atlas hat (courier piece) re-anchored on the bigger B head: the old skull offset is
## mapped at the B head scale, the hat sprite is enlarged by HEAD_K so it covers the crown.
## Known to sit low (old atlas offset applied in B units); the captain cap moved off this path.
static func _atlas_hat(canvas: CanvasItem, head: Transform2D, hat: int, seat: Vector2,
		scale: float, tint: Color) -> void:
	var item: Array = ProfileArt.HATS[hat - 1]
	var at: Vector2 = seat + (ProfileArt.SKULL - ProfileArt.NECK) * scale + item[3]
	canvas.draw_set_transform_matrix(head)
	ProfileArt.paint(canvas, ProfileArt.ACCESSORIES, item[0], item[1], at,
		Vector2(item[2].x, item[2].y) * HEAD_K, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## The atlas glasses, laid from the ear to the eye of the B head (as ProfileArt.glasses_mount does).
static func _draw_side_glasses(canvas: CanvasItem, head: Transform2D, index: int, seat: Vector2,
		scale: float, tint: Color) -> void:
	var item: Array = ProfileArt.GLASSES[index]
	var eye := seat + (SIDE_EYE - SIDE_NECK) * scale
	var ear := seat + (SIDE_EAR - SIDE_NECK) * scale
	var source_line: Vector2 = item[2] - item[1]
	var target_line := ear - eye
	canvas.draw_set_transform_matrix(head * Transform2D(source_line.angle_to(target_line),
		Vector2.ONE * (target_line.length() / source_line.length()), 0.0, eye))
	ProfileArt.paint(canvas, ProfileArt.ACCESSORIES if index == 2 else ProfileArt.HEAD_ATLAS, item[0], item[1],
		Vector2.ZERO, Vector2.ONE, tint)


## Front view (lobby, Person page, bag, room, HUD portraits): the B front body D1.3 under the B head,
## both on the front head canvas at HEAD_K, boot soles on the actor's feet, the whole figure scaled to
## the fitted height (FRONT_FIT_HEIGHT).
## The front body in use. Defaults to D1.3; capture scenarios swap in candidate bodies to compare.
static var front_body: Texture2D = BODY_FRONT
static var front_body_origin := FRONT_BODY_ORIGIN
static var front_sole_y := FRONT_SOLE_Y


static func draw_front(canvas: CanvasItem, actor: Transform2D, look: Dictionary, tint: Color) -> void:
	if look.body > 0 and not BODY_SHEETS.has(look.body):
		_atlas_front_body(canvas, actor, look.body, tint)
	var k := FRONT_FACE.size.x / FRONT_BOUNDS.size.x
	var sole := FRONT_FACE.position + (Vector2(FRONT_BOUNDS.get_center().x, front_sole_y)
		- FRONT_BOUNDS.position) * k + ProfileArt.FRONT_HEAD_SHIFT
	var fit := FRONT_FIT_HEIGHT / (front_sole_y - FRONT_FIT_TOP)
	canvas.draw_set_transform_matrix(actor * Transform2D(0.0, Vector2.ONE * HEAD_K * fit, 0.0,
		-sole * HEAD_K * fit) * Transform2D(0.0, ProfileArt.FRONT_HEAD_SHIFT))
	var body_at := FRONT_FACE.position + (front_body_origin - FRONT_BOUNDS.position) * k
	if look.body == 0 or BODY_SHEETS.has(look.body):
		var body_texture := front_sheet(look.body)
		canvas.draw_texture_rect(body_texture, Rect2(body_at, body_texture.get_size() * TEXTURE_SCALE * k), false,
			tint)
	var at := FRONT_FACE.position + (FRONT_ORIGIN - FRONT_BOUNDS.position) * k
	var chieftain: bool = look.hat == ProfileArt.HAT_CHIEFTAIN
	var layers: Array[Texture2D] = [HEAD_FRONT]
	var hair_texture: Texture2D = null
	if not chieftain:
		hair_texture = front_hair(look.hair, _hair_under_hat(look.hat))
		layers.append(hair_texture)
	if look.hat == 1:
		layers.append(HAT_FRONT)
	for texture in layers:
		if texture == HAT_FRONT and look.glasses >= 0:
			_draw_front_glasses(canvas, look.glasses, k, tint)
		var shift := (_hair_origin(look.hair, "front", FRONT_ORIGIN) - FRONT_ORIGIN) * k \
			if texture == hair_texture else Vector2.ZERO
		canvas.draw_texture_rect(texture, Rect2(at + shift, texture.get_size() * TEXTURE_SCALE * k), false, tint)
	if look.hat != 1 and look.glasses >= 0:
		_draw_front_glasses(canvas, look.glasses, k, tint)
	if chieftain:
		var hat_at := FRONT_FACE.position + (CHIEFTAIN_FRONT_ORIGIN - FRONT_BOUNDS.position) * k
		canvas.draw_texture_rect(CHIEFTAIN_FRONT, Rect2(hat_at, CHIEFTAIN_FRONT.get_size() * k), false, tint)
	elif look.hat == ProfileArt.HAT_NY:
		var hat_at := FRONT_FACE.position + (NY_FRONT_ORIGIN - FRONT_BOUNDS.position) * k
		canvas.draw_texture_rect(NY_FRONT, Rect2(hat_at, NY_FRONT.get_size() * k), false, tint)
	elif look.hat == HAT_CAPTAIN:
		var hat_at := FRONT_FACE.position + (CAPTAIN_FRONT_ORIGIN - FRONT_BOUNDS.position) * k
		canvas.draw_texture_rect(CAPTAIN_FRONT, Rect2(hat_at, CAPTAIN_FRONT.get_size() * k), false, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	if look.hat == 2:
		_atlas_front_hat(canvas, actor, look.hat, tint)


## Atlas front bodies at the B stature: collar on the higher B neck, soles on the ground line.
static func _atlas_front_body(canvas: CanvasItem, actor: Transform2D, body: int, tint: Color) -> void:
	canvas.draw_set_transform_matrix(actor)
	var entry: Array = ProfileArt.FRONT_BODIES[body]
	var neck := Vector2(0.0, ProfileArt.FRONT_NECK.y * BODY_K)
	var scale := Vector2(ProfileArt.FRONT_BODY_WIDTH * BODY_K,
		-neck.y / (float(entry[2]) - entry[1].y))
	ProfileArt.paint(canvas, ProfileArt.FRONT, entry[0], entry[1], neck, scale, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Atlas front hats, on the same portrait slot the fitted B head fills.
static func _atlas_front_hat(canvas: CanvasItem, actor: Transform2D, hat: int, tint: Color) -> void:
	var item: Array = ProfileArt.FRONT_HATS[hat - 1]
	canvas.draw_set_transform_matrix(actor)
	ProfileArt.paint(canvas, ProfileArt.FRONT, item[0], item[1], item[3],
		Vector2(item[2].x, item[2].y), tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static func _draw_front_glasses(canvas: CanvasItem, index: int, k: float, tint: Color) -> void:
	var glasses: Array = ProfileArt.FRONT_GLASSES[index]
	var at := FRONT_FACE.position + (FRONT_EYES - FRONT_BOUNDS.position) * k
	ProfileArt.paint(canvas, ProfileArt.FRONT, glasses[0], glasses[1], at, Vector2.ONE * glasses[2], tint)


## Draw `source` (canvas pixels) of a cropped, halved texture so that `anchor` lands on `at`.
static func _paint(canvas: CanvasItem, texture: Texture2D, origin: Vector2, source: Rect2, anchor: Vector2,
		at: Vector2, scale: float, tint: Color) -> void:
	var region := Rect2((source.position - origin) / TEXTURE_SCALE, source.size / TEXTURE_SCALE)
	canvas.draw_texture_rect_region(texture, ProfileArt.image_bounds(source, anchor, at, Vector2.ONE * scale),
		region, tint, false, true)


static func _limb(canvas: CanvasItem, world: Transform2D, sheet: Texture2D, part: Array, start: Vector2, end: Vector2,
		width: float, tint: Color) -> void:
	var from: Vector2 = part[1]
	var rest: Vector2 = part[2] - from
	var reach := end - start
	var stretch := maxf(reach.length(), 0.8) / (rest.length() * width)
	var xform := Transform2D(reach.angle(), Vector2(stretch, 1.0) * width, 0.0, start)
	canvas.draw_set_transform_matrix(world * xform * Transform2D(-rest.angle(), Vector2.ZERO))
	_paint(canvas, sheet, HOLD_ORIGIN, part[0], from, Vector2.ZERO, 1.0, tint)
