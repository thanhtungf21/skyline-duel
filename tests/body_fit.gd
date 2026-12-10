extends SceneTree

## SD-11 MB-17: the lying and holding body canvases in fit.json still match StyleB. Run with:
## godot --headless --path . --script res://tests/body_fit.gd
## On a mismatch, rebuild with `tools/pack_body_sheet.py build` and review the new mannequins.

const Layout = preload("res://tools/body_fit_layout.gd")
const FIT := "res://art/equipment/body/chuan/fit/fit.json"
const EPSILON := 0.01

var failed := false


func _initialize() -> void:
	var text := FileAccess.get_file_as_string(FIT)
	var fit = JSON.parse_string(text)
	_check(fit is Dictionary and fit.has("sheets"), "fit.json has the body sheets (run pack_body_sheet.py build)")
	if not failed:
		_check_layout(fit, Layout.layout())
	if not failed:
		print("PASS: body canvases in fit.json match StyleB frames, necks, soles, joints and head seat")
	quit(int(failed))


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)


func _check_layout(fit: Dictionary, layout: Dictionary) -> void:
	_check(int(fit.texture_scale) == int(layout.texture_scale), "Texture scale matches StyleB")
	for sheet: String in layout.sheets:
		_check(_same(fit.sheets[sheet].origin, layout.sheets[sheet].origin), "%s origin matches StyleB" % sheet)
	for name: String in layout.canvases:
		var want: Dictionary = layout.canvases[name]
		_check(fit.canvases.has(name) and fit.kinds.has(name), "%s canvas and kind exist" % name)
		if failed:
			return
		var canvas: Dictionary = fit.canvases[name]
		var kind: Dictionary = fit.kinds[name]
		var offset: Array = canvas.sheet_offset
		_check(canvas.sheet == want.sheet, "%s uses the %s sheet" % [name, want.sheet])
		_check(canvas.sheet_frames.size() == want.frames.size(), "%s has every frame" % name)
		for index in want.frames.size():
			var rect: Array = want.frames[index]
			_check(_same(canvas.sheet_frames[index], rect), "%s frame %d matches StyleB" % [name, index])
			_check(_same(kind.frames[index], [rect[0] - offset[0], rect[1] - offset[1], rect[2], rect[3]]),
				"%s kind frame %d is the StyleB frame on the canvas" % [name, index])
		_check(_same(canvas.neck, _local(want.neck, offset)), "%s neck matches StyleB" % name)
		_check(absf(kind.sole.y - (want.sole.y - offset[1])) < EPSILON, "%s sole line matches StyleB" % name)
		for joint: String in want.joints:
			_check(kind.points.has(joint) and _same(kind.points[joint], _local(want.joints[joint], offset)),
				"%s joint %s matches StyleB" % [name, joint])
		_check(absf(canvas.head.scale - want.head.scale) < 0.0001, "%s head scale matches StyleB" % name)
		_check(FileAccess.file_exists(FIT.get_base_dir().path_join(canvas.mannequin)),
			"%s mannequin exists" % name)


func _local(point: Array, offset: Array) -> Array:
	return [point[0] - offset[0], point[1] - offset[1]]


func _same(a: Array, b: Array) -> bool:
	if a.size() != b.size():
		return false
	for index in a.size():
		if absf(float(a[index]) - float(b[index])) > EPSILON:
			return false
	return true
