extends SceneTree

## Capture scenario for Set Nhẫn Giả Gió (docs/design/set-nhan-gia-gio.md) on the real battle and
## portrait rigs: battle states, every weapon carried and aimed both ways, and the Pilot Set for
## comparison.
## Run: tools/capture-script.sh res://tools/captures/sd11_nhan_gia_gio_b.gd [output-dir]
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
const KIT := {"outfit": "outfit_male_wind_ninja"}
const PILOT := {"outfit": "outfit_male_pilot"}
const WEAPONS := ["weapon_cannon", "weapon_grenade", "weapon_lightning", "weapon_standard",
	"weapon_brick", "weapon_clay", "weapon_coil", "weapon_dart", "weapon_fruit", "weapon_brass",
	"weapon_silver", "weapon_tv", "weapon_medicine", "weapon_arsenal"]

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []
	var size := Vector2(960, 540)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#9fd3f0"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			if not cell.front:
				draw_line(feet + Vector2(-60, 0) * cell.scale, feet + Vector2(60, 0) * cell.scale,
					Color("#3b5c74"), 1.0)
			cell.rig.draw(self, feet, cell.facing, cell.angle, cell.scale, cell.options)
			draw_string(ThemeDB.fallback_font, feet + Vector2(-70, 11), cell.label,
				HORIZONTAL_ALIGNMENT_CENTER, 140, 8, Color("#122436"))


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	for sheet_name in ["doi-chieu", "tran", "vu-khi"]:
		var sheet := Sheet.new()
		sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		root.add_child(sheet)
		match sheet_name:
			"doi-chieu":
				_weapon_sheet(sheet, PILOT)
			"tran":
				_battle_sheet(sheet)
			_:
				_weapon_sheet(sheet, KIT)
		for size in SIZES:
			root.size = size
			sheet.queue_redraw()
			for frame in range(4):
				await process_frame
			await RenderingServer.frame_post_draw
			var path := "%s/nhan-gia-gio-b-%s-%d.png" % [out_dir, sheet_name, size.x]
			root.get_texture().get_image().save_png(path)
			print("Saved ", path)
		sheet.queue_free()
		await process_frame
	quit()


## Battle size row, then 2× detail rows, then front portraits next to the Pilot.
func _battle_sheet(sheet: Sheet) -> void:
	var states := [["Nằm chờ", "idle", 1.0], ["Bò", "crawl", 1.0], ["Chớp mắt", "blink", 1.0],
		["Trúng đòn", "hit", 1.0], ["Thấp máu", "low", 1.0], ["Ngắm Pháo · phải", "aim", 1.0],
		["Ngắm Pháo · trái", "aim", -1.0]]
	var cannon := KIT.merged({"weapon": "weapon_cannon"})
	for index in range(states.size()):
		sheet.cells.append(_cell(states[index][0], cannon, states[index][1], Vector2(70 + index * 136, 70),
			1.0, states[index][2]))
	for index in range(6):
		var spec: Array = states[[0, 1, 2, 3, 5, 6][index]]
		sheet.cells.append(_cell(spec[0], cannon, spec[1], Vector2(90 + index * 156, 230), 2.0, spec[2]))
	sheet.cells.append(_cell("Bò · khung B", cannon, "crawl_b", Vector2(110, 360), 2.0, 1.0))
	sheet.cells.append({"rig": _portrait(cannon), "feet": Vector2(620, 525), "angle": 26.0, "scale": 1.4,
		"facing": 1.0, "options": {"front": true, "hide_shadow": true}, "front": true,
		"label": "Chính diện"})
	sheet.cells.append({"rig": _portrait(cannon), "feet": Vector2(260, 525), "angle": 26.0, "scale": 0.7,
		"facing": 1.0, "options": {"front": true, "hide_shadow": true}, "front": true,
		"label": "Chính diện · nhỏ"})


## Every weapon: carried on the back while waiting (scarf must not hide it) and aimed, both ways.
func _weapon_sheet(sheet: Sheet, kit: Dictionary) -> void:
	for index in range(WEAPONS.size()):
		var gear := kit.merged({"weapon": WEAPONS[index]})
		var column := index % 7
		var row := index / 7
		var name: String = WEAPONS[index].trim_prefix("weapon_")
		sheet.cells.append(_cell("%s · đeo" % name, gear, "idle", Vector2(70 + column * 136, 90 + row * 250),
			1.6, 1.0))
		sheet.cells.append(_cell("%s · ngắm" % name, gear, "aim",
			Vector2(70 + column * 136, 200 + row * 250), 1.6, -1.0 if row == 1 else 1.0))


func _cell(label: String, gear: Dictionary, state: String, feet: Vector2, scale: float,
		facing: float) -> Dictionary:
	var rig: RefCounted = load("res://equipment/battle_avatar.gd").new(gear, Color.WHITE)
	var options := {}
	var angle := 45.0
	rig.time = 0.8
	match state:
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
		"low":
			options.low_health = true
		"aim":
			for step in range(30):
				rig.advance_weapon(0.02, true)
			options.charging = true
			angle = 35.0
	return {"rig": rig, "feet": feet, "scale": scale, "options": options, "angle": angle,
		"label": label, "front": false, "facing": facing}


func _portrait(gear: Dictionary) -> RefCounted:
	return load("res://equipment/avatar_rig.gd").new(gear, Color.WHITE)
