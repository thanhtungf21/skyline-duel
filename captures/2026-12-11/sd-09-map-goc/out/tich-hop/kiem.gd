extends SceneTree
## SD-09 tích hợp: kiểm hai sân ảnh bằng luật và lớp vẽ thật (battle/image_map_art.gd).
## Điểm đứng nằm trên đất, nền cứng không khoét được, sáu hố của cổng B cộng hố Lu Gạch trên bậc đền,
## rồi so alpha ảnh đất (> 100, ít nhất 2 px mỗi ô 4 px) với các Rect2 của luật ở tâm từng hàng.
## Chạy: godot --headless --path . --script res://captures/2026-12-11/sd-09-map-goc/out/tich-hop/kiem.gd

const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const Art = preload("res://battle/image_map_art.gd")
const HOLES := {
	Maps.Id.SKYTRAIN: [Vector4(719, 482, 25, 0), Vector4(624, 570, 17, 0), Vector4(761, 520, 28, 24),
		Vector4(1091, 610, 25, 0), Vector4(1122, 610, 25, 0)],
	Maps.Id.WIND_TEMPLE: [Vector4(800, 444, 25, 0), Vector4(792, 617, 17, 0), Vector4(779.19, 626.64, 25, 0),
		Vector4(877, 624, 25, 0), Vector4(892.1, 642.33, 39, 0), Vector4(1062, 540, 28, 24)],
}

var failures := 0


var started := false


func _process(_delta: float) -> bool:
	if started:
		return false
	started = true
	for map_id: Maps.Id in HOLES:
		_check_map(map_id)
	print("KIEM: %s" % ("PASS" if failures == 0 else "FAIL %d" % failures))
	quit(1 if failures else 0)
	return false


func _check(ok: bool, what: String) -> void:
	print(("  ok  " if ok else "  LỖI ") + what)
	if not ok:
		failures += 1


func _check_map(map_id: Maps.Id) -> void:
	print("Sân %d" % map_id)
	var rules := Rules.new(1, map_id, false, true)
	for seat in 2:
		var spawn := Maps.spawn(map_id, seat)
		_check(is_equal_approx(rules._ground_below(spawn.x, spawn.y - 40.0), spawn.y),
			"ghế %d đứng trên đất tại %s" % [seat + 1, spawn])
	var dead := Maps.indestructible(map_id)
	_check(not dead.is_empty(), "có %d Rect2 bất hoại" % dead.size())
	var art: Art = Art.new()
	art.map_id = map_id
	get_root().add_child(art)
	art.match_state = rules
	var hard := art._image("nen-cung")
	var before := _report(art, hard, rules)
	for hole: Vector4 in HOLES[map_id]:
		rules._cut_platform(Vector2(hole.x, hole.y), hole.z, hole.w)
	var started_at := Time.get_ticks_usec()
	art._sync_craters()
	print("    khoét ảnh: %.2f ms mỗi hố" % ((Time.get_ticks_usec() - started_at) / 1000.0 / HOLES[map_id].size()))
	_check(art._cut_count == rules.craters.size() and rules.craters.size() == HOLES[map_id].size(),
		"%d hố, ảnh đã khoét theo luật" % rules.craters.size())
	_check(dead.all(func(shape: Rect2) -> bool: return shape in rules.terrain), "nền cứng còn nguyên sau khoét")
	var after := _report(art, hard, rules)
	print("    lệch trước: %s · sau: %s" % [before, after])
	_check(after.run <= 1, "dải lệch liền lớn nhất ≤ 1 cột 4 px")
	var pieces := art._pieces.size()
	_check(pieces < 80, "%d mảnh vẽ đất" % pieces)
	art.queue_free()


## Same measure as gate B: a pixel row of a 4 px column is ground when at least two of its pixels have alpha > 100,
## compared with the rules at the row's centre. Columns with any mismatch, longest run on one row, mismatched cells.
func _report(art: Art, hard: Image, rules: Rules) -> Dictionary:
	var soil: Image = art._soil if art._soil != null else art._image("dat")
	var columns := {}
	var run := 0
	var cells := 0
	for y in 810:
		var streak := 0
		for column in range(0, 1440, 4):
			var solid := 0
			for x in range(column, column + 4):
				if soil.get_pixel(x, y).a8 > 100 or hard.get_pixel(x, y).a8 > 100:
					solid += 1
			var point := Vector2(column + 2, y + 0.5)
			var law := rules.terrain.any(func(shape: Rect2) -> bool: return shape.has_point(point))
			if (solid >= 2) != law:
				cells += 1
				columns[column] = true
				streak += 1
				run = maxi(run, streak)
			else:
				streak = 0
	return {"columns": columns.size(), "run": run, "cells": cells}
