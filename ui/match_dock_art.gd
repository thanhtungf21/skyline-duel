extends RefCounted
## Paints the match dock using Godot primitives. The HUD owns layout and input.

const METAL_LIGHT := Color("#e8c88b")
const METAL_MID := Color("#9e7848")
const METAL_DARK := Color("#342920")
const INSET := Color("#19262c")
const HEALTH_METER := [Color("#ffc0a0"), Color("#ff8861"), Color("#f04427"), Color("#8a171e")]
const STAMINA_METER := [Color("#eeffc0"), Color("#c6f377"), Color("#8ac735"), Color("#3f671f")]
const METER_CAPTION_WIDTH := 39.0
## SD-02 2.4: the HUD scales by 2/3 at 640×360, so a readout needs 15 px here to stay 10 px there.
const METER_VALUE_FONT := 15
const METER_CAPTION_FONT := 11

static func draw_frame(frame: Control) -> void:
	frame.draw_rect(Rect2(1, 1, 958, 538), Color("#41261b"), false, 5)
	frame.draw_line(Vector2(4, 4), Vector2(956, 4), Color("#d58947"), 2)
	frame.draw_rect(Rect2(4, 525, 952, 14), Color("#aa8246"))
	frame.draw_line(Vector2(4, 525), Vector2(956, 525), Color("#f0d197"), 2)


static func draw_dock_rim(dock: Control) -> void:
	dock.draw_line(Vector2(9, 3), Vector2(928, 3), Color("#e8c88b94"), 1.5, true)
	dock.draw_line(Vector2(9, 47), Vector2(928, 47), Color("#10191e"), 2, true)


static func _plate(fill: Color, edge: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	return style


static func draw_dial(dial: Control, center: Vector2, angle: float, facing: float, minimum: float, maximum: float) -> void:
	_draw_bezel(dial, center, 25)
	_draw_round_face(dial, center, 19, Color("#34444a"), INSET)
	for tick in range(12):
		var direction := Vector2.from_angle(tick * TAU / 12.0)
		var length := 13.0 if tick % 3 == 0 else 15.5
		dial.draw_line(center + direction * length, center + direction * 17.5, METAL_LIGHT, 1, true)
	var first := -deg_to_rad(maximum) if facing > 0 else -PI + deg_to_rad(minimum)
	var last := -deg_to_rad(minimum) if facing > 0 else -PI + deg_to_rad(maximum)
	dial.draw_arc(center, 17.5, first, last, 24, Color("#c99757"), 1.7, true)
	var direction := Vector2.from_angle(-deg_to_rad(angle)) * Vector2(facing, 1)
	dial.draw_line(center + Vector2(0, 1), center + direction * 17 + Vector2(0, 1), METAL_DARK, 3, true)
	dial.draw_line(center, center + direction * 17, Color("#ffac5c"), 2, true)
	dial.draw_circle(center, 3, METAL_MID, true, -1, true)
	dial.draw_circle(center - Vector2(0.5, 0.5), 1.7, METAL_LIGHT, true, -1, true)


## SD-02 2.3: the ruler reads three marks apart. The player's mark is a solid red pointer above the
## track with a solid line; the previous shot is a dashed light line with a hollow notch below the track,
## drawn over the charge fill so it stays visible while charging. While charging, a chip at the fill head
## shows the exact %; the hold/release hint sits inside the track.
## The strip is drawn at 0.88 height, so the chip needs 18 to read 10 px at 640×360 (SD-02 2.4).
const RULER_CHIP_FONT := 18
## The hint stays at 13 so it sits between the tick marks; the guide repeats it (SD-02 2.4).
const RULER_HINT_FONT := 13
const PREVIOUS_MARK := Color("#dff1ff")
const CUSTOM_MARK := Color("#ff4d32")


static func draw_ruler(strip: Control, track: Rect2, previous: float, power: float, mark: float, hint: String) -> void:
	var font := ThemeDB.fallback_font
	var housing := Rect2(-27, 16, 552, 23)
	strip.draw_style_box(_plate(METAL_DARK, METAL_MID, 5), housing)
	strip.draw_line(Vector2(-18, 18), Vector2(519, 18), METAL_LIGHT, 1, true)
	strip.draw_line(Vector2(-1, 20), Vector2(-1, 35), METAL_MID, 1, true)
	strip.draw_rect(track, Color("#353a3c"))
	_draw_force_fill(strip, track, previous, Color("#99988d"), Color("#454749"))
	_draw_force_fill(strip, track, power, Color("#ffbd69"), Color("#a92d18"))
	var chip := ruler_chip_rect(track, power)
	for tick in range(101):
		var x := track.position.x + tick * track.size.x / 100.0
		var height := 8.0 if tick % 10 == 0 else (5.0 if tick % 5 == 0 else 3.0)
		strip.draw_line(Vector2(x, 20), Vector2(x, 20 + height), Color("#171514"), 2)
		strip.draw_line(Vector2(x + 1, 20), Vector2(x + 1, 20 + height), Color("#d5c4a2"), 1)
		if tick % 10 == 0:
			var caption := str(tick)
			var width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			var baseline := Vector2(clampf(x - width * 0.5, 0.0, track.end.x - width), 16)
			if chip.has_area() and chip.grow(2).intersects(Rect2(baseline - Vector2(0, 11), Vector2(width, 12))):
				continue
			strip.draw_string_outline(font, baseline, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 3, Color("#26201a"))
			strip.draw_string(font, baseline, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#fff5e1"))
	strip.draw_string(font, Vector2(-23, 32), "Lực", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#f3dfb9"))
	# Mark lines first, the hint over them with its outline, then the pointer and the notch outside the track.
	var previous_x := track.position.x + clampf(previous, 0, 1) * track.size.x
	var mark_x := track.position.x + clampf(mark, 0, 1) * track.size.x
	if previous >= 0:
		strip.draw_dashed_line(Vector2(previous_x, track.position.y), Vector2(previous_x, track.end.y), Color("#14191c"), 3, 3)
		strip.draw_dashed_line(Vector2(previous_x, track.position.y), Vector2(previous_x, track.end.y), PREVIOUS_MARK, 1.5, 3)
	if mark >= 0:
		strip.draw_line(Vector2(mark_x, 20), Vector2(mark_x, 35), Color("#ffe195"), 1)
	_draw_ruler_hint(strip, track, power, hint)
	if previous >= 0:
		var notch := PackedVector2Array([Vector2(previous_x - 5, 44), Vector2(previous_x + 5, 44), Vector2(previous_x, 37)])
		strip.draw_colored_polygon(notch, Color("#14191c"))
		strip.draw_polyline(notch + PackedVector2Array([notch[0]]), PREVIOUS_MARK, 1.5, true)
	if mark >= 0:
		var pointer := PackedVector2Array([Vector2(mark_x - 6, 13), Vector2(mark_x + 6, 13), Vector2(mark_x, 20)])
		strip.draw_colored_polygon(pointer, CUSTOM_MARK)
	if chip.has_area():
		strip.draw_style_box(_plate(METAL_DARK, Color("#ffbd69"), 4), chip)
		var text := "%d%%" % roundi(power * 100.0)
		strip.draw_string(font, Vector2(chip.position.x, chip.end.y - 4), text, HORIZONTAL_ALIGNMENT_CENTER,
			chip.size.x, RULER_CHIP_FONT, Color("#fff3d9"))


## The % chip rides the charge head above the track; empty while nothing is charged.
static func ruler_chip_rect(track: Rect2, power: float) -> Rect2:
	if power <= 0:
		return Rect2()
	var width := 46.0
	var x := track.position.x + clampf(power, 0, 1) * track.size.x
	return Rect2(clampf(x - width * 0.5, track.position.x - 4, track.end.x + 4 - width), -7, width, 22)


## The hint sits in the empty part of the track: right of the charge head, or inside the fill near a full bar.
static func _draw_ruler_hint(strip: Control, track: Rect2, power: float, hint: String) -> void:
	if hint.is_empty():
		return
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, RULER_HINT_FONT).x
	var head := track.position.x + clampf(power, 0, 1) * track.size.x
	var x := head + 10.0 if power > 0 else track.get_center().x - width * 0.5
	if x + width > track.end.x - 6:
		x = maxf(track.position.x + 6, head - 10.0 - width)
	var baseline := Vector2(x, track.end.y - 3)
	strip.draw_string_outline(font, baseline, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, RULER_HINT_FONT, 4, Color("#14191c"))
	strip.draw_string(font, baseline, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, RULER_HINT_FONT, Color("#fff3d9"))


static func _draw_force_fill(strip: Control, track: Rect2, ratio: float, light: Color, dark: Color) -> void:
	var width := track.size.x * clampf(ratio, 0, 1)
	if width <= 0:
		return
	for row in range(int(track.size.y)):
		var tint := light.lerp(dark, row / (track.size.y - 1))
		strip.draw_rect(Rect2(track.position + Vector2(0, row), Vector2(width, 1)), tint)


static func draw_rage(face: Control, percent: float, armed: bool, hovered: bool) -> void:
	var center := Vector2(38, 38)
	_draw_bezel(face, center, 35)
	_draw_round_face(face, center, 29, Color("#495159"), INSET)
	face.draw_circle(center, 25, Color("#14191c"), false, 8, true)
	face.draw_circle(center, 28.5, Color("#ab9366"), false, 1, true)
	if percent > 0:
		var end := PI * 0.5
		var start := end - TAU * percent / 100.0
		face.draw_arc(center, 25, start, end, 64, Color("#aa461d"), 7, true)
		face.draw_arc(center, 26, start, end, 64, Color("#ff9e4a"), 4, true)
		face.draw_arc(center, 27.5, start, end, 64, Color("#ffd891"), 1.5, true)
	var cap := Color("#bd6939") if armed else Color("#59605c")
	if hovered:
		cap = cap.lightened(0.17)
	_draw_round_face(face, center, 20, cap, METAL_DARK)
	face.draw_arc(center, 19, PI * 1.12, PI * 1.88, 24, Color("#e8c88b96"), 1.3, true)


static func _draw_bezel(surface: Control, center: Vector2, radius: float) -> void:
	surface.draw_circle(center + Vector2(0, 2), radius + 1, Color("#100d0bc0"), true, -1, true)
	surface.draw_circle(center, radius, METAL_DARK, true, -1, true)
	surface.draw_circle(center, radius - 2, METAL_MID, true, -1, true)
	surface.draw_arc(center, radius - 2, PI * 1.03, PI * 1.93, 40, METAL_LIGHT, 2, true)
	surface.draw_arc(center, radius - 2, PI * 0.07, PI * 0.92, 40, Color("#594430"), 2, true)
	surface.draw_circle(center, radius - 5, Color("#10171a"), true, -1, true)


static func _draw_round_face(surface: Control, center: Vector2, radius: int, light: Color, dark: Color) -> void:
	for step in range(radius, 0, -1):
		var shade := dark.lerp(light, 1.0 - float(step) / radius)
		surface.draw_circle(center - Vector2(0, (radius - step) * 0.35), step, shade, true, -1, true)


static func draw_meter(meter: ProgressBar, index: int) -> void:
	var health := index == 0
	var rim := Rect2(0, 0, meter.size.x, meter.size.y)
	meter.draw_style_box(_plate(Color("#282623"), Color("#866b49"), 5), rim)
	var gauge := Rect2(2, 1 if health else 2, meter.size.x - METER_CAPTION_WIDTH - 2, 14 if health else 12)
	var lip := Color("#e8bd94") if health else Color("#bfc99c")
	meter.draw_style_box(_plate(Color("#5f4a3a") if health else Color("#444f37"), lip.darkened(0.25), 4), gauge)
	meter.draw_line(gauge.position + Vector2(4, 1), Vector2(gauge.end.x - 5, gauge.position.y + 1), lip, 1, true)
	var channel := gauge.grow(-2)
	meter.draw_style_box(_plate(Color("#25161d") if health else Color("#18231b"), Color("#141719"), 3), channel)
	meter.draw_line(Vector2(channel.position.x + 2, channel.end.y - 1),
		Vector2(channel.end.x - 2, channel.end.y - 1), Color("#72634c"), 1, true)
	var fill_width := channel.size.x * clampf(meter.ratio, 0.0, 1.0)
	# The HUD keeps the lost part as a pale trail for a moment before it catches up.
	var trail_width := channel.size.x * clampf(float(meter.get_meta("trail", meter.ratio)), 0.0, 1.0)
	if trail_width > fill_width + 0.5:
		meter.draw_rect(Rect2(channel.position.x + fill_width, channel.position.y + 1.0,
			trail_width - fill_width, channel.size.y - 2.0), Color("#ffe6c2", 0.8) if health else Color("#eef6cf", 0.7))
	_draw_meter_fill(meter, channel, fill_width, HEALTH_METER if health else STAMINA_METER)
	if not health:
		_draw_stamina_ticks(meter, channel, fill_width)
	_draw_meter_text(meter, gauge, health)


static func _draw_meter_fill(meter: ProgressBar, channel: Rect2, fill_width: float, palette: Array) -> void:
	if fill_width < 1.0:
		return
	# A narrow reflection above a darker belly makes the fill read as raised glass.
	var rows := int(channel.size.y)
	for row in range(rows):
		var distance_to_edge := mini(row, rows - 1 - row)
		var inset := minf(fill_width * 0.3, maxf(0.0, 2.0 - distance_to_edge))
		var shade: Color
		if row <= 1:
			shade = palette[row]
		else:
			shade = palette[2].lerp(palette[3], float(row - 2) / (rows - 3))
		var start := channel.position + Vector2(inset, row)
		meter.draw_rect(Rect2(start, Vector2(fill_width - 2.0 * inset, 1)), shade)
	# A shaded rounded cap marks the exact end of the remaining fill.
	if fill_width >= 5.0:
		var edge_x := channel.position.x + fill_width - 1
		meter.draw_line(Vector2(edge_x, channel.position.y + 2), Vector2(edge_x, channel.end.y - 2),
			palette[3], 1, true)


static func _draw_stamina_ticks(meter: ProgressBar, channel: Rect2, fill_width: float) -> void:
	for tick in range(1, 10):
		var offset := roundf(channel.size.x * tick / 10.0)
		var x := channel.position.x + offset
		var tint := Color("#d3ef946b") if offset < fill_width - 1 else Color("#75875565")
		meter.draw_line(Vector2(x, channel.end.y - 3), Vector2(x, channel.end.y - 1), tint, 1)


static func _draw_meter_text(meter: ProgressBar, gauge: Rect2, health: bool) -> void:
	var font := ThemeDB.fallback_font
	var value_size := METER_VALUE_FONT
	var caption_size := METER_CAPTION_FONT
	var caption := "Máu" if health else "Thể lực"
	# SD-02 2.2: HP reads current / max for the seat on turn without hovering.
	var value := "%d/%d" % [roundi(meter.value), roundi(meter.max_value)] if health else str(roundi(meter.value))
	var value_width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, value_size).x
	var caption_width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, caption_size).x
	var value_at := Vector2(roundf(gauge.get_center().x - value_width * 0.5), 13)
	var caption_at := Vector2(roundf((gauge.end.x + meter.size.x - caption_width) * 0.5), 12)
	meter.draw_string_outline(font, value_at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, value_size, 3, Color("#111716"))
	meter.draw_string(font, value_at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, value_size, Color("#fff9e9"))
	meter.draw_string(font, caption_at, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, caption_size,
		Color("#ffd39c") if health else Color("#dcf5b4"))
