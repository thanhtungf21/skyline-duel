extends "res://captures/2026-12-04/sd07-bay-bang-an-than/render-preview.gd"

const SHEET_SIZE := Vector2i(960, 582)


func _build_comparison(current: Array[Texture2D], previews: Array[Texture2D]) -> void:
	var sheet := Control.new()
	root.add_child(sheet)
	_panel(sheet, Rect2(Vector2.ZERO, Vector2(SHEET_SIZE)), Color("#1c2b40"), 0)
	_label(sheet, "Bay, Băng và Ẩn thân", Rect2(30, 22, 590, 42), 31)
	_label(sheet, "Cỡ chi tiết và cỡ 19 px", Rect2(31, 69, 650, 26), 17)
	_label(sheet, "Hiện tại", Rect2(31, 150, 135, 104), 20)
	_label(sheet, "Tối giản", Rect2(31, 292, 135, 104), 20)
	_label(sheet, "Bản mới", Rect2(31, 434, 135, 104), 20)
	for index in ITEMS.size():
		var x := 176 + 250 * index
		_label(sheet, NAMES[index], Rect2(x, 110, 212, 28), 19, true)
		_build_tile(sheet, Vector2(x, 145), current[index])
		var simple := _load_preview("../sd07-bay-bang-an-than/" + FILES[index])
		if simple == null:
			failed = true
		else:
			_build_tile(sheet, Vector2(x, 287), simple)
		_build_tile(sheet, Vector2(x, 429), previews[index])


func _capture(name: String, dimensions: Vector2i) -> void:
	if name == "so-sanh":
		root.content_scale_size = SHEET_SIZE
		dimensions = SHEET_SIZE
	await super._capture(name, dimensions)
