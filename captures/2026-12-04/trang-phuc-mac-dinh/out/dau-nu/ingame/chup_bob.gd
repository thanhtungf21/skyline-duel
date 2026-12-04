extends SceneTree

## Bản nháp ingame tóc bob (cổng 2), không sửa art/: gán bốn biến tóc của StyleB (hair_side…) bằng
## tóc bob trong thư mục này, nên mọi màn đang vẽ tóc ngắn phong cách B sẽ vẽ tóc bob. Chỉ để chụp kiểm; game thật vẫn dùng tóc ngắn.
## Chạy: GODOT_BIN=... SKYLINE_XVFB=... tools/capture-script.sh \
##   res://captures/2026-12-04/trang-phuc-mac-dinh/out/dau-nu/ingame/chup_bob.gd <thư-mục-ra>
const HERE := "res://captures/2026-12-04/trang-phuc-mac-dinh/out/dau-nu/ingame/"
const ART := "res://art/equipment/body/chuan/"
const SWAP := ["hair_side", "hair_side_under_hat", "hair_front", "hair_front_under_hat"]
const PILOT := {"outfit": "outfit_male_pilot", "weapon": "weapon_cannon"}
const PILOT_CAP := {"outfit": "outfit_male_pilot", "hat": "hat_aviator", "weapon": "weapon_cannon"}
const PILOT_GLASSES := {"outfit": "outfit_male_pilot", "glasses": "glasses_round", "weapon": "weapon_cannon"}
const LOOKS := [["Không mũ", PILOT], ["Mũ phi công", PILOT_CAP], ["Kính tròn", PILOT_GLASSES]]
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

var out_dir := ""


func _initialize() -> void:
	var style_b = load("res://equipment/style_b_art.gd")
	for name in SWAP:
		var image := Image.load_from_file(ProjectSettings.globalize_path(HERE + name + ".png"))
		image.generate_mipmaps()
		style_b.set(name, ImageTexture.create_from_image(image))
	call_deferred("_run")


func _save(name: String) -> void:
	for size in SIZES:
		root.size = size
		for frame in range(8):
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)
	root.size = SIZES[0]


func _redraw(node: Node) -> void:
	if node is CanvasItem:
		node.queue_redraw()
	for child in node.get_children():
		_redraw(child)


func _draw_sheet(sheet: Node2D, rigs: Array) -> void:
	sheet.draw_rect(Rect2(Vector2.ZERO, Vector2(960, 540)), Color("#9fd3f0"))
	sheet.draw_string(ThemeDB.fallback_font, Vector2(16, 22), "Tóc bob · nháp ingame · chính diện ×3,65 và ×1,4",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#122436"))
	for index in range(rigs.size()):
		var x := 160.0 + index * 320.0
		rigs[index].draw(sheet, Vector2(x, 330), 1.0, 26.0, 3.65, {"hide_shadow": true})
		rigs[index].draw(sheet, Vector2(x, 470), 1.0, 26.0, 1.4, {"hide_shadow": true})
		sheet.draw_string(ThemeDB.fallback_font, Vector2(x - 110, 352), LOOKS[index][0],
			HORIZONTAL_ALIGNMENT_CENTER, 220, 11, Color("#122436"))


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	var rig_script = load("res://equipment/avatar_rig.gd")
	var rigs := []
	for look in LOOKS:
		rigs.append(rig_script.new(look[1], Color.WHITE))
	var sheet := Node2D.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sheet.draw.connect(_draw_sheet.bind(sheet, rigs))
	root.add_child(sheet)
	await _save("01-bang-chinh-dien")
	sheet.queue_free()

	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	_redraw(lobby)
	await _save("02-sanh")
	lobby.queue_free()
	await process_frame

	for pair in [["03-tran-khong-mu-va-mu", [PILOT, PILOT_CAP]], ["04-tran-kinh", [PILOT_GLASSES, PILOT_CAP]]]:
		var arena = load("res://battle/skyport.tscn").instantiate()
		arena.fighter_loadouts.assign(pair[1])
		root.add_child(arena)
		await process_frame
		for side in [0, 1]:
			arena.match_state.active = side
			arena._snap_camera()
			_redraw(arena)
			await _save("%s-p%d" % [pair[0], side + 1])
		arena.queue_free()
		await process_frame
	quit()
