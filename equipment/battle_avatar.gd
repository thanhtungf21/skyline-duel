extends "res://equipment/avatar_rig.gd"

const SIDE_ART = preload("res://art/equipment/outfit_male_pilot_battle.png")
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

static func draw_sprite(canvas: CanvasItem, id: String, xform: Transform2D, width: float,
		pivot: Vector2, tint := Color.WHITE) -> void:
	var art := Catalog.texture("weapon_" + id)
	var size := art.get_size() * (width / maxf(art.get_width(), art.get_height()))
	canvas.draw_set_transform_matrix(xform)
	canvas.draw_texture_rect(art, Rect2(-size * pivot, size), false, tint)


func draw(canvas: CanvasItem, feet: Vector2, facing := 1.0, angle := REST_ANGLE,
		scale_factor := 1.0, options := {}) -> void:
	var p := pose(feet, facing, angle, scale_factor, options)
	var world: Transform2D = p.world
	var motion: Transform2D = p.root
	var battle_options := options.duplicate()
	var tint: Color = p.tint
	var armed: bool = not p.weapon_art.is_empty()
	var charging: bool = armed and options.get("charging", false)
	var drawn := smoothstep(0.0, 0.11, float(options.get("charge", 0.0))) if charging else float(armed)
	var crawling: bool = not armed and alive and _walk > 0.15 and not options.get("frozen", false)
	var frame := 3 if drawn >= 0.5 else (1 + int(fposmod(_walk_phase, TAU) > PI) if crawling else 0)
	var spec := Catalog.weapon(loadout)
	var weapon_id: String = spec.get("combat", {}).get("id", "")
	var use_base := weapon_id.is_empty()
	var item := visible_art("weapon")
	if item.is_empty():
		item = "weapon_standard"
	var mount_style: String = spec.get("mount", "long")
	var shoulder: Vector2 = BACK[mini(frame, 2)]
	var pack_center: Vector2 = WAIST[mini(frame, 2)] if mount_style == "pouch" else shoulder
	var pack_angle := float(spec.get("tilt", -0.55)) + (0.36 if crawling else 0.0)
	if mount_style == "long":
		pack_center += Vector2(-2, -1)
	var pack := Transform2D(pack_angle, pack_center)
	var muzzle: Vector2 = options.get("muzzle", Vector2(31, -17))
	var tilt := -deg_to_rad(angle if charging else _fire_angle) if mount_style == "long" else -0.10
	var held := Transform2D(tilt, muzzle if mount_style == "long" else muzzle + Vector2(-4, 6))
	var carry_width := float(spec.get("carry_size", 26))
	var released: bool = not charging and _fire < FIRE_KICK + FIRE_RETURN and not use_base and weapon_id not in ["cannon", "lightning"]
	var pilot := visible_art("outfit") == "outfit_male_pilot"
	var color := Color("#e3e3d9") * tint
	if not pilot:
		battle_options.battle_pose = 2 if drawn >= 0.5 else int(crawling)
		battle_options.hide_held_weapon = not use_base or drawn < 0.5
		p = pose(feet, facing, angle, scale_factor, battle_options)
		var torso: Transform2D = p.body
		var neck: Vector2 = p.neck
		var back_point := neck * (0.53 if mount_style == "pouch" else 0.72) - Vector2(7, 0)
		pack = Transform2D(torso.get_rotation() * 0.44 + pack_angle, torso * back_point)
		motion = Transform2D.IDENTITY
		if drawn >= 0.5:
			# Use the actual arm joint for handheld items on layered outfits.
			var arm: Transform2D = p.arm
			if mount_style != "long":
				held.origin = arm * p.hand + Vector2(3, 0)
	else:
		_draw_shadow(canvas, feet, p.drawn_feet, facing, scale_factor, p.lift)
	if drawn < 0.5 and alive:
		if use_base:
			var grip := pack.origin
			var slant := pack.get_rotation()
			var base_pack := motion * Transform2D(slant, Vector2.ONE * 0.67, 0.0, grip)
			base_pack.origin -= base_pack.basis_xform(Catalog.anchor(item, "grip"))
			_draw_layer(canvas, world * base_pack, item, "main", color)
		else:
			var draw_pack := pack.interpolate_with(held, drawn)
			draw_sprite(canvas, weapon_id, world * motion * draw_pack, carry_width, Vector2(0.52, 0.57), color)
	if pilot:
		var rect: Rect2 = REGIONS[frame]
		var origin: Vector2 = ANCHORS[frame] - rect.position
		canvas.draw_set_transform_matrix(world * motion)
		canvas.draw_texture_rect_region(SIDE_ART, Rect2(-origin * SIDE_SCALE, rect.size * SIDE_SCALE), rect, tint)
		if drawn < 0.5 and alive:
			_draw_harness(canvas, frame, mount_style, tint)
	else:
		super.draw(canvas, feet, facing, angle, scale_factor, battle_options)
		if drawn < 0.5 and alive:
			var torso: Transform2D = p.body
			var neck: Vector2 = p.neck
			canvas.draw_set_transform_matrix(world * torso)
			if mount_style == "pouch":
				_draw_pouch_clip(canvas, neck * 0.47 - Vector2(6, 0), tint)
			else:
				var buckle := neck * 0.58 + Vector2(3, 0)
				var strap := PackedVector2Array([neck * 0.8 - Vector2(5, 0), buckle, neck * 0.33 + Vector2(8, 0)])
				_draw_strap(canvas, strap, tint)
	if drawn >= 0.5:
		if use_base and pilot:
			_draw_layer(canvas, world * p.weapon, item, "main", Color.WHITE)
		elif not use_base and not released:
			var reach := pack.interpolate_with(held, drawn)
			var pivot := Vector2(0.93, 0.48) if mount_style == "long" else Vector2(0.50, 0.53)
			draw_sprite(canvas, weapon_id, world * motion * reach, carry_width * (1.0 if mount_style == "long" else 0.83), pivot)
	if pilot:
		_draw_item_glow(canvas, p.drawn_feet, scale_factor)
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
