extends "res://equipment/avatar_rig.gd"

const WeaponArt = preload("res://equipment/battle_weapon_art.gd")
const Rules = preload("res://battle/match_rules.gd")
const HandLayer = preload("res://equipment/hand_layer.gd")
const BAY_PLANE = preload("res://art/items/teleport_plane.png")
const BAY_PLANE_REGION := Rect2(154, 52, 1548, 720)
## Bay in the hand (SD-11 draft, 2026-12-15): the B throw strip holds the paper plane by its keel while
## the equipped weapon stays slung, like DDTank41 (ball 3 has ActionType 0, the throw action) and Gunny
## Java (`throwingActor` forces the throw pose, `drawHeldItem` draws the plane at the throw hand).
## The plane comes off the back like Lu Gạch's brick; grip is in plane-region pixels, nose to the right.
const FLY_HAND := {"action": "throw", "angle": 8, "back_angle": 0, "back_mount": [-9.0, -17.0],
	"carry": "stay", "over_head": true, "held": {"grip": [520, 480], "scale": 0.018, "turn": -20}}
## Set by the arena while the seat's shot is the Bay plane.
var fly_throw := false
static var _fly_plane: AtlasTexture
const STRAP_SHADOW := Color("#26282e")
const STRAP_LEATHER := Color("#b18554")
const STRAP_BRASS := Color("#ffce80")
const DRAW_TIME := 0.20
const ACTION_HOLD := 0.10
const ACTION_RETURN := 0.20
# Seconds for draw, release and return.
const MOTION := {
	"cannon": Vector3(0.23, 0.13, 0.25),
	"grenade": Vector3(0.23, 0.13, 0.20),
	"lightning": Vector3(0.18, 0.09, 0.18),
	"brick": Vector3(0.23, 0.13, 0.25),
	"minotaur": Vector3(0.23, 0.13, 0.25),
	"boomerang": Vector3(0.23, 0.13, 0.25),
}
const CRAWL_STRIDE := 62.0
var _crawl_distance := 0.0

var _draw_time := 0.0
var _charge_age := 0.0
## Whether the shot being drawn or released is a Pow (latched while charging, kept through the release).
var _pow_held := false
## Set to a Dictionary to receive the weapon placement of the next draw (tools/weapon_fit_editor.gd).
var fit_probe = null


func advance_weapon(delta: float, charging: bool) -> void:
	_charge_age = _charge_age + delta if charging else 0.0
	_draw_time = move_toward(_draw_time, _timing(_weapon_id()).x if charging else 0.0, delta)


func advance_ground(delta: float, is_alive: bool, distance: float) -> void:
	advance(delta, is_alive, distance > 0.01)
	if distance > 0.01:
		_crawl_distance = fposmod(_crawl_distance + distance, CRAWL_STRIDE)
	_walk_phase = TAU * _crawl_distance / CRAWL_STRIDE


func draw(canvas: CanvasItem, feet: Vector2, facing := 1.0, angle := REST_ANGLE,
		scale_factor := 1.0, options := {}) -> void:
	_draw_weapon_pose(canvas, feet, facing, angle, scale_factor, options, _weapon_id())


## Draft (2026-12-15, waiting on the user): Bay keeps the equipped weapon and its own draw and fire;
## the arena draws the paper plane in flight. DDTank41 and Gunny Java instead run the throw pose with
## the plane in the hand (DDTank41 ball 3 has ActionType 0; Gunny Java `throwingActor`).
func _weapon_id() -> String:
	return Catalog.weapon(loadout).get("combat", {}).get("id", "standard")


## The hand layer data of the shot: the Bay plane while `fly_throw` is set on a B body that can throw,
## else the equipped weapon's catalog "hand".
func _hand() -> Dictionary:
	var fly := _fly_hand()
	return fly if not fly.is_empty() else HandLayer.weapon(Catalog.weapon(loadout))


func _fly_hand() -> Dictionary:
	if not fly_throw:
		return {}
	var look := _profile_look()
	if not (StyleB.applies(look) and HandLayer.applies(look.body)):
		return {}
	if _fly_plane == null:
		_fly_plane = AtlasTexture.new()
		_fly_plane.atlas = BAY_PLANE
		_fly_plane.region = BAY_PLANE_REGION
	var hand := FLY_HAND.duplicate(true)
	hand.held.texture = _fly_plane
	return hand


func _timing(id: String) -> Vector3:
	if fly_throw and not _fly_hand().is_empty():
		return MOTION.brick
	return MOTION.get(id, Vector3(DRAW_TIME, ACTION_HOLD, ACTION_RETURN))


func _ground_options(options: Dictionary) -> Dictionary:
	var timing := _timing(_weapon_id())
	var ground := options.duplicate()
	var firing: bool = alive and not options.get("frozen", false) and _fire < timing.y
	var can_move: bool = (alive and not options.get("frozen", false) and not is_flying()
		and not options.get("finished", false) and not options.get("charging", false)
		and _fire >= timing.y + timing.z and _draw_time <= 0.0)
	ground.battle_pose = 1 if can_move and _walk > 0.02 else 2
	ground.rise = sin(clampf(_fire / timing.y, 0.0, 1.0) * PI) if firing else 0.0
	if reduced_motion:
		ground.rise *= 0.5
	return ground


func _draw_strap(canvas: CanvasItem, strap: PackedVector2Array, tint: Color) -> void:
	canvas.draw_polyline(strap, STRAP_SHADOW * tint, 3.0, true)
	canvas.draw_polyline(strap, STRAP_LEATHER * tint, 1.5, true)
	canvas.draw_rect(Rect2(strap[1] + Vector2(-1, -1), Vector2(2.5, 2.3)), STRAP_BRASS * tint)


func _draw_weapon_pose(canvas: CanvasItem, feet: Vector2, facing: float, angle: float,
		scale_factor: float, options: Dictionary, id: String) -> void:
	var can_attack: bool = alive and not options.get("frozen", false) and not is_flying() and not options.get("finished", false)
	var charging: bool = can_attack and options.get("charging", false)
	var timing := _timing(id)
	var fired := can_attack and not charging and _fire < timing.y + timing.z
	var volley_pending: bool = can_attack and options.get("volley_pending", false)
	var travel := _weapon_travel(can_attack, fired, volley_pending)
	var style: String = WeaponArt.item(id).get("style", "barrel")
	var action := travel >= 0.26
	var look := _profile_look()
	var hand := _hand()
	var flying_plane := not _fly_hand().is_empty()
	# MB-19: B bodies with a hand layer hold the weapon in the hand strip from the first frame of the
	# charge to the end of the return.
	var hand_layer: bool = not hand.is_empty() and StyleB.applies(look) and HandLayer.applies(look.body)
	if hand_layer:
		action = charging or fired or volley_pending
		if charging:
			_pow_held = options.get("pow", false)
	var pose_options := _ground_options(options)
	pose_options.external_weapon = true
	pose_options.hide_battle_arm = action
	var p := pose(feet, facing, angle, scale_factor, pose_options)
	var tint: Color = p.tint
	var local: Transform2D = p.world
	if not look.is_empty():
		p.profile_look = look
		# The side atlas has no bones: the hit slide reaches it through the body's world transform, which
		# only moves it (MB-16). A drawn weapon keeps the plain transform so the separate arms stay on the hands.
		p.profile_world = local * (Transform2D.IDENTITY if action else p.root)
		p.profile_head = p.profile_world
		p.body = Transform2D.IDENTITY
		p.neck = ProfileArt.BATTLE_OFFSET + ProfileArt.TARGET_NECK * ProfileArt.BATTLE_SCALE
		p.shoulder = ProfileArt.SHOULDER
		p.palm = Vector2(13, -3)
		p.far_palm = Vector2(20, -2.5)
		if StyleB.applies(look):
			p.style_b = true
			p.neck = StyleB.neck()
			p.shoulder = StyleB.shoulder()
			p.back_mount = StyleB.back_mount()
	var entry := {}
	var body_pose := {}
	if action and hand_layer:
		entry = HandLayer.frame(hand.action, "draw" if charging else "fire",
			_charge_age if charging else _fire, timing.y, volley_pending and not charging, look.body)
		body_pose = HandLayer.body_pose(look.body, entry.get("pose", "nam"))
		if not body_pose.is_empty():
			var neck: Array = body_pose.neck
			p.profile_head = p.profile_world * Transform2D(0.0, Vector2(neck[0], neck[1]) - StyleB.neck())
			if entry.pose == "quy":
				hand = hand.duplicate()
				hand.back_mount = hand.get("kneel_back_mount", body_pose.back)
				hand.back_angle = hand.get("kneel_back_angle", body_pose.back_angle)
	var mount := _mount(p, style)
	if not body_pose.is_empty():
		var back: Array = hand.back_mount if entry.pose == "quy" else body_pose.back
		var back_angle: float = hand.back_angle if entry.pose == "quy" else body_pose.back_angle
		mount = Transform2D(deg_to_rad(back_angle), Vector2(back[0], back[1]))
	var mount_default := mount
	var item := WeaponArt.item(id)
	if body_pose.is_empty() and item.has("mount_turn"):
		mount = Transform2D(item.mount_turn, mount.origin + item.get("mount_shift", Vector2.ZERO))
	var cast_angle := -deg_to_rad(_fire_angle if fired or volley_pending else angle)
	# MB-18 P2: a weapon with a fixed pose keeps it whatever the aim and launches from its muzzle lip.
	# Thrown kits, the quiver and the screen keep the fixed launch point.
	var fixed := fixed_pose()
	var muzzle: Vector2 = options.get("muzzle", Rules.MUZZLE_OFFSET)
	# Aim angles still refer to the field's horizontal. The Arena supplies the actual launch point.
	var mirror := Vector2(facing, 1.0)
	var aim := Vector2.from_angle(cast_angle) * mirror
	var inverse := local.affine_inverse()
	var direction := inverse.basis_xform(aim).normalized()
	var muzzle_world := visual_feet(feet) + muzzle * mirror * scale_factor
	if not fixed.is_empty():
		muzzle_world = local * fixed.launch_point
	var tip := inverse * Vector2(options.get("muzzle_world", muzzle_world))
	var kick := sin(clampf(_fire / timing.y, 0.0, 1.0) * PI) * 2.4 if fired else 0.0
	if id == "cannon":
		kick *= 1.15 if reduced_motion else 2.9
	elif id == "lightning":
		kick *= 0.35
	var front := _front_hold(id, style, tip - direction * kick, direction)
	if not fixed.is_empty():
		front = Transform2D(-deg_to_rad(fixed.tilt), fixed.fist)
		front.origin -= front.x * kick
		p.fixed_pose = fixed
	var shoulder: Vector2 = p.body * p.shoulder
	var side := Transform2D(-1.03 if style in ["barrel", "staff"] else 0.05,
		shoulder + Vector2(-2.0, -9.0))
	if not look.is_empty() and style in ["barrel", "staff"]:
		side = Transform2D(-1.52, p.get("back_mount", ProfileArt.BACK_MOUNT) + Vector2(-1.0, -7.0))
	var side_default := side
	if item.has("side_turn"):
		side = Transform2D(item.side_turn, shoulder + item.side_shift)
	if fit_probe != null:
		fit_probe.merge({"style": style, "local": local, "carry_local": p.get("profile_world", local),
			"mount": mount, "mount_default": mount_default, "side": side, "side_default": side_default,
			"shoulder": shoulder, "front": front, "size": _weapon_size(id)}, true)
	var transfer := mount.interpolate_with(side, minf(travel * 2.0, 1.0))
	if travel >= 0.5:
		transfer = side.interpolate_with(front, smoothstep(0.5, 1.0, travel))

	# Lu Gạch keeps its jar on the back while one brick is thrown (not on a Pow: the jar is in the hand).
	var stays_on_back: bool = hand_layer and hand.get("carry", "") == "stay" and not _pow_held
	if alive and (not action or style == "quiver" or stays_on_back):
		var carrier := mount if style == "quiver" or stays_on_back else transfer
		# A slung weapon rides with the side atlas body when a hit slides it.
		_draw_carried(canvas, id, p.get("profile_world", local), carrier, style, tint, travel)
	if look.is_empty():
		super.draw(canvas, feet, facing, angle, scale_factor, pose_options)
	elif not action:
		_draw_profile_body(canvas, p, scale_factor, false, options)
	if alive and look.is_empty():
		_draw_attachment(canvas, p, style)
	if alive and action and hand_layer:
		_draw_hand_layer(canvas, p, id, hand, entry, charging, scale_factor, options)
		if id == "lightning" and charging and travel >= 0.86 and not flying_plane:
			WeaponArt.staff_charge(canvas, local * tip, aim, options.get("charge", 0.0),
				_charge_age, reduced_motion, options.get("pow", false))
	elif alive and action:
		if not look.is_empty():
			_draw_profile_body(canvas, p, scale_factor, true, options)
		if fixed.is_empty():
			_draw_action(canvas, p, local, id, style, transfer, travel, front, tip, direction,
				charging, fired)
		else:
			_draw_fixed_hold(canvas, p, local, id, transfer, travel, front)
		if id == "lightning" and charging and travel >= 0.86 and not flying_plane:
			WeaponArt.staff_charge(canvas, local * tip, aim, options.get("charge", 0.0),
				_charge_age, reduced_motion, options.get("pow", false))
	if not look.is_empty():
		var pose_tilt := -0.035 if fired else 0.0
		if not body_pose.is_empty():
			pose_tilt = deg_to_rad(float(body_pose.head_angle))
		var tilt: float = pose_tilt - float(p.hit) * PRONE_HEAD_JOLT + cry_tremble()
		if not action and not options.get("frozen", false):
			tilt += idle_head_turn()
		if p.get("style_b", false):
			StyleB.draw_head(canvas, ProfileArt.battle_space(p.profile_head), look, tint, tilt,
				_style_b_face(p, options))
		else:
			ProfileArt.draw_head(canvas, ProfileArt.battle_space(p.profile_head), look, tint, tilt,
				is_crying())
		_draw_item_glow(canvas, p.drawn_feet, scale_factor)
	if p.has("hand_over_head"):
		var late: Array = p.hand_over_head
		_draw_held_with_glow(canvas, p.profile_world, late[0], hand, late[1], late[2], tint, late[3], "item")
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_profile_body(canvas: CanvasItem, p: Dictionary, scale_factor: float,
		action: bool, options: Dictionary) -> void:
	if not options.get("hide_shadow", false):
		_draw_shadow(canvas, p.contact, scale_factor, 0.0)
	var key := profile_ground_frame(p.stride)
	if p.get("style_b", false):
		StyleB.draw_body(canvas, ProfileArt.battle_space(p.get("profile_world", p.world)), key, action, p.tint,
			p.profile_look.body)
		return
	ProfileArt.draw_body(canvas, ProfileArt.battle_space(p.get("profile_world", p.world)),
		p.profile_look.body, key, action, p.tint)


## Style B face frame: crying for CRY_TIME after a hit, eyes shut when knocked out, else the idle blinks.
## Only alive or knocked out matters; low health has no face of its own.
func _style_b_face(p: Dictionary, options: Dictionary) -> String:
	if p.expression == "ko":
		return "blink"
	if is_crying() and not options.get("frozen", false):
		return "cry"
	return "blink" if is_blinking(p.tint) else ""


static func profile_ground_frame(stride: float) -> int:
	if absf(stride) < 0.20:
		return 0
	return 1 if stride > 0.0 else 2


func _draw_prone_arm(canvas: CanvasItem, p: Dictionary, palm: Vector2, far: bool, tint: Color) -> void:
	if not p.has("profile_look"):
		super._draw_prone_arm(canvas, p, palm, far, tint)
		return
	var shoulder: Vector2 = p.shoulder + (Vector2(5, -1) if far else Vector2.ZERO)
	if p.get("style_b", false):
		StyleB.draw_arm(canvas, p.world, shoulder, palm, far, tint, p.profile_look.body)
		return
	ProfileArt.draw_arm(canvas, p.world, p.profile_look.body, shoulder, palm, far, tint)


func _weapon_travel(can_attack: bool, fired: bool, volley_pending: bool) -> float:
	if not can_attack:
		return 0.0
	if volley_pending:
		return 1.0
	var timing := _timing(_weapon_id())
	if fired:
		return 1.0 - smoothstep(timing.y, timing.y + timing.z, _fire)
	return smoothstep(0.0, timing.x, _draw_time)


func _mount(p: Dictionary, style: String) -> Transform2D:
	var torso: Transform2D = p.body
	var neck: Vector2 = p.neck
	var point := torso * Vector2(0.0, neck.y * 0.49) + Vector2(-4.5, -5.3)
	if p.has("profile_look"):
		point = p.get("back_mount", ProfileArt.BACK_MOUNT)
	var rotation := -0.25
	match style:
		"barrel", "staff":
			point += Vector2(-1.5, -1.9)
			rotation = -2.29
		"quiver":
			rotation = 2.71
	return Transform2D(rotation, point)

func _front_hold(id: String, style: String, tip: Vector2, direction: Vector2) -> Transform2D:
	match style:
		"barrel", "staff":
			return Transform2D(direction.angle(), tip)
		"screen":
			return Transform2D(clampf(direction.angle() + 0.75, -0.30, 0.1), tip)
		"quiver":
			return Transform2D(0.0, tip - direction * 6.0)
		_:
			return Transform2D(0.0, Vector2(tip.x - (5.0 if id == "brick" else 3.5), 0.0))


func _draw_carried(canvas: CanvasItem, id: String, local: Transform2D, mount: Transform2D,
		style: String, tint: Color, travel := 0.0) -> void:
	var slung := (local * mount).scaled_local(Vector2(1.0, _carry_turn(id, travel)))
	_weapon_sprite(canvas, id, slung, Vector2(0.5, 0.55), tint)
	var span := _weapon_size(id) * 0.34
	if style == "quiver":
		var casing := Rect2(1.0, -span.y * 0.8, span.x + 0.3, span.y * 1.7)
		canvas.draw_rect(casing.grow(0.5), STRAP_SHADOW * tint)
		canvas.draw_rect(casing, Color("#886445") * tint)
		canvas.draw_rect(casing.grow(-0.55), STRAP_LEATHER * tint, false, 0.75)
	if style == "barrel" or style == "staff":
		_draw_strap(canvas, PackedVector2Array([Vector2(-1.0, -span.y), Vector2(0.0, 0.0),
			Vector2(1.0, span.y)]), tint)
	elif style == "quiver":
		for x: float in [-span.x * 0.43, span.x * 0.50]:
			_draw_strap(canvas, PackedVector2Array([Vector2(x - 0.8, -span.y),
				Vector2(x, -span.y * 0.16), Vector2(x + 1.6, span.y)]), tint)
	else:
		_draw_strap(canvas, PackedVector2Array([Vector2(-span.x, 1.5),
			Vector2(-span.x * 0.20, 2.5), Vector2(span.x, 3.0)]), tint)
		if style == "screen":
			_draw_strap(canvas, PackedVector2Array([Vector2(-span.x, -span.y),
				Vector2(0, 0), Vector2(span.x, span.y)]), tint)


## Vertical scale of a weapon mirrored while slung: -1 on the back, turning about the barrel to 1
## over the first half of the draw. The switch from slung to held lands while it is edge-on.
func _carry_turn(id: String, travel: float) -> float:
	if not WeaponArt.item(id).get("carry_flip", false):
		return 1.0
	var turn := -cos(PI * smoothstep(0.0, 0.5, travel))
	# Keep a sliver of the side visible so the gun never blinks out.
	return maxf(absf(turn), 0.2) * (1.0 if turn >= 0.0 else -1.0)


func _draw_attachment(canvas: CanvasItem, p: Dictionary, style: String) -> void:
	canvas.draw_set_transform_matrix(p.world * p.body)
	var neck: Vector2 = p.neck
	_draw_strap(canvas, PackedVector2Array([neck * 0.76 - Vector2(4, 0),
		neck * 0.55 + Vector2(2, 0), neck * 0.37 + Vector2(6, 0)]), p.tint)


func _draw_action(canvas: CanvasItem, p: Dictionary, local: Transform2D, id: String, style: String,
		transfer: Transform2D, travel: float, front: Transform2D, tip: Vector2, direction: Vector2,
		charging: bool, fired: bool) -> void:
	var tint: Color = p.tint
	var settled := smoothstep(0.64, 1.0, travel)
	var holding := travel >= 0.75
	var size := _weapon_size(id)
	var grip := transfer * (size * Vector2(-0.32, 0.22))
	var support := transfer * (size * Vector2(0.31, 0.20))
	var pivot := Vector2(0.5, 0.55)
	var released := fired and _fire < ACTION_HOLD
	var payload := tip - direction * 4.0
	var shoulder: Vector2 = p.body * p.shoulder
	var item := WeaponArt.item(id)

	match style:
		"barrel", "staff":
			pivot = item.get("pivot", Vector2(0.93, 0.48))
			if item.has("hand"):
				# Both hands stay on the drawn sprite through the whole draw.
				var held := transfer.translated_local(size * (pivot - Vector2(0.5, 0.55)) * (1.0 - settled))
				grip = held * (size * item.hand)
				support = held * (size * item.brace)
			else:
				var hand := Vector2(-0.64, 0.24) if style == "barrel" else Vector2(-0.68, 0.07)
				if not WeaponArt.ITEMS.has(id):
					var art := _standard_art()
					pivot = -Catalog.bounds(art).position / size
					hand = Catalog.anchor(art, "grip") / size
				grip = grip.lerp(front * (size * hand), settled)
				var brace := Vector2(-0.31, 0.27) if id == "cannon" else Vector2(-0.43, 0.20)
				support = support.lerp(front * (size * brace), settled)
		"screen":
			pivot = Vector2(0.69, 0.32)
			grip = grip.lerp(front * (size * Vector2(-0.19, -0.24)), settled)
			support = support.lerp(front * (size * Vector2(-0.49, 0.49)), settled)
		"quiver":
			grip = grip.lerp(shoulder + Vector2(18, 0), settled)
			support = support.lerp(Vector2(19.0, -3.0), settled)
			payload = grip + Vector2(2.8, -1.6)
		_:
			pivot = Vector2(0.5, 1.0)
			grip = grip.lerp(tip - direction * 6.0 + Vector2(-3, 4), settled)
			support = support.lerp(front.origin + Vector2(-size.x * 0.45, -4.5), settled)
			payload = grip + Vector2(1.8, -4.1)
	if released and style in ["quiver", "kit"]:
		grip = tip - direction * minf(_fire * 25.0, 2.0)
	var far_palm: Vector2 = p.far_palm.lerp(support, smoothstep(0.48, 0.84, travel))
	var near_palm: Vector2 = p.palm.lerp(grip, smoothstep(0.26, 0.52, travel))
	if fit_probe != null:
		fit_probe.merge({"near_palm": near_palm, "far_palm": far_palm, "near_shoulder": p.shoulder,
			"style_b": p.get("style_b", false)}, true)
	if not item.get("one_hand", false):
		_draw_prone_arm(canvas, p, far_palm, true, tint.darkened(0.15))
	if style == "kit" and holding:
		WeaponArt.opened_kit(canvas, id, local * transfer, tint)
	elif style != "quiver":
		var anchor_shift := size * (pivot - Vector2(0.5, 0.55)) * (1.0 - settled)
		var render := transfer.translated_local(anchor_shift)
		if style == "screen" and holding:
			canvas.draw_set_transform_matrix(local)
			var foot: Vector2 = render * (size * Vector2(-0.12, 0.59))
			canvas.draw_line(foot, Vector2(foot.x - 3.0, 0.0), INK * tint, 2.8, true)
		_weapon_sprite(canvas, id, local * render.scaled_local(Vector2(1.0, _carry_turn(id, travel))),
			pivot, tint)
	_draw_prone_arm(canvas, p, near_palm, false, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	if holding and charging and style in ["kit", "quiver"]:
		WeaponArt.projectile(canvas, id, local * payload, local.basis_xform(direction), 0, false,
			0.78 * local.x.length())
	elif holding and charging and style == "screen":
		canvas.draw_circle(local * tip, 2.3 * local.x.length(), Color(WeaponArt.payload_color(id), 0.55), true, -1, true)


## MB-19 hand layer: far arm, armless torso, held item, near arm and fingers, then the frame's effect.
## The frame comes from the throw or shot strip (HandLayer.frame) by the charge or release time.
func _draw_hand_layer(canvas: CanvasItem, p: Dictionary, id: String, hand: Dictionary, entry: Dictionary,
		charging: bool, scale_factor: float, options: Dictionary) -> void:
	var world: Transform2D = p.profile_world
	var body: int = p.profile_look.body
	var tint: Color = p.tint
	var pose_name: String = entry.get("pose", "nam")
	if fit_probe != null:
		fit_probe.merge({"hand_layer": true, "hand_frame": entry.id, "style_b": true}, true)
	if not options.get("hide_shadow", false):
		_draw_shadow(canvas, p.contact, scale_factor, 0.0)
	HandLayer.draw_arm(canvas, world, body, entry.id, "xa", tint)
	HandLayer.draw_torso(canvas, world, body, tint, pose_name)
	var travel: float = entry.weapon_travel
	# A thrown brick does not come back to the hand: the jar on the back holds the next one.
	var stays: bool = hand.get("carry", "") == "stay"
	if travel >= 0.0 and (charging or not stays or travel >= 1.0):
		# pow_morph (Búa Minotaur): the hammer leaves the back as itself and turns into the Pow art in the fist.
		var pow_art: bool = _pow_held and (travel >= 1.0 or not hand.get("pow_morph", false))
		var held := HandLayer.held_art(id, hand, pow_art)
		if pose_name == "nua" and pow_art and hand.has("half_pow_grip"):
			var grip: Array = hand.half_pow_grip
			held.grip = Vector2(grip[0], grip[1])
		if pose_name == "quy" and HandLayer.is_wind_up(entry) and hand.has("kneel_wind_up_grip"):
			entry = entry.duplicate()
			entry.grip = hand.kneel_wind_up_grip
		# pow_assemble (Boomerang): the Pow's lobes fly in and lock round the fist once it reaches the hand.
		if pow_art and charging and hand.has("pow_assemble"):
			held.assemble = clampf((_charge_age - HandLayer.reach(hand.action)) / float(hand.pow_assemble), 0.0, 1.0)
		# A short thrown item (Lu Gạch) would vanish behind the head while winding up: it is raised
		# beside the cheek, drawn after the head (_draw_weapon_pose).
		# Sấm Sét Pow charge: gold rim round the staff (the tip glow turns gold too, WeaponArt.staff_charge).
		if id == "lightning" and charging and _pow_held and not hand.has("held"):
			held.outline = WeaponArt.STAFF_GLOW_POW.rim
			held.outline_width = 0.9
		var glow := {}
		if pow_art and charging and hand.has("pow_glow"):
			glow = {"color": Color(hand.pow_glow), "charge": clampf(float(options.get("charge", 0.0)), 0.0, 1.0),
				"age": _charge_age, "morph": _charge_age - HandLayer.reach(hand.action)}
		var over_head: bool = hand.get("kneel_over_head" if pose_name == "quy" else "over_head", false)
		if over_head and HandLayer.is_wind_up(entry):
			# The glow stays behind the head (it would tint the face); the item and the burst go over it.
			if not glow.is_empty():
				_draw_held_with_glow(canvas, world, held, hand, entry, travel, tint, glow, "glow")
			p.hand_over_head = [held, entry, travel, glow]
		else:
			_draw_held_with_glow(canvas, world, held, hand, entry, travel, tint, glow)
	HandLayer.draw_arm(canvas, world, body, entry.id, "gan", tint)
	if float(entry.travel) == 1.0 and HandLayer.has_fingers(entry.id):
		HandLayer.draw_arm(canvas, world, body, entry.id, "ngon", tint)
	var effect: String = entry.effect
	# Búa Minotaur's Pow release draws its purple slash in place of the white swing.
	var release := HandLayer.throw_release(body)
	var slash_offset := release - HandLayer.throw_release(-1)
	if not charging and _pow_held and hand.has("pow_slash") \
			and HandLayer.draw_pow_slash(canvas, world, hand.pow_slash, _fire, tint, slash_offset):
		effect = ""
	if effect.begins_with("flash") and hand.has("flash_point"):
		HandLayer.draw_effect(canvas, world, effect.replace("flash", "flash-pow") if _pow_held else effect,
			Vector2(hand.flash_point[0], hand.flash_point[1]), tint)
	elif effect == "halo" and _pow_held:
		HandLayer.draw_effect(canvas, world, "pow-halo", Vector2(entry.grip[0], entry.grip[1]), tint)
	elif effect.begins_with("swing"):
		HandLayer.draw_effect(canvas, world, effect, release, tint)


## The held item of the hand layer, with the Pow charge glow behind it and the morph burst over it
## when `glow` is set (Búa Minotaur). `part` draws only the glow ("glow") or only the item and burst ("item").
func _draw_held_with_glow(canvas: CanvasItem, world: Transform2D, held: Dictionary, hand: Dictionary,
		entry: Dictionary, travel: float, tint: Color, glow: Dictionary, part := "all") -> void:
	if glow.is_empty():
		HandLayer.draw_held(canvas, world, held, hand, entry, travel, tint)
		return
	var center := HandLayer.held_center(held, hand, entry, travel)
	var texture: Texture2D = held.texture
	var radius: float = maxf(texture.get_width(), texture.get_height()) * held.scale * 0.85
	if part != "item":
		HandLayer.draw_pow_glow(canvas, world, center, radius, glow.color * tint, glow.charge, glow.age)
	if part != "glow":
		HandLayer.draw_held(canvas, world, held, hand, entry, travel, tint)
		HandLayer.draw_pow_burst(canvas, world, center, radius, glow.color * tint, glow.morph)


func kneeling_throw() -> bool:
	if _hand().get("action") != "throw":
		return false
	var look := _profile_look()
	return StyleB.applies(look) and HandLayer.can_kneel(look.body)


## Fixed hold of the equipped weapon from its catalog "hold.hand" and "launch_point": tilt (degrees above
## the ground, right-facing), fist (battle units from the feet), grip (texture pixels), bounds and
## launch_point. Empty for weapons without a hand layer (thrown kits, quiver, screen).
func fixed_pose() -> Dictionary:
	var hold: Dictionary = Catalog.weapon(loadout).get("hold", {})
	var point: Array = hold.get("launch_point", [])
	var hand: Dictionary = hold.get("hand", {})
	if not _fly_hand().is_empty():
		hand = _fly_hand()
	if kneeling_throw():
		return _hand_pose(hand, HandLayer.throw_release(_profile_look().body), "nem_ngam_nua", 4.0)
	if not hand.is_empty() and not hand.has("held") and point.size() == 2:
		var frame_id := "nem_ngam" if hand.action == "throw" else "ban_ngam"
		return _hand_pose(hand, Vector2(point[0], point[1]), frame_id)
	return {}


## The fixed pose of a hand weapon at its aiming frame: bodies without a hand layer reach this fist with
## their separate arms, and the arena keeps the HUD clear of `bounds`.
func _hand_pose(hand: Dictionary, launch_point: Vector2, frame_id: String, swivel := 0.0) -> Dictionary:
	var art := HandLayer.held_art(_weapon_id(), hand, false)
	var fist := HandLayer.fist(frame_id)
	var angle := float(hand.angle) + swivel
	var place := Transform2D(deg_to_rad(angle), Vector2.ONE * art.scale, 0.0, fist)
	var size: Vector2 = art.texture.get_size()
	var area := Rect2(place * -art.grip, Vector2.ZERO)
	for corner: Vector2 in [Vector2(size.x, 0), size, Vector2(0, size.y)]:
		area = area.expand(place * (corner - art.grip))
	return {"frame": "hand", "tilt": -angle, "fist": fist, "grip": art.grip,
		"launch_point": launch_point, "bounds": area}


## Draws a weapon held in its fixed pose: the weapon travels from the back onto the fist, the B body
## frame already has the arm drawn in, and its fingers close over the grip. Bodies without that frame
## (atlas bodies, the plain rig) reach the fist with their separate arms.
func _draw_fixed_hold(canvas: CanvasItem, p: Dictionary, local: Transform2D, id: String,
		transfer: Transform2D, travel: float, front: Transform2D) -> void:
	var tint: Color = p.tint
	var settled := smoothstep(0.64, 1.0, travel)
	var size := _weapon_size(id)
	var fixed: Dictionary = p.fixed_pose
	var pivot: Vector2 = fixed.grip / Catalog.texture("weapon_" + id).get_size()
	var render := transfer.translated_local(size * (pivot - Vector2(0.5, 0.55)) * (1.0 - settled))
	var grip: Vector2 = fixed.fist
	if fit_probe != null:
		fit_probe.merge({"fixed": true, "grip": front.origin, "near_palm": grip,
			"style_b": p.get("style_b", false)}, true)
	if not WeaponArt.item(id).get("one_hand", false):
		var far_palm: Vector2 = p.far_palm.lerp(grip + front.x * 5.0, smoothstep(0.48, 0.84, travel))
		_draw_prone_arm(canvas, p, far_palm, true, tint.darkened(0.15))
	_weapon_sprite(canvas, id, local * render.scaled_local(Vector2(1.0, _carry_turn(id, travel))), pivot, tint)
	_draw_prone_arm(canvas, p, p.palm.lerp(grip, smoothstep(0.26, 0.52, travel)), false, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func _standard_art() -> String:
	var art := visible_art("weapon")
	return Catalog.DEMO_DEFAULT_WEAPON if art.is_empty() else art


func _weapon_size(id: String) -> Vector2:
	return WeaponArt.art_size(id) if WeaponArt.ITEMS.has(id) else Catalog.bounds(_standard_art()).size


func _weapon_sprite(canvas: CanvasItem, id: String, transform: Transform2D, pivot: Vector2, tint: Color) -> void:
	if WeaponArt.ITEMS.has(id):
		WeaponArt.sprite(canvas, id, transform, pivot, tint)
	else:
		var size := _weapon_size(id)
		canvas.draw_set_transform_matrix(transform)
		canvas.draw_texture_rect(Catalog.texture(_standard_art()), Rect2(-size * pivot, size), false, tint)
