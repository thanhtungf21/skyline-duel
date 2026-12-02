extends "res://equipment/avatar_rig.gd"

const SIDE_ART = preload("res://art/equipment/outfit_male_pilot_battle.png")
const WeaponArt = preload("res://equipment/battle_weapon_art.gd")
const REGIONS := [Rect2(57, 106, 280, 479), Rect2(379, 255, 513, 332), Rect2(948, 266, 582, 322), Rect2(1588, 267, 525, 319)]
const ANCHORS := [Vector2(200, 579), Vector2(618, 579), Vector2(1195, 579), Vector2(1847, 579)]
const BACK := [Vector2(-8, -21), Vector2(-3, -11), Vector2(-5, -10)]
const WAIST := [Vector2(-9, -15), Vector2(-10, -10), Vector2(-12, -10)]
static var straps := [
	PackedVector2Array([Vector2(-7, -23), Vector2(-5, -20), Vector2(3, -13)]),
	PackedVector2Array([Vector2(-6, -17), Vector2(-5, -14), Vector2(-1, -9)]),
	PackedVector2Array([Vector2(-10, -15), Vector2(-9, -12), Vector2(-5, -8)]),
]
const SIDE_SCALE := 0.104
const STRAP_SHADOW := Color("#26282e")
const STRAP_LEATHER := Color("#b18554")
const STRAP_BRASS := Color("#ffce80")
const DRAW_TIME := 0.17
const ACTION_HOLD := 0.10
const ACTION_RETURN := 0.20
const PILOT_PRONE_BODY := [
	Vector2(1588, 267), Vector2(2113, 267), Vector2(2113, 478), Vector2(2048, 478),
	Vector2(1980, 489), Vector2(1945, 504), Vector2(1920, 529), Vector2(1920, 586), Vector2(1588, 586)]
const PILOT_LOW_BODY := [
	Vector2(948, 266), Vector2(1530, 266), Vector2(1530, 473), Vector2(1456, 473),
	Vector2(1440, 487), Vector2(1370, 500), Vector2(1324, 506), Vector2(1303, 523),
	Vector2(1283, 557), Vector2(1283, 588), Vector2(948, 588)]

var _draw_time := 0.0


func advance_weapon(delta: float, charging: bool) -> void:
	_draw_time = move_toward(_draw_time, DRAW_TIME if charging else 0.0, delta)


func draw(canvas: CanvasItem, feet: Vector2, facing := 1.0, angle := REST_ANGLE,
		scale_factor := 1.0, options := {}) -> void:
	var id: String = Catalog.weapon(loadout).get("combat", {}).get("id", "")
	if WeaponArt.ITEMS.has(id):
		_draw_approved_weapon(canvas, feet, facing, angle, scale_factor, options, id)
		return

	# The original skins share the standard training tube and its equipped grip.
	var p := pose(feet, facing, angle, scale_factor, options)
	var armed: bool = not p.weapon_art.is_empty()
	var crawling: bool = not armed and alive and _walk > 0.15 and not options.get("frozen", false)
	var frame := 3 if armed else (1 + int(fposmod(_walk_phase, TAU) > PI) if crawling else 0)
	var pilot := Catalog.matches_outfit(loadout, "outfit_male_pilot")
	var battle_options := options.duplicate()
	if not pilot:
		battle_options.battle_pose = 2 if armed else int(crawling)
		p = pose(feet, facing, angle, scale_factor, battle_options)
	var world: Transform2D = p.world
	var local: Transform2D = world * p.root if pilot else world
	var tint: Color = p.tint
	var item := visible_art("weapon")
	if item.is_empty():
		item = "weapon_standard"
	if not armed and alive:
		var point: Vector2 = BACK[frame] - Vector2(2, 1) if pilot else p.body * (p.neck * 0.72 - Vector2(7, 0))
		var slant := -0.19 if crawling else -0.55
		var pack := Transform2D(slant, Vector2.ONE * 0.67, 0.0, point)
		pack.origin -= pack.basis_xform(Catalog.anchor(item, "grip"))
		_draw_layer(canvas, local * pack, item, "main", Color("#e3e3d9") * tint)
	if pilot:
		_draw_shadow(canvas, feet, p.drawn_feet, facing, scale_factor, p.lift)
		_draw_pilot_frame(canvas, local, frame, tint)
		if armed:
			_draw_layer(canvas, world * p.weapon, item, "main", Color.WHITE)
		_draw_item_glow(canvas, p.drawn_feet, scale_factor)
	else:
		super.draw(canvas, feet, facing, angle, scale_factor, battle_options)
	if not armed and alive:
		_draw_attachment(canvas, p, local, pilot, frame, "barrel", tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_harness(canvas: CanvasItem, frame: int, style: String, tint: Color) -> void:
	if style == "pouch":
		_draw_pouch_clip(canvas, WAIST[frame] + Vector2(3, 1), tint)
		return
	_draw_strap(canvas, straps[frame], tint)


func _draw_pouch_clip(canvas: CanvasItem, point: Vector2, tint: Color) -> void:
	canvas.draw_line(point - Vector2(2, 4), point + Vector2(1, 1), STRAP_SHADOW * tint, 2.8, true)
	canvas.draw_line(point - Vector2(2, 4), point + Vector2(1, 1), STRAP_LEATHER * tint, 1.55, true)
	canvas.draw_rect(Rect2(point, Vector2(2.2, 1.7)), STRAP_BRASS * tint)


func _draw_strap(canvas: CanvasItem, strap: PackedVector2Array, tint: Color) -> void:
	canvas.draw_polyline(strap, STRAP_SHADOW * tint, 3.0, true)
	canvas.draw_polyline(strap, STRAP_LEATHER * tint, 1.5, true)
	canvas.draw_rect(Rect2(strap[1] + Vector2(-1, -1), Vector2(2.5, 2.3)), STRAP_BRASS * tint)


func _draw_approved_weapon(canvas: CanvasItem, feet: Vector2, facing: float, angle: float,
		scale_factor: float, options: Dictionary, id: String) -> void:
	var pilot := Catalog.matches_outfit(loadout, "outfit_male_pilot")
	var can_attack: bool = alive and not options.get("frozen", false) and not is_flying() and not options.get("finished", false)
	var charging: bool = can_attack and options.get("charging", false)
	var fired := can_attack and not charging and _fire < ACTION_HOLD + ACTION_RETURN
	var travel := 0.0
	if fired:
		travel = 1.0 - smoothstep(ACTION_HOLD, ACTION_HOLD + ACTION_RETURN, _fire)
	elif can_attack:
		travel = smoothstep(0.0, DRAW_TIME, _draw_time)
	var crawl := can_attack and travel < 0.01 and _walk > 0.15
	var action := travel >= 0.38
	var style: String = WeaponArt.ITEMS[id].style
	var low_kneel := style == "hip" or style == "screen"
	var crawl_frame := 1 + int(fposmod(_walk_phase, TAU) > PI)
	var frame := 3 if action else (crawl_frame if crawl else 0)
	var pose_options := options.duplicate()
	pose_options.battle_pose = (3 if low_kneel else 2) if action else int(crawl)
	pose_options.hide_held_weapon = true
	pose_options.hide_battle_arm = action
	var p := pose(feet, facing, angle, scale_factor, pose_options)
	var tint: Color = p.tint
	var world: Transform2D = p.world
	var basis: Transform2D = p.root if pilot else Transform2D.IDENTITY
	var local := world * basis
	var mount := _mount(p, pilot, crawl, style)
	var cast_angle := -deg_to_rad(_fire_angle if fired else angle)
	var direction := Vector2.from_angle(cast_angle)
	var muzzle: Vector2 = options.get("muzzle", Vector2(31, -17))
	# The tip and open hand meet the actual simulation origin at release.
	var tip := basis.affine_inverse() * muzzle
	var kick := sin(clampf(_fire / ACTION_HOLD, 0.0, 1.0) * PI) * 2.4 if fired else 0.0
	var front := _front_hold(id, style, tip - direction * kick, direction)
	var side := Transform2D(mount.get_rotation() * 0.25, Vector2(mount.origin.x + 6.0, -8.0))
	var transfer := mount.interpolate_with(side, minf(travel * 2.0, 1.0))
	if travel >= 0.5:
		transfer = side.interpolate_with(front, smoothstep(0.5, 1.0, travel))

	if alive and (travel < 0.26 or style == "quiver"):
		var carrier := transfer
		if style == "quiver":
			carrier = _mount(p, pilot, true, style, true) if action else mount
		_draw_carried(canvas, id, local, carrier, style, tint)
	if pilot:
		_draw_shadow(canvas, feet, p.drawn_feet, facing, scale_factor, p.lift)
		if action:
			_draw_pilot_action(canvas, local, tint, low_kneel)
		else:
			_draw_pilot_frame(canvas, local, frame, tint)
	else:
		super.draw(canvas, feet, facing, angle, scale_factor, pose_options)
	if alive and travel < 0.55:
		_draw_attachment(canvas, p, local, pilot, mini(frame, 2), style, tint)

	if alive and travel >= 0.26:
		_draw_action(canvas, p, local, id, style, transfer, travel, front, tip, direction,
			charging, fired, action, pilot)
	if pilot:
		_draw_item_glow(canvas, p.drawn_feet, scale_factor)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func _mount(p: Dictionary, pilot: bool, crawl: bool, style: String, prone := false) -> Transform2D:
	var point := Vector2(-12.0, -17.3) if not crawl else Vector2(-10.5, -17.0)
	var rotation := -0.17 if crawl else -0.08
	match style:
		"hip":
			point += Vector2(-1.5, 6.0)
			rotation = 0.10
		"barrel", "staff":
			point += Vector2(-2.0, -1.0)
			rotation = -0.29 if crawl else -0.91
		"quiver":
			rotation = 2.71 if crawl else 2.10
	if not pilot:
		var torso: Transform2D = p.body
		var neck: Vector2 = p.neck
		var anchor := Vector2(-10, neck.y * (0.45 if style == "hip" else 0.67))
		point = torso * anchor + (Vector2(-7, 2) if crawl else Vector2(-5, -2))
	elif prone:
		point += Vector2(-1.0, 5.0)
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
		style: String, tint: Color) -> void:
	WeaponArt.sprite(canvas, id, local * mount, Vector2(0.5, 0.55), tint)
	if style == "hip":
		_draw_pouch_clip(canvas, Vector2(2, -6), tint)
		return
	var span := WeaponArt.art_size(id) * 0.42
	if style == "quiver":
		var casing := Rect2(1.0, -span.y * 0.8, span.x + 0.3, span.y * 1.7)
		canvas.draw_rect(casing.grow(0.5), STRAP_SHADOW * tint)
		canvas.draw_rect(casing, Color("#886445") * tint)
		canvas.draw_rect(casing.grow(-0.55), STRAP_LEATHER * tint, false, 0.75)
	if style == "barrel" or style == "staff" or style == "quiver":
		for x: float in [-span.x * 0.43, span.x * 0.50]:
			_draw_strap(canvas, PackedVector2Array([Vector2(x - 0.8, -span.y),
				Vector2(x, -span.y * 0.16), Vector2(x + 1.6, span.y)]), tint)
	else:
		_draw_strap(canvas, PackedVector2Array([Vector2(-span.x, 1.5),
			Vector2(-span.x * 0.20, 2.5), Vector2(span.x, 3.0)]), tint)
		if style == "screen":
			_draw_strap(canvas, PackedVector2Array([Vector2(-span.x, -span.y),
				Vector2(0, 0), Vector2(span.x, span.y)]), tint)


func _draw_attachment(canvas: CanvasItem, p: Dictionary, local: Transform2D, pilot: bool,
		frame: int, style: String, tint: Color) -> void:
	if pilot:
		canvas.draw_set_transform_matrix(local)
		_draw_harness(canvas, frame, "pouch" if style == "hip" else style, tint)
	else:
		canvas.draw_set_transform_matrix(p.world * p.body)
		var neck: Vector2 = p.neck
		if style == "hip":
			_draw_pouch_clip(canvas, neck * 0.47 - Vector2(6, 0), tint)
		else:
			_draw_strap(canvas, PackedVector2Array([neck * 0.8 - Vector2(5, 0),
				neck * 0.58 + Vector2(3, 0), neck * 0.33 + Vector2(8, 0)]), tint)


func _draw_pilot_action(canvas: CanvasItem, local: Transform2D, tint: Color, low_kneel: bool) -> void:
	canvas.draw_set_transform_matrix(local)
	var vertices := PackedVector2Array()
	var uv := PackedVector2Array()
	var anchor: Vector2 = ANCHORS[2 if low_kneel else 3]
	for pixel: Vector2 in (PILOT_LOW_BODY if low_kneel else PILOT_PRONE_BODY):
		vertices.append((pixel - anchor) * SIDE_SCALE)
		uv.append(pixel / SIDE_ART.get_size())
	canvas.draw_polygon(vertices, PackedColorArray([tint]), uv, SIDE_ART)


func _draw_pilot_frame(canvas: CanvasItem, local: Transform2D, frame: int, tint: Color) -> void:
	var rect: Rect2 = REGIONS[frame]
	var origin: Vector2 = ANCHORS[frame] - rect.position
	canvas.draw_set_transform_matrix(local)
	canvas.draw_texture_rect_region(SIDE_ART, Rect2(-origin * SIDE_SCALE, rect.size * SIDE_SCALE), rect, tint)


func _draw_action(canvas: CanvasItem, p: Dictionary, local: Transform2D, id: String, style: String,
		transfer: Transform2D, travel: float, front: Transform2D, tip: Vector2, direction: Vector2,
		charging: bool, fired: bool, action: bool, pilot: bool) -> void:
	var tint: Color = p.tint
	var settled := smoothstep(0.64, 1.0, travel)
	var holding := travel >= 0.75
	var size := WeaponArt.art_size(id)
	var grip := transfer * (size * Vector2(-0.32, 0.22))
	var support := transfer * (size * Vector2(0.31, 0.20))
	var pivot := Vector2(0.5, 0.55)
	var released := fired and _fire < ACTION_HOLD
	var payload := tip - direction * 4.0
	var shoulder: Vector2 = Vector2(6.4, -7.8) if pilot else p.body * p.shoulder
	if pilot and (style == "hip" or style == "screen"):
		shoulder += Vector2(2.0, -1.6)

	match style:
		"barrel", "staff":
			pivot = Vector2(0.93, 0.48)
			var hand := Vector2(-0.64, 0.24) if style == "barrel" else Vector2(-0.68, 0.07)
			grip = grip.lerp(front * (size * hand), settled)
			support = support.lerp(front * (size * Vector2(-0.43, 0.20)), settled)
		"screen":
			pivot = Vector2(0.69, 0.32)
			grip = grip.lerp(front * (size * Vector2(-0.19, -0.24)), settled)
			support = support.lerp(front * (size * Vector2(-0.49, 0.49)), settled)
		"hip", "quiver":
			grip = grip.lerp(shoulder + (Vector2(-10.5, -3) if style == "hip" else Vector2(18, 0)), settled)
			support = support.lerp(Vector2(19.0, -3.0), settled)
			payload = grip + (Vector2(0, -3.2) if style == "hip" else Vector2(2.8, -1.6))
		_:
			pivot = Vector2(0.5, 1.0)
			grip = grip.lerp(tip - direction * 6.0 + Vector2(-3, 4), settled)
			support = support.lerp(front.origin + Vector2(-size.x * 0.45, -4.5), settled)
			payload = grip + Vector2(1.8, -4.1)
	if released and style in ["hip", "quiver", "kit"]:
		grip = tip - direction * minf(_fire * 25.0, 2.0)
	var jacket := visible_art("shirt")
	if p.frame.is_empty() and not p.outfit.is_empty():
		jacket = p.outfit
	var sleeve := Color("#275366") if pilot else Catalog.color(jacket, "joint_color")
	if sleeve.a == 0.0:
		sleeve = Color("#426782")
	if action:
		canvas.draw_set_transform_matrix(local)
		_draw_sleeve(canvas, shoulder + Vector2(4.5, -1.4), support, sleeve.darkened(0.17), tint)
		_draw_sleeve(canvas, shoulder, grip, sleeve, tint)
	if style == "kit" and holding:
		WeaponArt.opened_kit(canvas, id, local * transfer, tint)
	elif style != "quiver" and (style != "hip" or not holding):
		var anchor_shift := size * (pivot - Vector2(0.5, 0.55)) * (1.0 - settled)
		var render := transfer.translated_local(anchor_shift)
		if style == "screen" and holding:
			canvas.draw_set_transform_matrix(local)
			var foot: Vector2 = render * (size * Vector2(-0.12, 0.59))
			canvas.draw_line(foot, Vector2(foot.x - 3.0, 0.0), INK * tint, 2.8, true)
		WeaponArt.sprite(canvas, id, local * render, pivot, tint)
	if action:
		canvas.draw_set_transform_matrix(local)
		_draw_palm(canvas, support, shoulder + Vector2(4.5, -1.4), tint, style in ["hip", "quiver"])
		_draw_palm(canvas, grip, shoulder, tint, released and style in ["hip", "quiver", "kit"])
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	if holding and charging and style in ["kit", "quiver", "hip"]:
		WeaponArt.projectile(canvas, id, local * payload, local.basis_xform(direction), 0, false,
			0.78 * local.x.length())
	elif holding and charging and style in ["staff", "screen"]:
		canvas.draw_circle(local * tip, 2.3 * local.x.length(), Color(WeaponArt.payload_color(id), 0.55), true, -1, true)


func _draw_sleeve(canvas: CanvasItem, shoulder: Vector2, palm: Vector2, color: Color, tint: Color) -> void:
	var end := palm.lerp(shoulder, 0.19)
	var elbow := shoulder.lerp(end, 0.43) + Vector2(-1.8, 4.4)
	elbow.y = minf(-3.4, elbow.y)
	var line := PackedVector2Array([shoulder, elbow, end])
	canvas.draw_polyline(line, INK * tint, 6.8, true)
	canvas.draw_circle(elbow, 3.4, INK * tint, true, -1, true)
	canvas.draw_polyline(line, color * tint, 4.9, true)
	canvas.draw_circle(elbow, 2.45, color * tint, true, -1, true)
	canvas.draw_line(shoulder + Vector2(0, -1), elbow + Vector2(0, -1), color.lightened(0.18) * tint, 1.2, true)
	canvas.draw_line(end.lerp(elbow, 0.31), end, INK * tint, 5.6, true)
	canvas.draw_line(end.lerp(elbow, 0.31), end, Color("#e9c89e") * tint, 4.0, true)


func _draw_palm(canvas: CanvasItem, point: Vector2, shoulder: Vector2, tint: Color, open: bool) -> void:
	var direction := shoulder.direction_to(point)
	var normal := direction.orthogonal()
	var reach := 2.2 if open else 1.1
	var edge := PackedVector2Array([
		point - direction * 2.5 - normal * 1.8, point - normal * 2.9,
		point + direction * reach - normal * 2.35, point + direction * (reach + 0.7) - normal * 0.65,
		point + direction * reach + normal * 1.6, point + direction * 0.1 + normal * 2.4,
		point - direction * 2.6 + normal * 1.8, point - direction * 2.5 - normal * 1.8])
	canvas.draw_colored_polygon(edge, Color("#f7bf92") * tint)
	canvas.draw_polyline(edge, INK * tint, 0.85, true)
	canvas.draw_line(point - direction * 0.4 - normal * 1.4,
		point + direction * 1.1 - normal * 0.7, Color("#c68c68") * tint, 0.68, true)
