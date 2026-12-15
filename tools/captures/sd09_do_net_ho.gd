extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): SD-09 map sharpness, gate B. On each image map, the holes of the
## SD-09 gate B check (round and Lu Gạch trapezoid) with P2 beside them, at 1080p, plus 3× crops.
## Prints the cut time per hole and the image/collision check of gate B SD-09: a 4 px column row is ground in the art
## when ≥ 2 of its field pixels are (art pixel at ART_SCALE, alpha > 100), compared with the rules.
## Run with tools/capture-script.sh res://tools/captures/sd09_do_net_ho.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")

const CROP := Vector2i(360, 240)
## Holes of the SD-09 gate B check (captures/2026-12-11/sd-09-map-goc/out/tich-hop/kiem.gd).
const HOLES := {
	Maps.Id.SKYTRAIN: [Vector4(719, 482, 25, 0), Vector4(624, 570, 17, 0), Vector4(761, 520, 28, 24),
		Vector4(1091, 610, 25, 0), Vector4(1122, 610, 25, 0)],
	Maps.Id.WIND_TEMPLE: [Vector4(800, 444, 25, 0), Vector4(792, 617, 17, 0), Vector4(779.19, 626.64, 25, 0),
		Vector4(877, 624, 25, 0), Vector4(892.1, 642.33, 39, 0), Vector4(1062, 540, 28, 24)],
}

var out_dir := ""
var arena


func _initialize() -> void:
	call_deferred("_run")


func _map(tag: String, map_id: int) -> void:
	arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.map_id = map_id
	arena.fair_mode = false
	arena.fighter_loadouts.append(Catalog.starter())
	arena.fighter_loadouts.append(Catalog.starter(1))
	root.add_child(arena)
	await process_frame
	var state = arena.match_state
	var art = null
	for node: String in arena.MAP_NODES:
		var candidate = arena.get_node(node)
		if candidate.has_method("cut") and candidate.map_id == map_id and candidate.is_visible_in_tree():
			art = candidate
	var times: Array[String] = []
	for hole: Vector4 in HOLES[map_id]:
		state._cut_platform(Vector2(hole.x, hole.y), hole.z, hole.w)
		var started := Time.get_ticks_usec()
		art.finish_cuts()
		times.append("%.1f ms" % ((Time.get_ticks_usec() - started) / 1000.0))
	print(tag, " cut times: ", ", ".join(times))
	print(tag, " column check: ", _report(art, state))
	art._soil.save_png("%s/%s-soil.png" % [out_dir, tag])
	var spot: Vector4 = HOLES[map_id][0]
	state.feet[1] = Vector2(spot.x + spot.z + 24.0, spot.y - 60.0)
	state._settle(1)
	state.active = 1
	arena._snap_camera()
	arena.queue_redraw()
	art.queue_redraw()
	for frame in range(4):
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png("%s/%s-ho-1080p.png" % [out_dir, tag])
	var index := 0
	for hole: Vector4 in HOLES[map_id]:
		var screen: Vector2 = arena.get_global_transform_with_canvas() * Vector2(hole.x, hole.y) * 2.0
		var origin := Vector2i(clampi(int(screen.x) - CROP.x / 2, 0, image.get_width() - CROP.x),
			clampi(int(screen.y) - CROP.y / 2, 0, image.get_height() - CROP.y))
		if screen.x > 0 and screen.x < image.get_width() and screen.y > 0 and screen.y < image.get_height():
			var crop := image.get_region(Rect2i(origin, CROP))
			crop.resize(CROP.x * 3, CROP.y * 3, Image.INTERPOLATE_NEAREST)
			crop.save_png("%s/%s-ho-%d-3x.png" % [out_dir, tag, index])
		index += 1
	arena.queue_free()
	await process_frame


func _report(art, state) -> Dictionary:
	var soil: Image = art._soil
	# Also runs on the 1× code (before) for a baseline: no ART_SCALE there.
	var scale: int = art.get("ART_SCALE") if art.get("ART_SCALE") != null else 1
	var hard: Image = art._image("nen-cung-2x" if scale > 1 else "nen-cung")
	var run := 0
	var cells := 0
	for y in 810:
		var streak := 0
		for column in range(0, 1440, 4):
			var solid := 0
			for x in range(column, column + 4):
				var ax := x * scale + scale / 2
				var ay := y * scale + scale / 2
				if soil.get_pixel(ax, ay).a8 > 100 or hard.get_pixel(ax, ay).a8 > 100:
					solid += 1
			var point := Vector2(column + 2, y + 0.5)
			var law: bool = state.terrain.any(func(shape) -> bool: return shape is Rect2 and shape.has_point(point))
			if (solid >= 2) != law:
				cells += 1
				streak += 1
				run = maxi(run, streak)
			else:
				streak = 0
	return {"run": run, "cells": cells}


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	DirAccess.make_dir_recursive_absolute(out_dir)
	Rig.reduced_motion = false
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(960, 540)
	root.size = Vector2i(1920, 1080)
	await process_frame
	for entry in [["a-doan-tau", Maps.Id.SKYTRAIN], ["b-den-gio", Maps.Id.WIND_TEMPLE]]:
		await _map(entry[0], entry[1])
	quit()
