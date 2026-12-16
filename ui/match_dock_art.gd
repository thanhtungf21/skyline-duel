extends RefCounted
## Paints the match dock using Godot primitives. The HUD owns layout and input.

## Silver steel and grey-blue glass after the DDTank41 tool strip (`asset.game.health.back`, `game.swf`, 7fcb552).
const METAL_LIGHT := Color("#f4f6f7")
const METAL_MID := Color("#aab4bb")
const METAL_DARK := Color("#39434b")
const INSET := Color("#1c2c3a")
const DOCK_GLASS := Color("#56789a")
const DOCK_GLASS_EDGE := Color("#c9d2d8")
## Fill rows of the HP and stamina strips (highlight, sheen, core, belly), read from DDTank41
## `asset.game.blood.SelfBack` and `asset.game.energy.back`.
const HEALTH_METER := [Color("#ffcab8"), Color("#ff8458"), Color("#f84a17"), Color("#b51d00")]
const STAMINA_METER := [Color("#f2ffe8"), Color("#8ff076"), Color("#37e01d"), Color("#0a8f00")]
const STAMINA_STRIPE := Color("#067a00", 0.55)
const METER_CHANNEL := Color("#0d1319")
const METER_CAPTION_WIDTH := 44.0
## The HP and stamina numbers sit inside their strips like DDTank41 (Arial bold 12 in a 22 px strip), so they
## are below the SD-02 2.4 floor: 11 here (85% of 13) reads 7.3 px at 640×360 (user decisions 2026-12-15).
const METER_VALUE_FONT := 11
const METER_CAPTION_FONT := 9

static func draw_frame(frame: Control) -> void:
	frame.draw_rect(Rect2(1, 1, 958, 538), Color("#2b343b"), false, 5)
	frame.draw_line(Vector2(4, 4), Vector2(956, 4), METAL_MID, 2)
	frame.draw_rect(Rect2(4, 525, 952, 14), Color("#8e9aa3"))
	frame.draw_line(Vector2(4, 525), Vector2(956, 525), METAL_LIGHT, 2)


static func draw_dock_rim(dock: Control) -> void:
	# Glass sheen over the top half, a bright lip above and a dark seam below, as DDTank41 draws its strip.
	dock.draw_rect(Rect2(4, 4, 930, 18), Color("#ffffff", 0.09))
	dock.draw_line(Vector2(9, 3), Vector2(928, 3), Color("#ffffffc8"), 1.5, true)
	dock.draw_line(Vector2(9, 47), Vector2(928, 47), Color("#162330"), 2, true)


static func _plate(fill: Color, edge: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	return style


## `tilt` is the elevation the body slope adds (SD-12): the limit arc and the needle turn with it, as the
## DDTank41 `arrowSub` turns with `playerAngle`, so the needle points along the real shot.
static func draw_dial(dial: Control, center: Vector2, angle: float, facing: float, minimum: float, maximum: float,
		tilt := 0.0) -> void:
	minimum += tilt
	maximum += tilt
	angle += tilt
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


## SD-12 GM-17: the power ruler follows DDTank41 `EnergyView` (assets `power.back`, `rulingLightStrip`,
## `rulingGrayStrip`, `rulingAsset`, `rulingBtnAsset` in `game.swf`, laid out by `game.xml`): a dark housing
## with a large "Lực" at the left and 0–100 every 10 printed above the track; the charge is a yellow-to-amber
## strip; the previous shot is a translucent red layer laid over it for the whole turn; ticks hang from the
## top every 1%, longer every 10%; the player's mark is a red pointer with a thin needle across the track.
const RULER_LABEL_FONT := 17
## The numbers are the only power readout. The user had them cut to 85% of 18 (2026-12-15), so they read
## 8.8 px at 640×360 (the strip is drawn at 0.88 height), under the SD-02 2.4 floor by decision.
const RULER_NUMBER_FONT := 15
const RULER_HOUSING := Rect2(-39, 1, 565, 41)
## Vertical colour stops of the charge strip (top to bottom), read from `rulingLightStripAsset`.
const CHARGE_STOPS := [Color("#e0e775"), Color("#e9e485"), Color("#e6c45b"), Color("#d58d2b"), Color("#ab622a")]
## Stops of the previous-shot layer, read from `rulingGrayStripAsset` (red with partial alpha).
const PREVIOUS_STOPS := [Color("#f15935f3"), Color("#e257575a"), Color("#d12d2d38"), Color("#dc060649"), Color("#eb10108d")]
const EMPTY_TRACK := Color("#232627")
const MARK_RED := Color("#f0281c")
const MARK_EDGE := Color("#5a0a06")
const MARK_NEEDLE := Color("#ffd9cf")


static func draw_ruler(strip: Control, track: Rect2, previous: float, power: float, mark: float) -> void:
	var font := ThemeDB.fallback_font
	strip.draw_style_box(_plate(Color("#141c22"), DOCK_GLASS_EDGE, 6), RULER_HOUSING)
	strip.draw_line(RULER_HOUSING.position + Vector2(6, 2), Vector2(RULER_HOUSING.end.x - 6, RULER_HOUSING.position.y + 2),
		Color("#d7dfe3a0"), 1, true)
	# Track: empty, then the charge, then the previous shot over it, as the Flash children are stacked.
	strip.draw_rect(track.grow(1), Color("#c9d0d3"), false, 1)
	strip.draw_rect(track, EMPTY_TRACK)
	strip.draw_rect(Rect2(track.position, Vector2(track.size.x, 3)), Color("#3a3e40"))
	_draw_gradient_fill(strip, track, power, CHARGE_STOPS)
	_draw_gradient_fill(strip, track, previous, PREVIOUS_STOPS)
	for tick in range(101):
		var x := track.position.x + tick * track.size.x / 100.0
		var length := 9.0 if tick % 10 == 0 else 6.0
		strip.draw_line(Vector2(x, track.position.y), Vector2(x, track.position.y + length), Color("#101213d0"), 1)
		strip.draw_line(Vector2(x + 1, track.position.y), Vector2(x + 1, track.position.y + length - 1), Color("#ffffff55"), 1)
		if tick % 10 == 0:
			var caption := str(tick)
			var width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, RULER_NUMBER_FONT).x
			var baseline := Vector2(clampf(x - width * 0.5, track.position.x - 3, track.end.x + 3 - width), track.position.y - 3)
			strip.draw_string_outline(font, baseline, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, RULER_NUMBER_FONT, 3, Color("#111314"))
			strip.draw_string(font, baseline, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, RULER_NUMBER_FONT, Color("#d9dee0"))
	var label := Vector2(RULER_HOUSING.position.x + 2, track.end.y - 3)
	strip.draw_string_outline(font, label, "Lực", HORIZONTAL_ALIGNMENT_LEFT, -1, RULER_LABEL_FONT, 4, Color("#0b2433"))
	strip.draw_string(font, label, "Lực", HORIZONTAL_ALIGNMENT_LEFT, -1, RULER_LABEL_FONT, Color("#bdeaff"))
	if mark >= 0:
		var x := track.position.x + clampf(mark, 0, 1) * track.size.x
		strip.draw_line(Vector2(x, track.position.y - 2), Vector2(x, track.end.y), MARK_NEEDLE, 1)
		var pointer := PackedVector2Array([Vector2(x - 7, track.position.y - 9), Vector2(x + 7, track.position.y - 9),
			Vector2(x, track.position.y)])
		strip.draw_colored_polygon(pointer, MARK_RED)
		strip.draw_polyline(pointer + PackedVector2Array([pointer[0]]), MARK_EDGE, 1, true)
		strip.draw_line(pointer[0] + Vector2(2, 1), pointer[1] + Vector2(-2, 1), Color("#ff8a7a"), 1)


static func _draw_gradient_fill(strip: Control, track: Rect2, ratio: float, stops: Array) -> void:
	var width := roundf(track.size.x * clampf(ratio, 0, 1))
	if width <= 0:
		return
	var rows := int(track.size.y)
	for row in range(rows):
		var at := float(row) / maxf(1.0, rows - 1) * (stops.size() - 1)
		var low := mini(int(at), stops.size() - 2)
		var tint: Color = stops[low].lerp(stops[low + 1], at - low)
		strip.draw_rect(Rect2(track.position + Vector2(0, row), Vector2(width, 1)), tint)


## `motion` (from MatchHud._rage_motion): "trail"/"trail_alpha" pale arc of Rage just lost, "flash" 0–1 the
## ring sent out when the dial fills, "beat" 0–1 the glow while it is full.
static func draw_rage(face: Control, percent: float, armed: bool, hovered: bool, motion := {}) -> void:
	var center := Vector2(38, 38)
	var end := PI * 0.5
	var beat: float = motion.get("beat", -1.0)
	if beat >= 0.0:
		face.draw_circle(center, 38.0, Color(RAGE_GLOW, 0.35 + 0.5 * beat), false, 3.0 + 3.0 * beat, true)
		face.draw_circle(center, 36.5, Color(RAGE_GLOW_CORE, 0.3 + 0.6 * beat), false, 1.5, true)
	_draw_bezel(face, center, 35)
	_draw_round_face(face, center, 29, Color("#495159"), INSET)
	face.draw_circle(center, 25, Color("#14191c"), false, 8, true)
	face.draw_circle(center, 28.5, METAL_MID, false, 1, true)
	var trail: float = motion.get("trail", 0.0)
	if trail > percent:
		face.draw_arc(center, 25, end - TAU * trail / 100.0, end - TAU * percent / 100.0, 64,
			Color(RAGE_TRAIL, float(motion.get("trail_alpha", 1.0)) * RAGE_TRAIL.a), 7, true)
	if percent > 0:
		var start := end - TAU * percent / 100.0
		face.draw_arc(center, 25, start, end, 64, Color("#aa461d"), 7, true)
		face.draw_arc(center, 26, start, end, 64, Color("#ff9e4a"), 4, true)
		face.draw_arc(center, 27.5, start, end, 64, Color("#ffd891"), 1.5, true)
	if beat >= 0.0:
		face.draw_arc(center, 25, 0.0, TAU, 64, Color(RAGE_GLOW_CORE, 0.45 * beat), 5, true)
	var flash: float = motion.get("flash", -1.0)
	if flash >= 0.0:
		var grow := 1.0 - pow(1.0 - flash, 3.0)
		var radius := 25.0 + 19.0 * grow
		face.draw_arc(center, radius, 0.0, TAU, 64, Color(RAGE_GLOW, 1.0 - flash), 2.0 + 4.0 * (1.0 - flash), true)
		face.draw_arc(center, radius, 0.0, TAU, 64, Color(RAGE_GLOW_CORE, 1.0 - flash), 1.0 + 1.5 * (1.0 - flash), true)
	var cap := Color("#bd6939") if armed else Color("#59605c")
	if hovered:
		cap = cap.lightened(0.17)
	_draw_round_face(face, center, 20, cap, METAL_DARK)
	face.draw_arc(center, 19, PI * 1.12, PI * 1.88, 24, Color("#e8c88b96"), 1.3, true)


## Rage dial motion colours: pale arc of Rage just lost, warm glow while full, bright ring when it fills.
const RAGE_TRAIL := Color("#fff1d6", 0.75)
const RAGE_GLOW := Color("#ffc21f")
const RAGE_GLOW_CORE := Color("#fff3a8")


static func _draw_bezel(surface: Control, center: Vector2, radius: float) -> void:
	surface.draw_circle(center + Vector2(0, 2), radius + 1, Color("#100d0bc0"), true, -1, true)
	surface.draw_circle(center, radius, METAL_DARK, true, -1, true)
	surface.draw_circle(center, radius - 2, METAL_MID, true, -1, true)
	surface.draw_arc(center, radius - 2, PI * 1.03, PI * 1.93, 40, METAL_LIGHT, 2, true)
	surface.draw_arc(center, radius - 2, PI * 0.07, PI * 0.92, 40, Color("#5d6870"), 2, true)
	surface.draw_circle(center, radius - 5, Color("#10171a"), true, -1, true)


static func _draw_round_face(surface: Control, center: Vector2, radius: int, light: Color, dark: Color) -> void:
	for step in range(radius, 0, -1):
		var shade := dark.lerp(light, 1.0 - float(step) / radius)
		surface.draw_circle(center - Vector2(0, (radius - step) * 0.35), step, shade, true, -1, true)


static func draw_meter(meter: ProgressBar, index: int) -> void:
	var health := index == 0
	var rim := Rect2(0, 0, meter.size.x, meter.size.y)
	meter.draw_style_box(_plate(Color("#1b2731e0"), Color("#8f9ca6"), 5), rim)
	var gauge := Rect2(2, 1, meter.size.x - METER_CAPTION_WIDTH - 2, meter.size.y - 2)
	# Silver bezel round a dark glass channel, so the bright fill stands out (DDTank41 `health.back`).
	meter.draw_style_box(_plate(Color("#56626b"), DOCK_GLASS_EDGE, 4), gauge)
	meter.draw_line(gauge.position + Vector2(4, 1), Vector2(gauge.end.x - 5, gauge.position.y + 1), METAL_LIGHT, 1, true)
	var channel := gauge.grow(-2)
	meter.draw_style_box(_plate(METER_CHANNEL, Color("#0a0e12"), 3), channel)
	var fill_width := channel.size.x * clampf(meter.ratio, 0.0, 1.0)
	# The HUD keeps the lost part as a pale trail for a moment before it catches up.
	var trail_width := channel.size.x * clampf(float(meter.get_meta("trail", meter.ratio)), 0.0, 1.0)
	if trail_width > fill_width + 0.5:
		meter.draw_rect(Rect2(channel.position.x + fill_width, channel.position.y + 1.0,
			trail_width - fill_width, channel.size.y - 2.0), Color("#ffe6c2", 0.85) if health else Color("#eaffd6", 0.8))
	_draw_meter_fill(meter, channel, fill_width, HEALTH_METER if health else STAMINA_METER)
	if not health:
		_draw_stamina_stripes(meter, channel, fill_width)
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


## Diagonal darker bands across the stamina fill, as on DDTank41 `asset.game.energy.back`.
static func _draw_stamina_stripes(meter: ProgressBar, channel: Rect2, fill_width: float) -> void:
	var rows := int(channel.size.y)
	var right := channel.position.x + fill_width - 2.0
	for row in range(2, rows - 1):
		var shift := float(rows - 1 - row)
		var x := channel.position.x + 1.0 + fmod(shift, 9.0) - 9.0
		while x < right:
			var left := maxf(x, channel.position.x + 1.0)
			var width := minf(x + 4.0, right) - left
			if width > 0.0:
				meter.draw_rect(Rect2(left, channel.position.y + row, width, 1), STAMINA_STRIPE)
			x += 9.0


static func _draw_stamina_ticks(meter: ProgressBar, channel: Rect2, fill_width: float) -> void:
	for tick in range(1, 10):
		var offset := roundf(channel.size.x * tick / 10.0)
		var x := channel.position.x + offset
		var tint := Color("#eaffd680") if offset < fill_width - 1 else Color("#8a9aa680")
		meter.draw_line(Vector2(x, channel.end.y - 3), Vector2(x, channel.end.y - 1), tint, 1)


static func _draw_meter_text(meter: ProgressBar, gauge: Rect2, health: bool) -> void:
	var font := ThemeDB.fallback_font
	var value_size := METER_VALUE_FONT
	var caption := "Máu" if health else "Thể lực"
	# SD-02 2.2: HP reads current / max for the seat on turn without hovering.
	var value := "%d/%d" % [roundi(meter.value), roundi(meter.max_value)] if health else str(roundi(meter.value))
	var value_width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, value_size).x
	# Digits are centred on the strip by their cap height, so they sit inside it.
	var value_at := Vector2(roundf(gauge.get_center().x - value_width * 0.5),
		roundf(gauge.get_center().y + value_size * 0.36))
	meter.draw_string_outline(font, value_at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, value_size, 4, Color("#05080a"))
	meter.draw_string(font, value_at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, value_size, Color.WHITE)
	# The caption shrinks to fit its column, never past it.
	var room := METER_CAPTION_WIDTH - 4.0
	var caption_size := METER_CAPTION_FONT
	while caption_size > 7 and font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, caption_size).x > room:
		caption_size -= 1
	var caption_width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, caption_size).x
	var caption_at := Vector2(roundf((gauge.end.x + meter.size.x - caption_width) * 0.5),
		roundf(gauge.get_center().y + caption_size * 0.36))
	meter.draw_string_outline(font, caption_at, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, caption_size, 3, Color("#2a0d00") if health else Color("#06290a"))
	meter.draw_string(font, caption_at, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, caption_size,
		Color("#ffd65c") if health else Color("#9dff7c"))
