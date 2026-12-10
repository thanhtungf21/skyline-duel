extends SceneTree

## Capture scenario (docs/workflow/screenshots.md) for SD-11 MB-6: the female head B (face F2, default
## hair T1) beside the male head, both on the shared Pilot body B: the battle rig with and without
## hats and glasses, idle, blinking and crying; the Bag of a female profile; a Bến Mây match.
## Run: tools/capture-script.sh res://tools/captures/sd11_dau_nu_b.gd <out_dir>
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Profile = preload("res://equipment/profile.gd")
const Catalog = preload("res://equipment/catalog.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
const CELL := Vector2(160, 135)
const SCALE := 2.0
# Label, extra slots over the Pilot kit.
const HEADS := [
	["Không mũ", {}],
	["Phi công + Kính Tròn", {"hat": "piece_outfit_male_pilot_hat", "glasses": "glasses_round"}],
	["Mũ NY", {"hat": "hat_cloud_cap"}],
]
# Label, hit event, seconds since it, idle time.
const STATES := [["thường", false, 0.0, 0.2], ["nháy mắt", false, 0.0, 2.45], ["khóc", true, 0.8, 0.0]]

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(960, 540)), Color("#9fd3f0"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			draw_line(feet + Vector2(-60, 0), feet + Vector2(60, 0), Color("#3b5c74"), 1.0)
			cell.rig.draw(self, feet, 1.0, 45.0, SCALE, {})
			draw_string(ThemeDB.fallback_font, feet + Vector2(-80, 14), cell.label,
				HORIZONTAL_ALIGNMENT_CENTER, 160, 10, Color("#122436"))


func _initialize() -> void:
	call_deferred("_run")


func _loadout(frame: String, extra: Dictionary) -> Dictionary:
	var gear := Catalog.clothing_parts("shirt_pilot").merged(extra)
	gear.weapon = "weapon_cannon"
	gear.frame = frame
	if frame == "male":
		gear.hair = "hair_short"
	return gear


func _save(name: String) -> void:
	for size in SIZES:
		root.size = size
		for i in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(sheet)
	for row in range(HEADS.size()):
		for column in range(STATES.size() * 2):
			var frame := "male" if column % 2 == 0 else "female"
			var state: Array = STATES[column / 2]
			var rig := BattleRig.new(_loadout(frame, HEADS[row][1]), Color.WHITE)
			if state[1]:
				rig.play_hit(true, -1.0, 1.0)
			var steps := maxi(1, roundi(state[2] / 0.01))
			for step in range(steps):
				rig.advance_ground(state[2] / steps, true, 0.0)
			rig.time = state[3]
			sheet.cells.append({"rig": rig, "feet": Vector2((column + 0.5) * CELL.x, row * 175 + 130),
				"label": "%s · %s · %s" % ["Nam" if frame == "male" else "Nữ", HEADS[row][0], state[0]]})
	sheet.queue_redraw()
	await _save("01-tran-nam-nu")
	sheet.queue_free()

	# A female profile in the Bag: Pilot kit, hair slot empty, so the head wears T1.
	Profile.update(func(d: Dictionary) -> Error:
		var gear := Catalog.clothing_parts(Profile.loadout(d).get("shirt", "shirt_pilot"))
		gear.frame = "female"
		return Profile._set_loadout(d, gear))
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	await _save("02-sanh-nu")
	lobby.player_menu.open("bag")
	await _save("03-tui-nu")
	lobby.queue_free()
	await process_frame

	var arena = load("res://battle/arena.tscn").instantiate()
	arena.fighter_loadouts.assign([_loadout("female", {"hat": "piece_outfit_male_pilot_hat"}), _loadout("male", {})])
	root.add_child(arena)
	for i in 30:
		await process_frame
	await _save("04-tran-ben-may")
	quit()
