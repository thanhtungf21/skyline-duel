extends SceneTree

## Capture scenario: cast-iron cannon (Lựu Đạn) volleys (+1, +2, x3, x3 with +ST) on Cầu Vồng and the
## weapon on several outfits (rest, aim 45/78, fire) in both directions.
## WEAPON=cannon|lightning|grenade picks the weapon (default grenade).
## Run with tools/capture-script.sh res://tools/captures/sd11_than_cong_kiem_tra.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")

const OUTFITS := [
	["Phi cong nam", {"outfit": "outfit_male_pilot", "hat": "hat_aviator"}],
	["Thuyen truong", {"outfit": "outfit_male_captain", "hat": "piece_outfit_male_captain_hat", "glasses": "glasses_round"}],
	["Trinh sat", {"outfit": "outfit_male_scout", "hat": "piece_outfit_male_courier_hat", "glasses": "glasses_lam"}],
	["Tho may", {"outfit": "outfit_male_mechanic"}],
	["Nhan Gia Gio", {"outfit": "outfit_male_wind_ninja"}],
	["Phi cong nu", {"outfit": "outfit_female_pilot"}],
	["Mac dinh (shirt)", {}],
]
const POSES := ["nghi", "ngam-45", "ngam-78", "giat"]

var out_dir := ""
var weapon := "grenade"
var arena


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(1920, 1080)), Color("#9fd3f0"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			draw_line(feet + Vector2(-90, 0), feet + Vector2(90, 0), Color("#3b5c74"), 2.0)
			cell.rig.draw(self, feet, cell.facing, cell.angle, 2.0, cell.options)
			draw_string(ThemeDB.fallback_font, feet + Vector2(-90, 14), cell.label,
				HORIZONTAL_ALIGNMENT_LEFT, 220, 10, Color("#122436"))


func _initialize() -> void:
	call_deferred("_run")


func _save(name: String) -> void:
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		arena.queue_redraw()
		for frame in range(3):
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s-%d.png" % [out_dir, name, size.x])
	root.size = Vector2i(960, 540)


func _open() -> void:
	arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.map_id = 2
	arena.fair_mode = false
	for seat in 2:
		var l := Catalog.starter(seat)
		l.weapon = "weapon_" + weapon
		arena.fighter_loadouts.append(l)
	root.add_child(arena)
	await process_frame
	arena.match_state.wind = 0.0
	arena.match_state.active = 0
	arena._snap_camera()


func _steps(count: int) -> void:
	arena.set_physics_process(true)
	for step in range(count):
		await physics_frame
	arena.set_physics_process(false)


func _volley(name: String, items: Array) -> void:
	await _open()
	for item in items:
		arena._toggle_item(item)
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.5
	await _steps(30)
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	await _steps(8)
	await _save(name + "-nha")
	await _steps(20)
	await _save(name + "-bay")
	if Rules.Item.PLUS_ONE in items or Rules.Item.PLUS_TWO in items:
		await _steps(60)
		await _save(name + "-bay-sau")
	arena.queue_free()
	await process_frame


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	if OS.get_environment("WEAPON") != "":
		weapon = OS.get_environment("WEAPON")
	root.size = Vector2i(960, 540)
	await _volley("a-cong1", [Rules.Item.PLUS_ONE])
	await _volley("b-cong2", [Rules.Item.PLUS_TWO])
	await _volley("c-x3", [Rules.Item.TRIPLE])
	await _volley("d-x3-st", [Rules.Item.TRIPLE, Rules.Item.DAMAGE_30])
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(sheet)
	for facing in [1.0, -1.0]:
		for page in range(2):
			sheet.cells.clear()
			for row in range(4):
				var index := page * 4 + row
				if index >= OUTFITS.size():
					break
				var gear: Dictionary = OUTFITS[index][1].duplicate()
				gear.weapon = "weapon_" + weapon
				for col in range(POSES.size()):
					var rig: BattleRig = BattleRig.new(gear, Color.WHITE)
					var options := {}
					var angle := 45.0
					match POSES[col]:
						"ngam-45", "ngam-78", "giat":
							angle = 78.0 if POSES[col] == "ngam-78" else 45.0
							options = {"charging": true}
							rig.advance_weapon(1.0, true)
							if POSES[col] == "giat":
								options = {}
								rig.play_fire(45.0)
								rig.advance_ground(0.05, true, 0.0)
					sheet.cells.append({"rig": rig, "feet": Vector2(100 + col * 235, 100 + row * 125),
						"angle": angle, "facing": facing, "options": options,
						"label": "%s · %s" % [OUTFITS[index][0], POSES[col]]})
			sheet.queue_redraw()
			for i in 3:
				await process_frame
			await RenderingServer.frame_post_draw
			var path := "%s/e-bo-do-%s-%d.png" % [out_dir, "phai" if facing > 0.0 else "trai", page + 1]
			root.get_texture().get_image().save_png(path)
			print("Saved ", path)
	quit()
