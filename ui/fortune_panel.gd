extends Control

## Rương Thần Tài (SD-18 FC-2), opened from a chest card in Cửa hàng › Đạo cụ › Hòm.
## Left: the 18-slot ring around the chest, each slot showing its prize and its chance on the next
## spin, and the strip of prizes won. Right: the eight turns with their key cost, Quay, buying keys
## and ending early, and a paper card that explains the slot under the mouse or focus.
## Rules live in equipment/fortune_chest.gd; purchases go through the shop's confirm dialog.

const S = preload("res://ui/player_ui.gd")
const Chest = preload("res://equipment/fortune_chest.gd")
const LootBox = preload("res://equipment/loot_box.gd")
const Profile = preload("res://equipment/profile.gd")
const Shop = preload("res://equipment/shop.gd")
const Stones = preload("res://equipment/forge_stones.gd")

signal buy_requested(order: Dictionary)
signal profile_changed(profile: Dictionary)

const TILE := Vector2(56, 56)
const GAP := 8.0
const COLUMNS := 6
const ROWS := 5
const RING_ORIGIN := Vector2(16, 24)
## The light runs at least this many steps, slowing from STEP_FAST to STEP_SLOW: about 1.5 s.
const MIN_STEPS := 18
const STEP_FAST := 0.03
const STEP_SLOW := 0.17
const TIERS := {"common": "Thường", "good": "Khá", "rare": "Hiếm"}
const XP_FILL := Color("#cfe9d8")
const XP_EDGE := Color("#28766a")
const RARE_FILL := Color("#ffe2a0")

## The shop that owns this view: its palette, drawing helpers, day and buy dialog.
var shop: Control
var C: Dictionary
var profile: Dictionary
var chest_id := Chest.CHEST
var frame: Panel
var board: Panel
var tiles: Array[Panel] = []
var won_strip: Panel
var won_tiles: Array[Panel] = []
var stage_label: Label
var open_button: Button
var track: Panel
var keys_label: Label
var spin_button: Button
var issue_label: Label
var buy_keys: Button
var end_button: Button
var info_title: Label
var info_body: Label
var close_button: Button
## Reward line on each ring slot as shown: the open ring, or a faded sample when none is open.
var _lines: Array = []
var _sample := false
## Slots shown as won and the chances shown on the others. Both wait for the light to land.
var _won: Array = []
var _chances := {}
var _light := -1
var _pop := -1.0  # seconds into the chest's lid pop, -1 when still
var _path: Array[int] = []
var _delays: Array[float] = []
var _step_left := 0.0
var _landing := {}
var _confirm_end := false


func setup(owner_shop: Control) -> void:
	shop = owner_shop
	C = shop.get_script().get_script_constant_map()
	size = Vector2(960, 540)
	z_index = 15
	var dim := ColorRect.new()
	dim.size = size
	dim.color = Color("#160b03", 0.6)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	frame = shop._panel(self, Rect2(110, 26, 740, 488), C.WOOD, C.WOOD_EDGE, 10)
	frame.add_theme_stylebox_override("panel", shop._box(C.WOOD, C.WOOD_EDGE, 10, 3))
	frame.draw.connect(func() -> void:
		frame.draw_style_box(shop._box(Color("#7a4218"), C.WOOD_EDGE, 8, 0), Rect2(3, 3, frame.size.x - 6, 36))
		frame.draw_line(Vector2(3, 39), Vector2(frame.size.x - 3, 39), C.WOOD_EDGE, 2.0))
	var title: Label = shop._label(frame, Rect2(16, 4, 300, 34), Stones.item(chest_id).name, 20, C.ORANGE)
	title.add_theme_font_override("font", S.SERIF)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	close_button = shop._button(frame, Rect2(626, 7, 100, 28), "Đóng", 14)
	close_button.pressed.connect(close)
	_build_ring()
	_build_side()
	hide()


func _build_ring() -> void:
	board = shop._panel(frame, Rect2(14, 50, 408, 360), Color("#3a1f0c"), C.CARD_EDGE, 8)
	board.draw.connect(_draw_stage)
	for slot in Chest.table(chest_id).get("slots", 18):
		var tile := Panel.new()
		tile.position = RING_ORIGIN + _cell(slot) * (TILE + Vector2(GAP, GAP))
		tile.size = TILE
		tile.pivot_offset = TILE * 0.5
		tile.focus_mode = Control.FOCUS_ALL
		tile.mouse_filter = Control.MOUSE_FILTER_STOP
		tile.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		tile.draw.connect(_draw_tile.bind(tile, slot))
		tile.mouse_entered.connect(_show_slot.bind(slot))
		tile.focus_entered.connect(_show_slot.bind(slot))
		tile.mouse_exited.connect(_show_rules)
		tile.focus_exited.connect(func() -> void: tile.queue_redraw())
		board.add_child(tile)
		tiles.append(tile)
	stage_label = shop._label(board, Rect2(88, 214, 232, 22), "", 14, C.CREAM)
	stage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	open_button = shop._button(board, Rect2(84, 240, 240, 34), "Mở rương", 16, C.ORANGE)
	open_button.add_theme_font_override("font", S.SERIF)
	open_button.pressed.connect(_press_open)
	won_strip = shop._panel(frame, Rect2(14, 418, 408, 58), C.PAPER, C.PAPER_EDGE, 8)
	var heading: Label = shop._label(won_strip, Rect2(8, 0, 60, 58), "Đã\nnhận", 13, C.PAPER_MUTED)
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for index in Chest.max_spins(chest_id):
		var tile: Panel = shop._panel(won_strip, Rect2(66 + index * 42, 9, 40, 40), C.ICON_PLATE, C.PAPER_EDGE, 6)
		tile.mouse_filter = Control.MOUSE_FILTER_PASS
		tile.pivot_offset = tile.size * 0.5
		tile.draw.connect(_draw_won.bind(tile, index))
		won_tiles.append(tile)


func _build_side() -> void:
	track = shop._panel(frame, Rect2(434, 50, 292, 84), C.WOOD_DARK, C.CARD_EDGE, 6)
	track.draw.connect(_draw_track)
	keys_label = shop._label(frame, Rect2(434, 138, 292, 24), "", 14, C.CREAM)
	spin_button = shop._button(frame, Rect2(434, 164, 292, 46), "Quay", 19, C.ORANGE)
	spin_button.add_theme_font_override("font", S.SERIF)
	spin_button.pressed.connect(_press_spin)
	issue_label = shop._label(frame, Rect2(434, 212, 292, 36), "", 12, C.MUTED)
	issue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	buy_keys = shop._button(frame, Rect2(434, 250, 292, 34), "", 14)
	buy_keys.pressed.connect(func() -> void: buy_requested.emit({Chest.key_of(chest_id): _keys_to_buy()}))
	end_button = shop._button(frame, Rect2(434, 290, 292, 28), "", 13, C.CARD_FILL, C.CREAM, C.CARD_EDGE)
	end_button.pressed.connect(_press_end)
	var info: Panel = shop._panel(frame, Rect2(434, 326, 292, 150), C.PAPER, C.PAPER_EDGE, 8)
	info_title = shop._label(info, Rect2(10, 4, 272, 24), "", 15, C.PAPER_INK)
	info_title.add_theme_font_override("font", S.SERIF)
	info_body = shop._label(info, Rect2(10, 30, 272, 114), "", 13, C.PAPER_INK)
	info_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## Grid cell of ring slot `slot`, clockwise from the top left: top row, right column, bottom row
## right to left, left column upwards.
func _cell(slot: int) -> Vector2:
	var right := COLUMNS + ROWS - 2
	var bottom := right + COLUMNS
	if slot < COLUMNS:
		return Vector2(slot, 0)
	if slot < right:
		return Vector2(COLUMNS - 1, slot - COLUMNS + 1)
	if slot < bottom:
		return Vector2(COLUMNS - 1 - (slot - right), ROWS - 1)
	return Vector2(0, ROWS - 1 - (slot - bottom))


# --- Show and refresh -------------------------------------------------------------------------

func open_view(data: Dictionary) -> void:
	profile = data
	_light = -1
	_path.clear()
	_landing = {}
	_won = _state_won()
	_chances = _current_chances()
	refresh()
	show()
	for tile in tiles:
		tile.scale = Vector2.ONE
	_focus_main()


func close() -> void:
	if not _path.is_empty():
		_land()
	hide()
	shop.fortune_closed()


## Escape skips the light first, then closes.
func escape() -> void:
	if not _path.is_empty():
		_land()
	else:
		close()


func is_spinning() -> bool:
	return not _path.is_empty()


func refresh(data := {}) -> void:
	if not data.is_empty():
		profile = data
	var state := Chest.state(profile)
	_sample = state.is_empty()
	var ring: Array = state.get("ring", []) if not _sample else _sample_ring()
	var lines := Chest.rewards(chest_id)
	_lines.clear()
	for index: Variant in ring:
		_lines.append(lines[int(index)])
	if _path.is_empty():
		_won = _state_won()
		_chances = _current_chances()
	var active := Chest.is_active(profile)
	var key := Chest.key_of(chest_id)
	var have := Stones.count(profile, key)
	var chests := Stones.count(profile, chest_id)
	var spins := int(state.get("spins", 0))
	# Middle of the ring.
	open_button.visible = not active
	if active:
		stage_label.text = "Còn %d lượt quay" % (Chest.max_spins(chest_id) - spins)
	elif chests > 0:
		stage_label.text = "Đang có %d rương" % chests if _sample else "Đã quay đủ %d lượt" % spins
		open_button.text = "Mở rương" if _sample else "Mở rương mới · còn %d" % chests
	else:
		stage_label.text = "Đã quay đủ %d lượt" % spins if not _sample else "Chưa có rương"
		open_button.text = "Mua rương · %s" % _price(chest_id, 1)
	# Right column.
	keys_label.text = "%s: %d" % [Stones.item(key).name, have]
	if not _path.is_empty():
		spin_button.text = "Bỏ qua"
		spin_button.disabled = false
	else:
		spin_button.text = "Quay · %d chìa" % Chest.next_cost(profile) if active else "Quay"
		spin_button.disabled = not Chest.spin_problem(profile).is_empty()
	issue_label.text = Chest.spin_problem(profile) if not _sample and _path.is_empty() else \
		("Mở rương để có vòng 18 ô." if _sample else "")
	var amount := _keys_to_buy()
	buy_keys.text = "Mua %d chìa · %s" % [amount, _price(key, amount)]
	var issue := Shop.problem(profile, {key: amount}, shop.day)
	buy_keys.disabled = not issue.is_empty()
	buy_keys.tooltip_text = issue
	end_button.visible = active
	end_button.disabled = not _path.is_empty()
	if not _confirm_end:
		end_button.text = "Kết thúc sớm"
	for index in range(won_tiles.size()):
		won_tiles[index].visible = index < _won.size()
		won_tiles[index].queue_redraw()
	if _landing.is_empty():
		_show_rules()
	for tile in tiles:
		tile.modulate.a = 0.4 if _sample else 1.0
		tile.focus_mode = Control.FOCUS_NONE if _sample else Control.FOCUS_ALL
		tile.queue_redraw()
	board.queue_redraw()
	track.queue_redraw()


func _state_won() -> Array:
	var won: Array = []
	for slot: Variant in Chest.state(profile).get("won", []):
		won.append(int(slot))
	return won


func _current_chances() -> Dictionary:
	var chances := {}
	if not Chest.is_active(profile):
		return chances
	for slot in Chest.remaining(profile):
		chances[slot] = Chest.chance(profile, slot)
	return chances


## A fixed ring to show, faded, before any chest is open: what a ring looks like.
func _sample_ring() -> Array[int]:
	var rng := RandomNumberGenerator.new()
	rng.seed = 18
	return Chest.draw_ring(chest_id, rng)


## Keys the next spin still lacks, or one.
func _keys_to_buy() -> int:
	var need := Chest.next_cost(profile) - Stones.count(profile, Chest.key_of(chest_id))
	return clampi(need, 1, Shop.MAX_STACK)


func _price(id: String, amount: int) -> String:
	return "%d %s" % [Shop.price(id, shop.day) * amount, Shop.CURRENCY_NAMES[Shop.currency(id)]]


func _focus_main() -> void:
	if not open_button.visible:
		(spin_button if not spin_button.disabled else buy_keys).grab_focus()
	else:
		open_button.grab_focus()


# --- Actions --------------------------------------------------------------------------------------

func _press_open() -> void:
	_confirm_end = false
	if Stones.count(profile, chest_id) < 1:
		buy_requested.emit({chest_id: 1})
		return
	var issue := Chest.open_problem(profile, chest_id)
	if not issue.is_empty():
		issue_label.text = issue
		return
	var result := Chest.open(chest_id, Profile.new_id())
	profile = Profile.load_profile()
	_landing = {}
	refresh()
	if result != OK:
		issue_label.text = "Chưa mở được rương. Thử lại."
		return
	# The ring deals in clockwise.
	for index in range(tiles.size()):
		var tile := tiles[index]
		tile.scale = Vector2(0.3, 0.3)
		tile.modulate.a = 0.0
		var tween := tile.create_tween().set_parallel()
		tween.tween_property(tile, "scale", Vector2.ONE, 0.2).set_delay(index * 0.025) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(tile, "modulate:a", 1.0, 0.12).set_delay(index * 0.025)
	profile_changed.emit(profile)
	_focus_main()


## Quay saves the spin first, then the light runs around the slots still in play and slows onto
## the won one. Pressing again (or Escape) skips to the result.
func _press_spin() -> void:
	_confirm_end = false
	if not _path.is_empty():
		_land()
		return
	var was_open := not _won.is_empty()
	var issue := Chest.spin_problem(profile)
	if not issue.is_empty():
		issue_label.text = issue
		return
	var receipt := Profile.new_id()
	var result := Chest.spin(receipt)
	profile = Profile.load_profile()
	if result != OK:
		refresh()
		issue_label.text = "Chưa quay được. Thử lại."
		return
	_landing = Chest.spun(profile, receipt)
	var target := int(_landing.slot)
	var open: Array[int] = []
	for slot in range(tiles.size()):
		if slot not in _won:
			open.append(slot)
	var start := maxi(0, open.find(_light))
	var offset := (open.find(target) - start + open.size()) % open.size()
	var steps := offset
	while steps < MIN_STEPS:
		steps += open.size()
	_path.clear()
	_delays.clear()
	for step in range(1, steps + 1):
		_path.append(open[(start + step) % open.size()])
		var t := float(step) / steps
		_delays.append(lerpf(STEP_FAST, STEP_SLOW, t * t * t))
	_step_left = 0.0
	if not was_open:
		_pop = 0.0
	refresh()
	profile_changed.emit(profile)
	spin_button.grab_focus()


func _process(delta: float) -> void:
	if _pop >= 0.0 and visible:
		_pop += delta
		if _pop >= S.LID_POP:
			_pop = -1.0
		board.queue_redraw()
	if _path.is_empty() or not visible:
		return
	_step_left -= delta
	while _step_left <= 0.0 and not _path.is_empty():
		_light = _path.pop_front()
		_step_left += _delays.pop_front()
		for tile in tiles:
			tile.queue_redraw()
	if _path.is_empty():
		_land()


## The light stops: the slot is marked won, its prize pops into Đã nhận, the chances update.
func _land() -> void:
	if _landing.is_empty():
		return
	_path.clear()
	_delays.clear()
	var slot := int(_landing.slot)
	_light = slot
	refresh()
	var tile := tiles[slot]
	tile.scale = Vector2(1.25, 1.25)
	tile.create_tween().tween_property(tile, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK) \
		.set_ease(Tween.EASE_OUT)
	var strip := won_tiles[mini(_won.size(), won_tiles.size()) - 1]
	strip.scale = Vector2(0.4, 0.4)
	strip.create_tween().tween_property(strip, "scale", Vector2.ONE, 0.22).set_delay(0.1) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var line := Chest.line_at(profile, slot)
	info_title.text = "Trúng: " + _reward_name(line)
	info_body.text = "Bậc %s." % TIERS.get(line.get("tier", ""), "")
	if _landing.has("refund"):
		info_body.text += " Đã có món này, đổi thành %d Vàng." % int(_landing.refund)
	else:
		info_body.text += " Đã vào kho."
	if not Chest.is_active(profile):
		info_body.text += "\nĐã quay đủ %d lượt." % Chest.max_spins(chest_id)
	_landing = {}
	_focus_main()


## Ending early drops the spins not taken; the first press asks, the second ends.
func _press_end() -> void:
	if not _confirm_end:
		_confirm_end = true
		var left := Chest.max_spins(chest_id) - int(Chest.state(profile).get("spins", 0))
		end_button.text = "Bấm lại để bỏ %d lượt còn lại" % left
		return
	_confirm_end = false
	Chest.close()
	profile = Profile.load_profile()
	_light = -1
	refresh()
	profile_changed.emit(profile)
	_focus_main()


# --- Info card ------------------------------------------------------------------------------------

func _show_rules() -> void:
	if not is_instance_valid(info_title):
		return
	info_title.text = "Cách quay"
	info_body.text = "Mở 1 rương được vòng 18 ô, ít nhất 2 ô Hiếm. Lượt thứ k cần k chìa, tối đa %d lượt. " \
		% Chest.max_spins(chest_id) + "Ô đã trúng rời vòng. Số % trên ô là tỉ lệ của lượt kế tiếp."


func _show_slot(slot: int) -> void:
	tiles[slot].queue_redraw()
	if slot >= _lines.size() or not _path.is_empty():
		return
	var line: Dictionary = _lines[slot]
	info_title.text = _reward_name(line)
	var tier: String = TIERS.get(line.get("tier", ""), "")
	if _sample:
		info_body.text = "Bậc %s. Vòng mẫu: mở rương để có vòng của bạn." % tier
	elif slot in _won:
		info_body.text = "Bậc %s. Đã trúng ở rương này." % tier
	else:
		info_body.text = "Bậc %s. Lượt kế tiếp: %s." % [tier, _percent(_chances.get(slot, 0.0))]
	if line.id not in [LootBox.GOLD, LootBox.BOUND, LootBox.XP] and not Shop.is_stack(line.id) and Shop.owned(profile, line.id):
		info_body.text += "\nĐã có: trúng sẽ đổi %d Vàng." % int(Chest.table(chest_id).get("refund_gold", 0))


func _reward_name(line: Dictionary) -> String:
	var count := int(line.get("count", 1))
	match line.get("id", ""):
		LootBox.GOLD:
			return "%d Vàng" % count
		LootBox.BOUND:
			return "%d Xu khóa" % count
		LootBox.XP:
			return "%d kinh nghiệm" % count
	var name: String = shop._name(line.id)
	return name if count == 1 else "%s ×%d" % [name, count]


func _percent(chance: float) -> String:
	return ("%.1f" % chance).trim_suffix(".0").replace(".", ",") + "%"


# --- Drawing --------------------------------------------------------------------------------------

## Stage in the middle of the ring with the chest: closed while waiting, open while the light runs
## and after a win.
func _draw_stage() -> void:
	var middle := RING_ORIGIN + Vector2(188, 116)
	board.draw_circle(middle, 58, Color("#5a3112"))
	board.draw_circle(middle, 40, Color("#7a4218"))
	var dim := _sample and Stones.count(profile, chest_id) == 0
	var opened := S.lid_open(is_spinning() or not _won.is_empty(), _pop)
	if not S.box_sprite(board, chest_id, middle, 110, opened, dim, S.lid_scale(_pop)):
		S.material(board, middle, 30, chest_id, Stones.item(chest_id).color, dim)


func _draw_tile(tile: Panel, slot: int) -> void:
	if slot >= _lines.size():
		return
	var line: Dictionary = _lines[slot]
	var rare := Chest.is_rare(line)
	var won := slot in _won
	var bounds := Rect2(Vector2.ZERO, TILE)
	if slot == _light and not _sample:
		tile.draw_style_box(shop._box(Color(C.ORANGE, 0.35), Color.TRANSPARENT, 10, 0), bounds.grow(4))
	tile.draw_style_box(shop._box(RARE_FILL if rare else C.ICON_PLATE, C.SALE if rare else C.PAPER_EDGE, 6,
		2 if rare else 1), bounds)
	_draw_reward(tile, line, Vector2(28, 21), Vector2(30, 30))
	var font := ThemeDB.fallback_font
	var count := int(line.get("count", 1))
	if count > 1:
		var amount := str(count) if line.id in [LootBox.GOLD, LootBox.BOUND, LootBox.XP] else "×%d" % count
		tile.draw_string(font, Vector2(2, 14), amount, HORIZONTAL_ALIGNMENT_RIGHT, TILE.x - 5, 11, C.PAPER_INK)
	if rare:
		_draw_star(tile, Vector2(9, 9), 6.0)
	if won:
		tile.draw_style_box(shop._box(Color(0.09, 0.04, 0.01, 0.62), Color.TRANSPARENT, 6, 0), bounds)
		tile.draw_polyline(PackedVector2Array([Vector2(17, 29), Vector2(25, 37), Vector2(40, 20)]), C.GOOD, 4.0, true)
	elif _chances.has(slot):
		var band := Rect2(1, 40, TILE.x - 2, 15)
		tile.draw_style_box(shop._box(C.SALE if rare else C.CARD_FILL, Color.TRANSPARENT, 5, 0), band)
		tile.draw_string(font, Vector2(1, 52), _percent(_chances.get(slot, 0.0)), HORIZONTAL_ALIGNMENT_CENTER,
			TILE.x - 2, 12, C.CREAM)
	if slot == _light and not _sample:
		tile.draw_style_box(shop._box(Color.TRANSPARENT, C.ORANGE, 7, 3), bounds.grow(2))
	if tile.has_focus():
		tile.draw_style_box(shop._box(Color.TRANSPARENT, Color("#fff2a8"), 7, 2), bounds.grow(3))


func _draw_won(tile: Panel, index: int) -> void:
	if index >= _won.size():
		return
	var slot := int(_won[index])
	if slot >= _lines.size():
		return
	var line: Dictionary = _lines[slot]
	if Chest.is_rare(line):
		tile.draw_style_box(shop._box(RARE_FILL, C.SALE, 6, 2), Rect2(Vector2.ZERO, tile.size))
	_draw_reward(tile, line, Vector2(20, 18), Vector2(24, 24))
	var count := int(line.get("count", 1))
	if count > 1:
		tile.draw_string(ThemeDB.fallback_font, Vector2(0, 37), str(count), HORIZONTAL_ALIGNMENT_RIGHT, 37, 10,
			C.PAPER_INK)
	tile.tooltip_text = _reward_name(line)


func _draw_reward(canvas: CanvasItem, line: Dictionary, center: Vector2, bounds: Vector2) -> void:
	var radius := minf(bounds.x, bounds.y) * 0.36
	match line.get("id", ""):
		LootBox.GOLD:
			S.coin(canvas, center, "gold", radius)
		LootBox.BOUND:
			S.coin(canvas, center, "bound", radius)
		LootBox.XP:
			canvas.draw_circle(center, radius, XP_FILL, true, -1, true)
			canvas.draw_arc(center, radius - 1.0, 0, TAU, 24, XP_EDGE, 1.5, true)
			var font := ThemeDB.fallback_font
			var points := maxi(8, roundi(radius * 0.7))
			canvas.draw_string(font, center + Vector2(-radius, points * 0.36), "EXP", HORIZONTAL_ALIGNMENT_CENTER,
				radius * 2, points, XP_EDGE)
		_:
			shop._draw_art(canvas, line.id, center, bounds)


func _draw_star(canvas: CanvasItem, center: Vector2, radius: float) -> void:
	var points := PackedVector2Array()
	for index in 10:
		var angle := -PI / 2 + index * PI / 5
		points.append(center + Vector2(cos(angle), sin(angle)) * (radius if index % 2 == 0 else radius * 0.45))
	canvas.draw_colored_polygon(points, C.SALE)


## Eight turns, each with its key cost: done ones ticked, the next one lit.
func _draw_track() -> void:
	var font := ThemeDB.fallback_font
	var state := Chest.state(profile)
	var spins := int(state.get("spins", 0))
	var limit := Chest.max_spins(chest_id)
	var heading := "Chưa mở rương"
	if Chest.is_active(profile):
		var rest := 0
		for k in range(spins + 1, limit + 1):
			rest += k
		heading = "Lượt %d/%d · quay hết cần %d chìa" % [spins + 1, limit, rest]
	elif not state.is_empty():
		heading = "Đã quay đủ %d lượt" % limit
	track.draw_string(font, Vector2(10, 20), heading, HORIZONTAL_ALIGNMENT_LEFT, 272, 13, C.CREAM)
	for index in limit:
		var k := index + 1
		var pip := Rect2(10 + index * 35, 32, 30, 30)
		var done := k <= spins
		var next := k == spins + 1 and Chest.is_active(profile)
		var fill: Color = C.ORANGE.darkened(0.25) if done else (C.CREAM if next else C.WOOD)
		track.draw_style_box(shop._box(fill, C.ORANGE if next else C.CARD_EDGE, 6, 2 if next else 1), pip)
		if done:
			track.draw_polyline(PackedVector2Array([pip.position + Vector2(8, 15), pip.position + Vector2(13, 21),
				pip.position + Vector2(23, 9)]), C.WOOD_DARK, 3.0, true)
		else:
			track.draw_string(font, pip.position + Vector2(0, 21), str(k), HORIZONTAL_ALIGNMENT_CENTER, 30, 15,
				C.PAPER_INK if next else C.MUTED)
	track.draw_string(font, Vector2(10, 78), "Số trên ô là số chìa của lượt", HORIZONTAL_ALIGNMENT_LEFT, 272, 11,
		C.MUTED)
