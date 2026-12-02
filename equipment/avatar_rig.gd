extends RefCounted

const Catalog = preload("res://equipment/catalog.gd")
const INK := Color("#182338")
const SKIN := Color("#f3bf97")


## Shared canvas rig. The arena places it between its shield and ice layers.
static func draw_avatar(canvas: CanvasItem, feet: Vector2, accent: Color, loadout: Dictionary,
		facing := 1.0, angle := 27.0, scale_factor := 1.0, motion := Vector2.ZERO,
		alive := true, muzzle_offset := Vector2(22, -37), hit := 0.0) -> void:
	var draw_scale := Vector2(facing, 1.0) * scale_factor
	var ground := feet + Vector2(0, -1)
	canvas.draw_set_transform(ground, 0.0, Vector2(1.0, 0.20) * scale_factor)
	canvas.draw_circle(Vector2.ZERO, 13.0, INK, true, -1.0, true)
	canvas.draw_circle(Vector2.ZERO, 10.5, accent, true, -1.0, true)

	var tilt := facing * (-0.82 if not alive else -0.18 * hit)
	canvas.draw_set_transform(feet, tilt, draw_scale)
	var tint := Color("#9d948a") if not alive else Color.WHITE.lerp(Color("#ff9d80"), hit)
	var face_offset := Vector2(-4, motion.x - 2.0)
	_draw_part(canvas, "base_body", Vector2.ZERO, tint)
	_draw_part(canvas, Catalog.visible_art(loadout, "shirt"), Vector2.ZERO, tint)
	_draw_part(canvas, "base_head", face_offset, tint)
	_draw_part(canvas, Catalog.visible_art(loadout, "hair"), face_offset, tint)
	_draw_part(canvas, Catalog.visible_art(loadout, "glasses"), face_offset, tint)
	_draw_part(canvas, Catalog.visible_art(loadout, "hat"), face_offset, tint)
	if alive:
		var radians := -deg_to_rad(angle)
		var direction := Vector2.from_angle(radians)
		var weapon := Catalog.visible_art(loadout, "weapon")
		var weapon_bounds := Catalog.bounds(weapon)
		var muzzle := muzzle_offset - direction * motion.y
		var grip := muzzle + Vector2(weapon_bounds.position.x * 0.65, 4).rotated(radians)
		var shoulder := (Vector2(1, -17) + face_offset).rotated(tilt * facing)
		canvas.draw_set_transform(feet, 0.0, draw_scale)
		canvas.draw_line(shoulder, grip, INK, 7.0, true)
		canvas.draw_line(shoulder, grip, accent.darkened(0.45), 4.8, true)
		canvas.draw_set_transform(feet + muzzle * draw_scale, radians * facing, draw_scale)
		_draw_part(canvas, weapon, Vector2.ZERO, tint)
		canvas.draw_set_transform(feet, 0.0, draw_scale)
		canvas.draw_circle(grip, 3.8, INK, true, -1.0, true)
		canvas.draw_circle(grip, 2.7, SKIN.lerp(tint, hit * 0.25), true, -1.0, true)
	canvas.draw_set_transform(Vector2.ZERO)


static func _draw_part(canvas: CanvasItem, part: String, offset: Vector2, tint: Color) -> void:
	if part.is_empty():
		return
	var bounds := Catalog.bounds(part)
	bounds.position += offset
	canvas.draw_texture_rect(Catalog.texture(part), bounds, false, tint)
