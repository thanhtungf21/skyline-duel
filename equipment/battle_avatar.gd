extends "res://equipment/avatar_rig.gd"

const WeaponArt = preload("res://equipment/battle_weapon_art.gd")
const BAY_PLANE = preload("res://art/items/teleport_plane.png")
const BAY_PLANE_REGION := Rect2(154, 52, 1548, 720)
const STRAP_SHADOW := Color("#26282e")
const STRAP_LEATHER := Color("#b18554")
const STRAP_BRASS := Color("#ffce80")
const DRAW_TIME := 0.20
const ACTION_HOLD := 0.10
const ACTION_RETURN := 0.20
# Seconds for draw, release and return.
const MOTION := {
	"cannon": Vector3(0.23, 0.13, 0.25),
	"grenade": Vector3(0.28, 0.12, 0.16),
	"lightning": Vector3(0.18, 0.09, 0.18),
}
const CRAWL_STRIDE := 62.0
const LOW_BREATH_RATE := 0.5
const LOW_BREATH_DEPTH := 1.5
# The authored side atlas breathes by stretching the body up from the ground line.
const PROFILE_BREATH_LIFT := 0.015
const PROFILE_BREATH_HEAD := 0.2
var _crawl_distance := 0.0

var _draw_time := 0.0
var _charge_age := 0.0
var bay_equipped := false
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


func _weapon_id() -> String:
	if bay_equipped:
		return "grenade"
	return Catalog.weapon(loadout).get("combat", {}).get("id", "standard")


func _timing(id: String) -> Vector3:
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
	var resting: bool = (alive and not reduced_motion and not options.get("frozen", false)
		and not is_flying() and not options.get("charging", false) and not firing
		and _draw_time <= 0.0)
	ground.prone_breath = prone_breath(time + phase, options.get("low_health", false), _walk) if resting else 0.0
	return ground


## Breath while lying, from -1.5 to 1.5. Low health breathes twice as fast and deeper;
## crawling fades it out.
static func prone_breath(t: float, low_health: bool, walk: float) -> float:
	var period := BREATH_PERIOD * (LOW_BREATH_RATE if low_health else 1.0)
	var depth := LOW_BREATH_DEPTH if low_health else 1.0
	return sin(t * TAU / period) * depth * (1.0 - clampf(walk, 0.0, 1.0))


func _draw_pouch_clip(canvas: CanvasItem, point: Vector2, tint: Color) -> void:
	canvas.draw_line(point - Vector2(2, 4), point + Vector2(1, 1), STRAP_SHADOW * tint, 2.8, true)
	canvas.draw_line(point - Vector2(2, 4), point + Vector2(1, 1), STRAP_LEATHER * tint, 1.55, true)
	canvas.draw_rect(Rect2(point, Vector2(2.2, 1.7)), STRAP_BRASS * tint)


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
	var action := travel >= 0.26 or (style == "hip" and fired)
	var pose_options := _ground_options(options)
	pose_options.external_weapon = true
	pose_options.hide_battle_arm = action
	var p := pose(feet, facing, angle, scale_factor, pose_options)
	var tint: Color = p.tint
	var local: Transform2D = p.world
	var look := _profile_look()
	if not look.is_empty():
		p.profile_look = look
		# The side atlas has no bones: breath and the hit slide reach it through the body's world transform.
		# A drawn weapon keeps the plain transform so the separate arms stay on the hands.
		var breath: float = pose_options.get("prone_breath", 0.0)
		var lying: Transform2D = Transform2D.IDENTITY if action else p.root
		p.profile_world = local * lying * Transform2D(0.0, Vector2(1.0, 1.0 + PROFILE_BREATH_LIFT * breath),
			0.0, Vector2.ZERO)
		p.profile_head = p.profile_world.translated_local(Vector2(0.0, -PROFILE_BREATH_HEAD * breath))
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
	var mount := _mount(p, style)
	var mount_default := mount
	var item := WeaponArt.item(id)
	if item.has("mount_turn"):
		mount = Transform2D(item.mount_turn, mount.origin + item.get("mount_shift", Vector2.ZERO))
	var cast_angle := -deg_to_rad(_fire_angle if fired or volley_pending else angle)
	var muzzle: Vector2 = options.get("muzzle", Vector2(31, -17))
	# The body follows the ground. Aim and release still use the field's horizontal.
	var mirror := Vector2(facing, 1.0)
	var aim := Vector2.from_angle(cast_angle) * mirror
	var inverse := local.affine_inverse()
	var direction := inverse.basis_xform(aim).normalized()
	var tip := inverse * (visual_feet(feet) + muzzle * mirror * scale_factor)
	var kick := sin(clampf(_fire / timing.y, 0.0, 1.0) * PI) * 2.4 if fired else 0.0
	if id == "cannon":
		kick *= 1.15 if reduced_motion else 2.9
	elif id == "lightning":
		kick *= 0.35
	var front := _front_hold(id, style, tip - direction * kick, direction)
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

	if alive and (not action or style == "quiver"):
		var carrier := mount if style in ["hip", "quiver"] else transfer
		# A slung weapon rides with the side atlas body when breath or a hit moves it.
		_draw_carried(canvas, id, p.get("profile_world", local), carrier, style, tint, travel)
	if look.is_empty():
		super.draw(canvas, feet, facing, angle, scale_factor, pose_options)
	elif not action:
		_draw_profile_body(canvas, p, scale_factor, false, options)
	if alive and look.is_empty():
		_draw_attachment(canvas, p, style)
	if alive and action:
		if not look.is_empty():
			_draw_profile_body(canvas, p, scale_factor, true, options)
		if style == "hip":
			_draw_hand_throw(canvas, p, id, mount, travel, tip, direction, fired, volley_pending)
		else:
			_draw_action(canvas, p, local, id, style, transfer, travel, front, tip, direction,
				charging, fired)
			if id == "lightning" and charging and travel >= 0.86:
				WeaponArt.staff_charge(canvas, local * tip, aim, options.get("charge", 0.0),
					_charge_age, reduced_motion)
	if not look.is_empty():
		var tilt: float = (-0.035 if fired else 0.0) - float(p.hit) * PRONE_HEAD_JOLT
		if p.get("style_b", false):
			StyleB.draw_head(canvas, ProfileArt.battle_space(p.profile_head), look, tint, tilt,
				_style_b_face(p, options))
		else:
			ProfileArt.draw_head(canvas, ProfileArt.battle_space(p.profile_head), look, tint, tilt,
				p.expression == "hurt")
		_draw_item_glow(canvas, p.drawn_feet, scale_factor)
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


## Style B face frame: crying on a hit, eyes shut when knocked out, sad at low health, else blinking.
func _style_b_face(p: Dictionary, options: Dictionary) -> String:
	if p.expression == "hurt":
		return "cry"
	if p.expression == "ko":
		return "blink"
	if options.get("low_health", false):
		return "sad"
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
		"hip":
			point += Vector2(-6.0, 2.0)
			rotation = 0.08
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
		"hip", "quiver":
			return Transform2D(0.0, tip - direction * (12.0 if style == "hip" else 6.0))
		_:
			return Transform2D(0.0, Vector2(tip.x - (5.0 if id == "brick" else 3.5), 0.0))


func _draw_carried(canvas: CanvasItem, id: String, local: Transform2D, mount: Transform2D,
		style: String, tint: Color, travel := 0.0) -> void:
	var slung := (local * mount).scaled_local(Vector2(1.0, _carry_turn(id, travel)))
	_weapon_sprite(canvas, id, slung, Vector2(0.5, 0.55), tint)
	if WeaponArt.ITEMS.get(id, {}).get("carry_strap", false):
		_draw_strap(canvas, PackedVector2Array([Vector2(-1, -4), Vector2(0, 0), Vector2(1, 4)]), tint)
		return
	if style == "hip":
		_draw_pouch_clip(canvas, Vector2(2, -6), tint)
		return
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
	if style == "hip":
		_draw_pouch_clip(canvas, neck * 0.47 - Vector2(6, 0), p.tint)
	else:
		_draw_strap(canvas, PackedVector2Array([neck * 0.76 - Vector2(4, 0),
			neck * 0.55 + Vector2(2, 0), neck * 0.37 + Vector2(6, 0)]), p.tint)


func _draw_hand_throw(canvas: CanvasItem, p: Dictionary, id: String, mount: Transform2D,
		travel: float, tip: Vector2, direction: Vector2, fired: bool, next_shot: bool) -> void:
	var local: Transform2D = p.world
	var rest: Vector2 = p.palm
	var shoulder: Vector2 = p.body * p.shoulder
	var windup := shoulder + Vector2(-12.0, -6.0 if reduced_motion else -9.0)
	var ready := tip
	var pickup := smoothstep(0.26, 0.52, travel)
	var draw_back := smoothstep(0.52, 0.74, travel)
	var aim := smoothstep(0.74, 1.0, travel)
	var palm := rest.lerp(mount.origin, pickup).lerp(windup, draw_back).lerp(ready, aim)
	if fired:
		palm = _throw_recovery(tip, direction, ready if next_shot else rest)
	_draw_prone_arm(canvas, p, p.far_palm, true, p.tint.darkened(0.15))
	if not fired:
		# One visible grenade, carried at the hip until the throwing hand reaches it.
		var held := mount.origin if draw_back == 0.0 else palm
		_weapon_sprite(canvas, id, local * Transform2D(lerpf(mount.get_rotation(), -0.35, draw_back), held),
			Vector2(0.5, 0.55), p.tint)
	_draw_prone_arm(canvas, p, palm, false, p.tint)


func _throw_recovery(tip: Vector2, direction: Vector2, rest: Vector2) -> Vector2:
	var timing: Vector3 = MOTION.grenade
	# Flight has already started at tip. Only the empty hand follows through.
	var follow := tip + direction * (1.5 if reduced_motion else 4.0)
	if _fire < timing.y:
		return tip.lerp(follow, 1.0 - pow(1.0 - _fire / timing.y, 2.0))
	var progress := smoothstep(timing.y, timing.y + timing.z, _fire)
	var low := follow.lerp(rest, 0.5) + Vector2(0.0, 4.0)
	return follow.lerp(low, progress).lerp(low.lerp(rest, progress), progress)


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
			pivot = Vector2(0.93, 0.48)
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


func _standard_art() -> String:
	var art := visible_art("weapon")
	return "weapon_standard" if art.is_empty() else art


func _weapon_size(id: String) -> Vector2:
	return WeaponArt.art_size(id) if WeaponArt.ITEMS.has(id) else Catalog.bounds(_standard_art()).size


func _weapon_sprite(canvas: CanvasItem, id: String, transform: Transform2D, pivot: Vector2, tint: Color) -> void:
	if bay_equipped:
		canvas.draw_set_transform_matrix(transform)
		canvas.draw_texture_rect_region(BAY_PLANE, Rect2(-8, -13, 32, 18), BAY_PLANE_REGION, tint)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	if WeaponArt.ITEMS.has(id):
		WeaponArt.sprite(canvas, id, transform, pivot, tint)
	else:
		var size := _weapon_size(id)
		canvas.draw_set_transform_matrix(transform)
		canvas.draw_texture_rect(Catalog.texture(_standard_art()), Rect2(-size * pivot, size), false, tint)
