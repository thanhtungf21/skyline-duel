extends "res://captures/2026-12-04/sd07-bay-bang-an-than/render-preview.gd"

const ASSET_IDS := ["guard", "guided", "group_heal", "group_stealth",
	"damage_10", "damage_20", "damage_40"]
const TITLES := ["Khiên", "Dẫn đường", "Hồi máu nhóm", "Ẩn nhóm", "+10%", "+20%", "+40%"]
const SHEET_SIZE := Vector2i(960, 366)


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	var current: Array[Texture2D] = []
	var previews: Array[Texture2D] = []
	for id: String in ASSET_IDS:
		current.append(load("res://art/items/illustrated/" + id + ".png"))
		var preview := _load_preview(id)
		if preview == null:
			quit(1)
			return
		previews.append(preview)
		var asset := preview.get_image()
		asset.clear_mipmaps()
		if asset.save_png(output.path_join(id + "-live.png")) != OK:
			quit(1)
			return

	var sheet := Control.new()
	root.add_child(sheet)
	_panel(sheet, Rect2(Vector2.ZERO, Vector2(SHEET_SIZE)), Color("#1c2b40"), 0)
	_label(sheet, "Bảy icon đạo cụ", Rect2(26, 20, 600, 42), 31)
	_label(sheet, "Hình chi tiết và cỡ 19 px", Rect2(27, 66, 620, 26), 17)
	_label(sheet, "Hiện tại", Rect2(26, 140, 94, 86), 18)
	_label(sheet, "Bản mới", Rect2(26, 244, 94, 86), 18)
	for index in ASSET_IDS.size():
		var x := 118 + 118 * index
		_label(sheet, TITLES[index], Rect2(x, 106, 112, 26), 15, true)
		_review_tile(sheet, Vector2(x, 136), current[index])
		_review_tile(sheet, Vector2(x, 240), previews[index])

	root.content_scale_size = SHEET_SIZE
	await _capture("so-sanh", SHEET_SIZE)
	quit(1 if failed else 0)


func _review_tile(sheet: Control, at: Vector2, icon: Texture2D) -> void:
	_panel(sheet, Rect2(at, Vector2(112, 94)), Color("#334a65"), 9)
	_texture(sheet, Rect2(at + Vector2(3, 8), Vector2(77, 77)), icon)
	_panel(sheet, Rect2(at + Vector2(83, 35), Vector2(25, 25)), Color("#223449"), 5)
	_texture(sheet, Rect2(at + Vector2(86, 38), Vector2(19, 19)), icon)
