extends SceneTree
## Real battle rig (no override) with the integrated Sấm Sét: same grid as the approved preview,
## a continuous draw strip, and a 1x battle-size row.
const BattleRig = preload("res://equipment/battle_avatar.gd")
const OUT := "/home/f1/Documents/dev/skyline-duel/captures/2026-12-04/vu-khi-gunny41/out/ba-mon/"
var GEAR := {"outfit": "outfit_male_pilot", "hat": "hat_aviator", "weapon": "weapon_" + OS.get_environment("WEAPON")}

class Sheet extends Node2D:
	var cells := []
	var ground := 420.0
	func _draw():
		draw_rect(Rect2(0, 0, 960, 540), Color("#b5ddf3"))
		draw_rect(Rect2(0, ground, 960, 540 - ground), Color("#92bc79"))
		for c in cells:
			c.rig.draw(self, c.feet, c.face, c.angle, c.scale, c.opts)
			draw_string(ThemeDB.fallback_font, c.feet + Vector2(-70, 14 + 12 * c.scale), c.label,
				HORIZONTAL_ALIGNMENT_CENTER, 140, 14, Color("#17284b"))

func _initialize():
	call_deferred("run")

func _rig(draw_steps: int, fire := false) -> BattleRig:
	var rig := BattleRig.new(GEAR, Color.WHITE)
	rig.time = 0.8
	for j in draw_steps:
		rig.advance_weapon(0.02, true)
	if fire:
		rig.play_fire(35.0)
	return rig

func _grid(sheet: Sheet) -> void:
	sheet.ground = 420.0
	var labels := ["DEO", "RUT", "NGAM", "BAN"]
	for i in 8:
		var col := i % 4
		var row := i / 4
		var steps: int = [0, 6, 30, 30][col]
		sheet.cells.append({"rig": _rig(steps, col == 3), "feet": Vector2(135 + col * 225, 185 + row * 235),
			"face": 1.0 if row == 0 else -1.0, "angle": 35.0, "scale": 2.0,
			"opts": {"charging": col == 1 or col == 2}, "label": labels[col]})

func _strip(sheet: Sheet) -> void:
	sheet.ground = 540.0
	# Continuous draw at 0.02 s steps, both directions, then a 1x battle-size row.
	for i in 8:
		var steps: int = i
		for row in 2:
			sheet.cells.append({"rig": _rig(steps), "feet": Vector2(70 + i * 118, 150 + row * 190),
				"face": 1.0 if row == 0 else -1.0, "angle": 35.0, "scale": 2.0,
				"opts": {"charging": steps > 0}, "label": "%.2fs" % (steps * 0.02)})
	var states := [["deo", 0, false], ["ngam", 30, false], ["ban", 30, true], ["deo", 0, false], ["ngam", 30, false], ["ban", 30, true]]
	for i in states.size():
		var s: Array = states[i]
		sheet.cells.append({"rig": _rig(s[1], s[2]), "feet": Vector2(120 + i * 150, 500),
			"face": 1.0 if i < 3 else -1.0, "angle": 50.0, "scale": 1.0,
			"opts": {"charging": s[1] > 0 and not s[2]}, "label": "1x " + s[0]})

func run():
	for kind in ["luoi", "dai-rut-muot"]:
		var sheet := Sheet.new()
		if kind == "luoi":
			_grid(sheet)
		else:
			_strip(sheet)
		root.add_child(sheet)
		for size in [Vector2i(960, 540), Vector2i(640, 360)]:
			root.size = size
			root.content_scale_size = Vector2i(960, 540)
			sheet.queue_redraw()
			for i in 4:
				await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUT + "%s-%s-%d.png" % [OS.get_environment("WEAPON"), kind, size.x])
		sheet.queue_free()
		await process_frame
	quit()
