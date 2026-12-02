extends Node2D
## Review sheet for the layered rig: every item on the shared body and every pose.
## Capture with tools/capture-avatar-sheet.sh.

const Catalog = preload("res://equipment/catalog.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const UI = preload("res://ui/duel_ui.gd")
const SIZE := Vector2(1600, 1125)
const CELL := Vector2(160, 225)
const SCALE := 2.4

var cells: Array[Dictionary] = []


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var base := Catalog.starter()
	for slot in ["hat", "hair", "glasses", "shirt", "weapon"]:
		for option: Dictionary in Catalog.options(slot):
			var outfit := base.duplicate()
			outfit[slot] = option.item_id
			if slot == "hair":
				outfit.erase("hat")
			cells.append({"label": option.name, "loadout": outfit, "options": {"charging": slot == "weapon"}})
	cells.append({"label": "Tóc buộc + Phi công", "loadout": _with(base, {"hair": "hair_ponytail", "hat": "hat_aviator"})})
	cells.append({"label": "Chỉ có tóc", "loadout": {"hair": "hair_bob"}})
	var guest := Catalog.starter(1)
	var poses := [
		["Đứng yên", {}, 0.0, ""],
		["Ngắm 70° + tích lực", {"aiming": true, "charging": true, "charge": 0.95, "angle": 70.0}, 0.0, ""],
		["Bắn (60 ms)", {"aiming": true}, 0.06, "fire"],
		["Trúng nhẹ (80 ms)", {}, 0.08, "hit"],
		["Trúng nặng (100 ms)", {}, 0.1, "heavy"],
		["Dùng đạo cụ", {}, 0.12, "item"],
		["Đóng băng", {"frozen": true}, 0.0, ""],
		["Máu thấp", {"low_health": true}, 0.0, ""],
		["Thắng", {"winner": true}, 0.4, ""],
		["Gục", {}, 0.6, "ko"],
		["Bay (giữa quãng)", {}, 0.35, "fly"],
		["Ngắm 0°", {"aiming": true, "angle": 0.0}, 0.0, ""],
		["Ngắm 90°", {"aiming": true, "angle": 90.0}, 0.0, ""],
	]
	for pose: Array in poses:
		cells.append({"label": pose[0], "loadout": guest, "options": pose[1], "time": pose[2], "event": pose[3]})
	for cell in cells:
		var rig := Rig.new(cell.loadout, UI.P1 if not cell.has("event") else UI.P2)
		cell["rig"] = rig
		var feet := _feet(cells.find(cell))
		match cell.get("event", ""):
			"fire": rig.play_fire(43.0)
			"hit": rig.play_hit(false, -1.0, 1.0)
			"heavy": rig.play_hit(true, -1.0, 1.0)
			"item": rig.play_item(Color("#ffd166"))
			"fly": rig.start_fly(feet + Vector2(-60, 0), feet + Vector2(60, 0))
		var alive: bool = cell.get("event", "") != "ko"
		var elapsed: float = cell.get("time", 0.0)
		var steps := maxi(1, roundi(elapsed / 0.01))
		for step in range(steps):
			rig.advance(elapsed / steps, alive)


func _feet(index: int) -> Vector2:
	var columns := int(SIZE.x / CELL.x)
	return Vector2((index % columns + 0.5) * CELL.x, (index / columns) * CELL.y + CELL.y - 34)


func _with(base: Dictionary, changes: Dictionary) -> Dictionary:
	var outfit := base.duplicate()
	outfit.merge(changes, true)
	return outfit


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#dfeee4"))
	for index in range(cells.size()):
		var cell: Dictionary = cells[index]
		var feet := _feet(index)
		draw_line(feet + Vector2(-60, 0), feet + Vector2(60, 0), Color("#abcabb"), 1.0)
		var options: Dictionary = cell.get("options", {})
		cell.rig.draw(self, feet, 1.0, options.get("angle", 43.0), SCALE, options)
		draw_string(ThemeDB.fallback_font, feet + Vector2(-74, 26), cell.label, HORIZONTAL_ALIGNMENT_CENTER,
			148, 12, Color("#173641"))
