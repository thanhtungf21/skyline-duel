extends RefCounted

const Rules = preload("res://battle/match_rules.gd")
const OUTLINE := Color("#182338")
const FACE := Color("#f3bf97")


# All poses share a foot anchor. Mirroring also turns the launcher toward the other player.
static func draw_fighter(canvas: CanvasItem, feet: Vector2, facing: float, accent: Color,
		angle: float, motion: Vector2, alive: bool, scale_factor := 1.0) -> void:
	var tint := accent if alive else accent.darkened(0.52)
	var local_scale := Vector2(facing, 1) * scale_factor
	canvas.draw_set_transform(feet, 0, local_scale)
	canvas.draw_line(Vector2(-14, 0), Vector2(14, 0), Color("#0b1325", 0.7), 4, true)

	if not alive:
		canvas.draw_set_transform(feet, facing * -0.18, local_scale)
	var bob := motion.x
	var recoil := motion.y
	var uniform := tint.darkened(0.51)
	var helmet := tint.darkened(0.30)
	_stroke(canvas, Vector2(-7, -13), Vector2(-9, -4), uniform, 8)
	_stroke(canvas, Vector2(5, -12), Vector2(8, -4), uniform, 8)
	_stroke(canvas, Vector2(-11, -3), Vector2(-5, -3), tint.lightened(0.18), 4)
	_stroke(canvas, Vector2(7, -3), Vector2(13, -3), tint.lightened(0.18), 4)
	_stroke(canvas, Vector2(-11, -22 + bob), Vector2(-19, -19 + bob), tint, 5)
	_disc(canvas, Vector2(-2, -15 + bob), 11, uniform)
	_stroke(canvas, Vector2(-9, -22 + bob), Vector2(5, -22 + bob), tint, 5)

	var head := Vector2(-3, -31 + bob)
	_disc(canvas, head + Vector2(-1, -2), 15, helmet)
	_disc(canvas, head + Vector2(3, 2), 12, FACE if alive else FACE.darkened(0.35))
	_stroke(canvas, head + Vector2(-14, -3), head + Vector2(11, -5), helmet, 5)
	_disc(canvas, head + Vector2(-10, 0), 6, tint)
	canvas.draw_circle(head + Vector2(-10, 0), 2.5, OUTLINE, true, -1, true)
	_stroke(canvas, head + Vector2(4, 0), head + Vector2(12, -1), OUTLINE, 5)
	canvas.draw_line(head + Vector2(5, -1), head + Vector2(10, -2), tint.lightened(0.35), 2, true)
	canvas.draw_arc(head - Vector2(1, 1), 13, -2.82, -1.35, 12, tint.lightened(0.32), 2, true)
	if alive:
		var muzzle := Rules.MUZZLE_OFFSET
		var aim := Vector2.from_angle(-deg_to_rad(angle))
		var tip := muzzle - aim * (1 + recoil)
		var grip := tip - aim * 19
		_stroke(canvas, grip, tip, Color("#52687c"), 8)
		_stroke(canvas, tip - aim * 4, tip, tint.lightened(0.15), 8)
		_stroke(canvas, Vector2(1, -17 + bob), grip, uniform, 6)
		_disc(canvas, grip, 3.5, FACE)
	canvas.draw_set_transform(Vector2.ZERO)


static func _stroke(canvas: CanvasItem, start: Vector2, end: Vector2, fill: Color, width: float) -> void:
	canvas.draw_line(start, end, OUTLINE, width + 2, true)
	canvas.draw_circle(start, width * 0.5 + 1, OUTLINE, true, -1, true)
	canvas.draw_circle(end, width * 0.5 + 1, OUTLINE, true, -1, true)
	canvas.draw_line(start, end, fill, width, true)
	canvas.draw_circle(start, width * 0.5, fill, true, -1, true)
	canvas.draw_circle(end, width * 0.5, fill, true, -1, true)


static func _disc(canvas: CanvasItem, center: Vector2, radius: float, fill: Color) -> void:
	canvas.draw_circle(center, radius + 1.5, OUTLINE, true, -1, true)
	canvas.draw_circle(center, radius, fill, true, -1, true)
