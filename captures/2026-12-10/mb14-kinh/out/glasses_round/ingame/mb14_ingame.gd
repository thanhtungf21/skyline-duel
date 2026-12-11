extends SceneTree

## SD-11 MB-14 Cổng B: Kính Tròn vẽ lại trên đầu B, chụp trên bản sao dự án đã vá StyleB.
## Ra: mb14-ingame-chi-tiet.png (1920×1080), mb14-ingame-trang-thai-960.png và -640.png
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Rig = preload("res://equipment/avatar_rig.gd")

var out_dir := ""


class Sheet extends Node2D:
	var size := Vector2(1920, 1080)
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#9fd3f0"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			if cell.get("ground", false):
				draw_line(feet + Vector2(-60, 0) * cell.scale, feet + Vector2(60, 0) * cell.scale, Color("#3b5c74"), 1.0)
			cell.rig.draw(self, feet, cell.facing, cell.angle, cell.scale, cell.options)
			draw_string(ThemeDB.fallback_font, feet + Vector2(-cell.width / 2.0, cell.label_y), cell.label,
				HORIZONTAL_ALIGNMENT_CENTER, cell.width, cell.font, Color("#122436"))


func _initialize() -> void:
	call_deferred("_run")


func _gear(extra: Dictionary) -> Dictionary:
	var gear := {"shirt": "shirt_pilot", "pants": "piece_outfit_male_pilot_pants",
		"boots": "piece_outfit_male_pilot_boots", "hat": "", "hair": "hair_short", "glasses": "glasses_round",
		"weapon": "weapon_cannon"}
	gear.merge(extra, true)
	return gear


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(sheet)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS

	var rows := [
		[["Nhìn phải", {}, "", 1.0], ["Nhìn trái", {}, "", -1.0], ["Chớp", {}, "blink", 1.0],
			["Buồn", {}, "sad", 1.0], ["Khóc", {}, "cry", 1.0]],
		[["Phi công", {"hat": "hat_aviator"}, "", 1.0], ["Thuyền trưởng", {"hat": "hat_captain", "hair": "hair_swept"}, "", 1.0],
			["Bưu tá", {"hat": "piece_outfit_male_courier_hat"}, "", 1.0], ["Mào Tù Trưởng", {"hat": "hat_chieftain"}, "", 1.0],
			["Mũ Mây", {"hat": "hat_cloud_cap"}, "", 1.0]],
		[["Nữ · thường", {"frame": "female", "hair": ""}, "", 1.0], ["Nữ · chớp", {"frame": "female", "hair": ""}, "blink", 1.0],
			["Nữ · buồn", {"frame": "female", "hair": ""}, "sad", 1.0], ["Nữ · khóc", {"frame": "female", "hair": ""}, "cry", 1.0],
			["Nữ · Phi công", {"frame": "female", "hair": "", "hat": "hat_aviator"}, "", 1.0]],
	]
	for r in range(rows.size()):
		for c in range(rows[r].size()):
			var spec: Array = rows[r][c]
			sheet.cells.append(_side(_gear(spec[1]), spec[2], spec[3], Vector2(150 + c * 290, 300 + r * 340), 3.2, spec[0], 14, 270))
	var fronts := [["Túi · nam", {}], ["Túi · nữ", {"frame": "female", "hair": ""}], ["Phi công", {"hat": "hat_aviator"}]]
	for i in range(3):
		sheet.cells.append(_front(_gear(fronts[i][1]), Vector2(1680, 330 + i * 345), 5.5, fronts[i][0], 14))
	await _shoot(Vector2i(1920, 1080), Vector2i(1920, 1080), sheet, "mb14-ingame-chi-tiet.png")

	sheet.size = Vector2(960, 540)
	sheet.cells.clear()
	var states := [["Nằm chờ", "idle", 1.0], ["Bò A", "crawl", 1.0], ["Bò B", "crawl_b", 1.0],
		["Chớp", "blink", 1.0], ["Trúng đòn", "hit", 1.0], ["Ngắm Pháo →", "aim", 1.0], ["Ngắm Pháo ←", "aim", -1.0]]
	for i in range(states.size()):
		sheet.cells.append(_state(_gear({}), states[i], Vector2(70 + i * 136, 70), 1.0, true))
		sheet.cells.append(_state(_gear({"frame": "female", "hair": ""}), states[i], Vector2(70 + i * 136, 150), 1.0, false))
	for i in range(5):
		var st: Array = states[[0, 2, 3, 4, 5][i]]
		sheet.cells.append(_state(_gear({}), st, Vector2(110 + i * 180, 300), 2.0, true))
	var hats := ["hat_aviator", "hat_captain", "hat_chieftain", "hat_cloud_cap"]
	for i in range(hats.size()):
		sheet.cells.append(_state(_gear({"hat": hats[i]}), ["", "idle", 1.0], Vector2(70 + i * 136, 440), 1.0, false))
	sheet.cells.append(_front(_gear({}), Vector2(700, 525), 1.4, "Chính diện · HUD", 8))
	sheet.cells.append(_front(_gear({"frame": "female", "hair": ""}), Vector2(800, 525), 1.4, "", 8))
	sheet.cells.append(_front(_gear({}), Vector2(880, 525), 0.7, "", 8))
	await _shoot(Vector2i(960, 540), Vector2i(960, 540), sheet, "mb14-ingame-trang-thai-960.png")
	await _shoot(Vector2i(640, 360), Vector2i(960, 540), sheet, "mb14-ingame-trang-thai-640.png")
	quit()


func _side(gear: Dictionary, face: String, facing: float, feet: Vector2, scale: float, label: String, font: int, width: float) -> Dictionary:
	var rig := BattleRig.new(gear, Color.WHITE)
	var options := {}
	rig.time = 0.8
	match face:
		"blink":
			var t := 0.0
			while not rig.is_blinking(Color.WHITE) and t < 12.0:
				t += 0.01
				rig.time = t
		"cry":
			rig.play_hit(true, -1.0, facing)
			for step in range(3):
				rig.advance_ground(0.01, true, 0.0)
		"sad":
			options.face_override = "sad"
	return {"rig": rig, "feet": feet, "facing": facing, "angle": 45.0, "scale": scale, "options": options,
		"label": label, "label_y": 14.0 + scale * 4.0, "width": width, "font": font}


func _state(gear: Dictionary, spec: Array, feet: Vector2, scale: float, labelled: bool) -> Dictionary:
	var rig := BattleRig.new(gear, Color.WHITE)
	var options := {}
	var angle := 45.0
	rig.time = 0.8
	match spec[1]:
		"crawl":
			for step in range(12):
				rig.advance_ground(0.03, true, 2.5)
		"crawl_b":
			for step in range(22):
				rig.advance_ground(0.03, true, 2.5)
		"blink":
			var t := 0.0
			while not rig.is_blinking(Color.WHITE) and t < 12.0:
				t += 0.01
				rig.time = t
		"hit":
			rig.play_hit(true, -1.0, 1.0)
			for step in range(3):
				rig.advance_ground(0.01, true, 0.0)
		"aim":
			for step in range(30):
				rig.advance_weapon(0.02, true)
			options.charging = true
			angle = 35.0
	return {"rig": rig, "feet": feet, "facing": spec[2], "angle": angle, "scale": scale, "options": options,
		"label": spec[0] if labelled else "", "label_y": 11.0, "width": 130.0, "font": 8, "ground": true}


func _front(gear: Dictionary, feet: Vector2, scale: float, label: String, font: int) -> Dictionary:
	return {"rig": Rig.new(gear, Color.WHITE), "feet": feet, "facing": 1.0, "angle": 26.0, "scale": scale,
		"options": {"front": true, "hide_shadow": true}, "label": label, "label_y": 16.0, "width": 240.0, "font": font}


func _shoot(window: Vector2i, canvas: Vector2i, sheet: Sheet, name: String) -> void:
	root.content_scale_size = canvas
	root.size = window
	sheet.queue_redraw()
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	var path := out_dir.path_join(name)
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)
