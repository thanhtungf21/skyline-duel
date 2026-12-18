extends Control
## Waiting room before a match (SD-02 room rework, docs/design/room-rework.md). Since the
## 2026-12-15 concept the seats take ~70% of the width in one row of four tall cards, as in Gunny;
## the map and rules shrink to a strip under the seats, the bag keeps the right column and the main
## button is a square in the lower right corner, beside the lobby dock. Rules live in `ui/room_state.gd`.
## Local build: P1 hosts; in Khiêu chiến P2 is the guest on the same machine with its own Chuẩn bị
## button, in Trận đơn P2 is the opponent the simulated search finds.

const UI = preload("res://ui/duel_ui.gd")
const Kit = preload("res://ui/room_kit.gd")
const Bag = preload("res://ui/equipment.gd")
const Room = preload("res://ui/room_state.gd")
const Maps = preload("res://battle/duel_map.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Stage = preload("res://equipment/figure_stage.gd")
const GearRank = preload("res://equipment/gear_rank.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Rules = preload("res://battle/match_rules.gd")
const ItemIcon = preload("res://ui/item_icon.gd")
const PlayerMenu = preload("res://ui/player_menu.gd")
const Coins = preload("res://ui/player_ui.gd")
## The room sits inside the lobby building the player clicked: the backdrop is the lobby map,
## zoomed on that building and blurred, so only its colours show around the wooden frame.
const LOBBY_MAP = preload("res://art/lobby_map.webp")
const LOBBY_DATA := "res://ui/lobby_map.json"  # building rects in its 960×540 frame
const BACKDROP_ZOOM := 2.2
const BACKDROP_BLUR := 10  # shrink factor before scaling back up
const ARENAS := [preload("res://battle/wind_temple.tscn"), preload("res://battle/skytrain.tscn")]
const PREVIEWS := [preload("res://battle/wind_temple_art.gd"), preload("res://battle/skytrain_art.gd")]
const NAMES := Maps.NAMES
const SHORT_NAMES := Maps.SHORT_NAMES
const SUBTITLES := ["Hai đỉnh · Cổng chắn giữa", "Năm toa · Rơi khe là thua"]
## Card pixels a map preview moves up so its ground clears the caption (the train sits low in its field).
const PREVIEW_LIFT := {Maps.Id.SKYTRAIN: 22.0}
## Map buttons in the room, left to right then top to bottom.
const MAP_ORDER := [Maps.Id.WIND_TEMPLE, Maps.Id.SKYTRAIN]
const MAP_TIPS := [
	"Cổng giữa chặn lối đi. Bắn vòng qua mái cổng, khoét thủng cầu để đối thủ rơi.",
	"Toa giữa cao nhất, leo dốc hai đầu để lên. Khoét mép toa đối thủ để họ rơi xuống khe."
]

## Mode values match `Room.Kind` and what the arena passes back.
enum Mode { SINGLE, PRACTICE, CHALLENGE }
const MODE_TITLES := ["Trận đơn", "Phòng tập", "Khiêu chiến"]
const MODE_SUBTITLES := ["1v1 · ghép trận", "Bắn bia", "1v1 cùng máy"]
## Tabs left to right.
const TAB_ORDER := [Mode.SINGLE, Mode.CHALLENGE, Mode.PRACTICE]
const SHOP_ITEMS := [Rules.Item.FREEZE, Rules.Item.TELEPORT, Rules.Item.NUCLEAR, Rules.Item.WIND, Rules.Item.RAGE_UP]
const ITEM_TITLES := {Rules.Item.FREEZE: "Băng", Rules.Item.TELEPORT: "Bay", Rules.Item.NUCLEAR: "Hạt nhân",
	Rules.Item.WIND: "Đổi gió", Rules.Item.RAGE_UP: "Kích nộ"}
## The shop is a grid of SHOP_COLUMNS 56×64 buttons; a fourth item (Đổi gió, GM-8b) starts a second row and
## the wallet line moves down with it, so names keep their 13 px size.
const SHOP_COLUMNS := 3
const SHOP_ROW := 72
const TURN_SECONDS := Rules.AIM_TICKS * Rules.STEP
## The turn clock is a fixed match rule, shown as a read-only line rather than a choice.
const TURN_TEXT := "Thời gian:  %d giây/lượt · cố định"
## No weapon worn: the caption names the problem, the hint line says where the weapon is equipped.
const NO_WEAPON := "Chưa trang bị vũ khí · trang bị trong Túi"
const NO_WEAPON_HELP := "Bấm Túi ở góc dưới,\nchọn vũ khí rồi bấm Trang bị"
const BAG_SLOTS := 3
## Not enough gold for the bags this mode carries: Bắt đầu locks, the caption gives the numbers and
## the hint line says how to fix it. The wallet is only charged when the match loads.
const NO_GOLD := "Thiếu vàng · cần %d, ví có %d"
const NO_GOLD_HELP := "Bấm ô trong túi để bỏ bớt món,\nmỗi món %d vàng"
const NO_GOLD_KEPT := "Không đủ vàng · ví giữ nguyên"

## Window layout (window coordinates, 928×512 at 16,14). Concept 2026-12-15: seats ~70% of the
## screen width, bag ~24%, the map and rules strip under the seats, the dock and main button below.
const WINDOW := Rect2(16, 14, 928, 512)
const SEAT_PANE := Rect2(8, 52, 674, 290)
const ROOM_PANE := Rect2(8, 350, 674, 70)
const BAG_PANE := Rect2(690, 52, 228, 368)
const CTA := Rect2(806, 428, 112, 74)
## Seat cards inside the seat pane: one row of four, seats 0–1 are Đội Xanh, 2–3 Đội Cam. Khiêu
## chiến leaves room for the team chips above the cards; Phòng tập puts the range card after the host.
const SEAT_W := 158.0
const SEAT_STEP := 166.0
const GRID_SEATS := [Rect2(10, 60, 158, 222), Rect2(176, 60, 158, 222), Rect2(342, 60, 158, 222),
	Rect2(508, 60, 158, 222)]
const ROOM_SEATS := [Rect2(10, 34, 158, 248), Rect2(176, 34, 158, 248), Rect2(342, 34, 158, 248),
	Rect2(508, 34, 158, 248)]
## Map and rules strip: thumbnail on the left, map name and turn clock beside it, the choices on the right.
const THUMB := Rect2(6, 6, 120, 58)
const CHOICES_X := 348.0
## Inside a card: the figure fills the width above the name and stats; the worn weapon is a small
## badge in the lower right corner (changed in the bag, opened from the dock below).
const WEAPON_BADGE := Vector2(28, 28)
const CARD_EDGE := 6.0
const CARD_FOOT := 40.0
## Seat figure size: the largest that fits below the role tag and P2's buttons (about 63% of the card;
## Gunny ~75%, concept 2026-12-15 ~73%; larger hides the hat behind the tag), then FIGURE_SHARE of it.
const FIGURE_HEADROOM := 16.0
const FIGURE_MAX_SCALE := 3.2
## Share of that fit actually drawn: figure and its weapon-rank Nimbus shrink together (playtest
## 2026-12-15: the +12 ring looked too big in the room; approved at 85% on 2026-12-16).
const FIGURE_SHARE := 0.85
const HOST_TAG := Vector2(86, 20)  # crown + "Chủ phòng"
const READY_TAG := Vector2(96, 20)  # tick + "Đã chuẩn bị"
## Footer, window coordinates: the six-tile dock of the lobby on the left, then the caption and the
## help for a locked Bắt đầu right-aligned beside the square main button. P2's own buttons sit on P2's
## seat card in Khiêu chiến (2026-12-15).
const DOCK_ORIGIN := Vector2(40, 444)  # screen position of the Nhân vật tile
const FOOT_X := 462.0  # right of the dock's last tile (screen x 468)
## P2's hot-seat buttons on its card: Đổi đội top left, Chuẩn bị top right where the ready tag goes.
const SWITCH_RECT := Rect2(CARD_EDGE, CARD_EDGE, 52, 22)
const GUEST_READY_RECT := Rect2(SEAT_W - CARD_EDGE - 92, CARD_EDGE, 92, 22)

var mode := Mode.SINGLE
var duel_items_enabled := true
var fair_mode := false
## Weapon rank tier per fighter for the light under the figure. Only the player's own weapon has a
## rank; fair duels ignore enhancement, so they show none.
var rank_tiers: Array[int] = [0, 0]
var selected_map := Maps.DEFAULT_MAP
var fighter_loadouts: Array[Dictionary] = []
## Slots each seat hides on its figure (Túi · Ẩn); P2 has no bag and hides nothing.
var fighter_hidden: Array[PackedStringArray] = [PackedStringArray(), PackedStringArray()]
var purchased_loadouts: Array = [[], []]
var state: Room

## Pose rigs, one per player.
var rigs: Array[Rig] = []
var mode_buttons: Array[Button] = []
var room_title: Label
var room_subtitle: Label
var seat_header: Label
var seat_hint: Label
var team_chips: Array[Label] = []
var seat_cards: Array[Panel] = []
var guest_ready_button: Button
var range_card: Panel
var toast: Label
var map_card: Panel
var map_art: Array[Node2D] = []
var mystery: Label
var map_title: Label
var map_tip: Label
var map_buttons := {}
var info_rows: Array[Label] = []
var fair_row: Control
var fair_buttons: Array[Button] = []
var versus: Control
var count_label: Label
var clock_label: Label
var clock_caption: Label
var bag_title: Label
var purchase_seat := 0
var purchase_seat_buttons: Array[Button] = []
var setup: Control
var purchase_buttons: Array[Button] = []
var purchase_shop_buttons: Array[Button] = []
var bag_count_label: Label
var wallet_label: Label
var purchase_status: Label
var practice_note: Label
var bag_lock: Panel
var bag_lock_text: Label
var switch_team_button: Button
var hint_label: Label
## Lobby dock and its pages (bag, shop, forge, character) opened over the room.
var player_menu: PlayerMenu
var play_button: Button
var play_caption: Label
var _launching := false
var _last_phase := Room.Phase.WAITING
var _last_second := -1
var _last_ready := false
var _last_guest_seat := -1


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# P1 fights with the weapon worn in the bag, P2 has no bag and takes Sấm Sét (2026-12-14). The
	# room has no weapon picker: with no weapon worn, Bắt đầu stays locked (`_weapon_problem`).
	fighter_loadouts = [Profile.loadout(Profile.load_profile()), Catalog.starter(1)]
	fighter_loadouts[1].weapon = Catalog.DEMO_DEFAULT_WEAPON
	for index in range(fighter_loadouts.size()):
		fighter_loadouts[index] = Catalog.demo_loadout(Catalog.playable_loadout(fighter_loadouts[index]))
	fighter_hidden[0] = Profile.hidden_slots(Profile.load_profile())
	for player in 2:
		rigs.append(Rig.new(Catalog.fitting_look(fighter_loadouts[player]), UI.PLAYERS[player], player * 1.3))
		rigs[player].hidden = fighter_hidden[player]
	state = Room.new(mode as Room.Kind)
	var window := Kit.window(self, WINDOW)
	_build_header(window)
	_build_seats(Kit.pane(window, SEAT_PANE))
	_build_middle(Kit.pane(window, ROOM_PANE))
	_build_bag(Kit.pane(window, BAG_PANE))
	_build_footer(window)
	player_menu = PlayerMenu.new()
	player_menu.compact = true
	player_menu.dock_origin = DOCK_ORIGIN
	player_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	player_menu.page_changed.connect(_menu_page_changed)
	add_child(player_menu)
	state.changed.connect(_refresh)
	_set_fair_mode(fair_mode)
	_select_mode(mode)
	play_button.grab_focus()


func _process(delta: float) -> void:
	for rig in rigs:
		rig.advance(delta)
	for card in seat_cards:
		card.queue_redraw()
	if state.busy() and not _launching:
		if state.tick(delta):
			_launch()
		else:
			_refresh_clock()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo() or menu_open():
		return
	if event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if state.phase == Room.Phase.SEARCHING:
			state.cancel()
		elif not state.busy():
			_return_to_lobby()
	elif event.keycode in [KEY_ENTER, KEY_KP_ENTER] and _enter_reaches_room():
		get_viewport().set_input_as_handled()
		_on_main_pressed()


## Enter belongs to the room when nothing has focus, and also when the focused Bắt đầu is locked:
## a locked button swallows nothing, so the room answers with the reason instead of staying silent.
func _enter_reaches_room() -> bool:
	var focus := get_viewport().gui_get_focus_owner()
	return focus == null or (focus == play_button and play_button.disabled)


## True while a dock page (bag, shop, forge, character) covers the room.
func menu_open() -> bool:
	return player_menu != null and player_menu.current_page != "home"


## A dock page closed: the bag may have changed the weapon or the look, the shop the wallet.
func _menu_page_changed(page: String) -> void:
	if page != "home" or play_button == null:
		return
	fighter_loadouts[0] = Catalog.demo_loadout(Catalog.playable_loadout(Profile.loadout(Profile.load_profile())))
	rigs[0] = Rig.new(Catalog.fitting_look(fighter_loadouts[0]), UI.PLAYERS[0], 0.0)
	fighter_hidden[0] = Profile.hidden_slots(Profile.load_profile())
	rigs[0].hidden = fighter_hidden[0]
	_refresh_levels()
	_refresh()
	if get_viewport().gui_get_focus_owner() == null:
		play_button.grab_focus()


# --- Build ----------------------------------------------------------------------------------------

func _build_header(window: Panel) -> void:
	var back := Kit.button(window, Rect2(12, 12, 86, 32), "‹ Sảnh", "cream", 15)
	back.set("accessibility_name", "Về Sảnh")
	back.tooltip_text = "Về Sảnh (Esc)"
	back.pressed.connect(_return_to_lobby)
	room_title = Kit.outlined(window, Rect2(110, 9, 200, 38), "", 24, Bag.BAG_CREAM, 6)
	room_title.add_theme_font_override("font", Kit.SERIF)
	room_subtitle = Kit.outlined(window, Rect2(300, 12, 220, 32), "", 14, Kit.WHITE, 4)
	for index in TAB_ORDER.size():
		var tab_mode: int = TAB_ORDER[index]
		var tab := Kit.button(window, Rect2(526 + index * 132, 12, 124, 32), MODE_TITLES[tab_mode], "gold", 15)
		tab.toggle_mode = true
		tab.set("accessibility_name", "Loại phòng · " + MODE_TITLES[tab_mode])
		_lit_when_pressed(tab, "red")
		tab.draw.connect(_draw_rule_tick.bind(tab))
		tab.pressed.connect(_select_mode.bind(tab_mode))
		mode_buttons.append(null)
	# Index the tabs by mode value so callers and tests can use `mode_buttons[mode]`.
	var tabs := window.get_children().filter(func(node: Node) -> bool: return node is Button and node.toggle_mode)
	for index in TAB_ORDER.size():
		mode_buttons[TAB_ORDER[index]] = tabs[index]


func _build_seats(pane: Panel) -> void:
	seat_header = Kit.heading(pane, Rect2(10, 6, 200, 24), "")
	seat_hint = Kit.text(pane, Rect2(330, 6, 334, 24), "", 13, Bag.BAG_MUTED)
	seat_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for team in 2:
		# Each chip spans its team's two cards.
		var chip := Kit.outlined(pane, Rect2(10 + team * SEAT_STEP * 2, 34, SEAT_W + SEAT_STEP, 22),
			Room.TEAM_NAMES[team], 14, Kit.WHITE, 0)
		chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chip.add_theme_stylebox_override("normal", Kit.box(Kit.TEAMS[team], Kit.TEAMS[team].darkened(0.3), 6, 2))
		team_chips.append(chip)
	for seat in Room.SEATS:
		seat_cards.append(_build_seat_card(pane, seat))
	range_card = Kit.panel(pane, Rect2(176, 34, 490, 248), Bag.BAG_SLOT, Bag.BAG_SLOT_EDGE, 10)
	Kit.heading(range_card, Rect2(14, 10, 300, 26), "Tập với bia")
	var tip := Kit.text(range_card, Rect2(14, 44, 460, 190), "", 15, Bag.BAG_MUTED)
	tip.name = "Tip"
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	tip.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	guest_ready_button = Kit.button(pane, GUEST_READY_RECT, "Chuẩn bị", "green", 12)
	guest_ready_button.draw.connect(func() -> void:
		if state.ready[Room.GUEST]:
			_draw_tick(guest_ready_button, Vector2(11, guest_ready_button.size.y * 0.5), 6.0, Kit.WHITE, Color("#134a22")))
	guest_ready_button.set("accessibility_name", "P2 chuẩn bị")
	guest_ready_button.tooltip_text = "P2 chốt vũ khí và đạo cụ. Bấm lại để đổi."
	guest_ready_button.pressed.connect(func() -> void: state.set_ready(Room.GUEST, not state.ready[Room.GUEST]))
	toast = Kit.text(pane, Rect2(170, 252, 334, 26), "", 13, Bag.BAG_CREAM)
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.add_theme_stylebox_override("normal", Kit.box(Bag.BAG_TITLE_BAR, Kit.LIP, 8, 1))
	toast.hide()


func _build_seat_card(pane: Panel, seat: int) -> Panel:
	var card := Kit.panel(pane, GRID_SEATS[seat], Bag.BAG_SLOT, Bag.BAG_SLOT_EDGE, 10)
	card.clip_contents = true
	card.draw.connect(_draw_seat.bind(card, seat))
	var name_label := Kit.text(card, Rect2(8, 0, 142, 20), "", 14)
	name_label.name = "Name"
	var meta := Kit.text(card, Rect2(8, 0, 142, 18), "", 12, Bag.BAG_MUTED)
	meta.name = "Meta"
	# Role tags carry a drawn mark as well as the words, so they read without colour (concept A).
	var host := Kit.text(card, Rect2(Vector2(CARD_EDGE, CARD_EDGE), HOST_TAG), "Chủ phòng", 12)
	host.name = "Host"
	host.mouse_filter = Control.MOUSE_FILTER_PASS
	host.tooltip_text = "Chủ phòng"
	var host_style := Kit.box(Bag.BAG_GOLD, Bag.BAG_GOLD_EDGE, 6, 2)
	host_style.content_margin_left = 20
	host.add_theme_stylebox_override("normal", host_style)
	host.draw.connect(_draw_crown.bind(host))
	var stamp := Kit.outlined(card, Rect2(Vector2(0, CARD_EDGE), READY_TAG), "Đã chuẩn bị", 12, Kit.WHITE, 3,
		Color("#134a22"))
	stamp.name = "Ready"
	stamp.mouse_filter = Control.MOUSE_FILTER_PASS
	stamp.tooltip_text = "Đã chuẩn bị"
	var stamp_style := Kit.box(Bag.BAG_UP, Color("#134a22"), 6, 2)
	stamp_style.content_margin_left = 19
	stamp.add_theme_stylebox_override("normal", stamp_style)
	stamp.draw.connect(func() -> void: _draw_tick(stamp, Vector2(10, stamp.size.y * 0.5), 6.0, Kit.WHITE, Color("#134a22")))
	var weapon := Control.new()
	weapon.name = "Weapon"
	weapon.size = WEAPON_BADGE
	weapon.mouse_filter = Control.MOUSE_FILTER_PASS
	weapon.draw.connect(_draw_weapon_slot.bind(weapon, card))
	card.add_child(weapon)
	var empty := Kit.text(card, Rect2(0, 0, SEAT_W, 222), "", 14, Bag.BAG_MUTED)
	empty.name = "Empty"
	empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	# Open seats take the guest; closed seats reopen. Both are host or guest actions on the seat itself.
	var action := Button.new()
	action.name = "Action"
	action.flat = true
	action.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	action.add_theme_stylebox_override("focus", Kit.box(Color.TRANSPARENT, Bag.BAG_ORANGE, 10, 3))
	(action.get_theme_stylebox("focus") as StyleBoxFlat).draw_center = false
	action.pressed.connect(_seat_pressed.bind(seat))
	card.add_child(action)
	var shut := Kit.button(card, Rect2(104, 6, 48, 22), "Đóng", "cream", 12)
	shut.name = "Close"
	shut.set("accessibility_name", "Đóng ghế %d" % (seat + 1))
	shut.tooltip_text = "Chủ phòng đóng ghế trống"
	shut.pressed.connect(func() -> void: state.toggle_seat(seat))
	return card


func _build_middle(pane: Panel) -> void:
	# Small map thumbnail; Trận đơn shows a "?" until the search finds the map.
	map_card = Kit.panel(pane, THUMB, Color("#9cc8cf"), Kit.OUTLINE, 8)
	map_card.clip_contents = true
	for index in PREVIEWS.size():
		var art: Node2D = PREVIEWS[index].new()
		art.scale = Vector2.ONE * (THUMB.size.x / Maps.WIDTH)
		# PREVIEW_LIFT was measured on a 296 px card; scale it to the thumbnail.
		art.position = Vector2(0, -5 - PREVIEW_LIFT.get(index, 0.0) * THUMB.size.x / 296.0)
		map_card.add_child(art)
		map_art.append(art)
	mystery = Kit.outlined(map_card, Rect2(Vector2.ZERO, THUMB.size), "?", 36, Kit.WHITE, 5, Color("#3c5a64"))
	mystery.add_theme_font_override("font", Kit.SERIF)
	mystery.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	map_title = Kit.text(pane, Rect2(134, 4, 206, 22), "", 15)
	map_tip = Kit.text(pane, Rect2(134, 25, 206, 18), "", 12, Bag.BAG_MUTED)
	var group := ButtonGroup.new()
	for slot in MAP_ORDER.size():
		var id: Maps.Id = MAP_ORDER[slot]
		var cell := Rect2(CHOICES_X + slot * 100, 6, 96, 26)
		var map_button := Kit.button(pane, cell, SHORT_NAMES[id], "teal", 14)
		map_button.toggle_mode = true
		map_button.button_group = group
		map_button.tooltip_text = "%s · %s\nĐổi sân thì P2 chuẩn bị lại." % [NAMES[id], MAP_TIPS[id]]
		map_button.set("accessibility_name", "Sân " + NAMES[id])
		_lit_when_pressed(map_button)
		map_button.draw.connect(_draw_rule_tick.bind(map_button))
		map_button.pressed.connect(_select_map.bind(id))
		map_buttons[id] = map_button
	# Row 0: Trận đơn's match kind on the choices row. Rows 1–2: the turn clock under the map name.
	for row in 3:
		var line := Kit.text(pane, Rect2(134, 44, 206, 20), "", 12)
		info_rows.append(line)
	fair_row = Control.new()
	fair_row.position = Vector2(CHOICES_X, 36)
	pane.add_child(fair_row)
	Kit.text(fair_row, Rect2(0, 0, 96, 28), "Luật chỉ số", 13, Bag.BAG_MUTED)
	var rules := ButtonGroup.new()
	var rule_tips := ["Chỉ số thật: dùng vũ khí đang đeo với cấp, trang bị và cường hóa thật.",
		"Công bằng: dùng vũ khí đang đeo, hai bên cùng chỉ số chuẩn, bỏ qua cường hóa."]
	for index in 2:
		var rule := Kit.button(fair_row, Rect2(100 + index * 100, 0, 96, 28), ["Chỉ số thật", "Công bằng"][index], "teal", 14)
		rule.toggle_mode = true
		rule.button_group = rules
		rule.tooltip_text = rule_tips[index]
		rule.set("accessibility_name", "Luật chỉ số · " + rule.text)
		_lit_when_pressed(rule)
		rule.draw.connect(_draw_rule_tick.bind(rule))
		rule.toggled.connect(func(on: bool) -> void:
			if on and fair_mode != (index == 1):
				_set_fair_mode(index == 1)
				_host_changed_settings("luật chỉ số")
		)
		fair_buttons.append(rule)
	_build_versus(pane)


## Search and countdown take the strip right of the thumbnail: the clock (or the matched map) and
## its caption, the countdown number at the right end.
func _build_versus(pane: Panel) -> void:
	versus = Control.new()
	versus.position = Vector2(134, 0)
	versus.size = Vector2(pane.size.x - 140, pane.size.y)
	pane.add_child(versus)
	clock_label = Kit.heading(versus, Rect2(0, 2, 360, 40), "", 30)
	clock_caption = Kit.text(versus, Rect2(0, 42, 400, 22), "", 13, Bag.BAG_MUTED)
	count_label = Kit.outlined(versus, Rect2(versus.size.x - 80, -4, 70, 74), "", 52, Bag.BAG_ORANGE, 8, Color("#7a3a0a"))
	count_label.add_theme_font_override("font", Kit.SERIF)
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _build_bag(pane: Panel) -> void:
	bag_title = Kit.heading(pane, Rect2(10, 6, 120, 24), "Túi của P1")
	for seat in 2:
		var chip := Kit.button(pane, Rect2(134 + seat * 42, 6, 38, 24), "P%d" % (seat + 1), "teal", 13)
		chip.toggle_mode = true
		chip.set("accessibility_name", "Xem túi P%d" % (seat + 1))
		chip.tooltip_text = "Xem và sửa túi của P%d" % (seat + 1)
		_lit_when_pressed(chip)
		chip.draw.connect(_draw_rule_tick.bind(chip, 6.0))
		chip.pressed.connect(_select_purchase_seat.bind(seat))
		purchase_seat_buttons.append(chip)
	setup = Control.new()
	pane.add_child(setup)
	bag_count_label = Kit.text(setup, Rect2(10, 32, 200, 20), "", 13, Bag.BAG_MUTED)
	for seat in 2:
		for slot in 3:
			var button := Kit.button(setup, Rect2(10 + slot * 64, 54, 56, 50), "+", "slot", 22)
			button.add_theme_color_override("font_color", Color("#b2905f"))
			# Position number in the corner, as concept A (the order the match bar shows them in).
			var number := Kit.text(button, Rect2(5, 2, 14, 14), str(slot + 1), 11, Bag.BAG_MUTED)
			number.name = "Number"
			button.set("accessibility_name", "Ô %d túi P%d" % [slot + 1, seat + 1])
			button.pressed.connect(_remove_purchase.bind(seat, slot))
			var icon := TextureRect.new()
			icon.name = "Icon"
			icon.position = Vector2(9, 6)
			icon.size = Vector2(38, 38)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(icon)
			purchase_buttons.append(button)
	Kit.text(setup, Rect2(10, 110, 200, 20), "Đạo cụ · bấm để thêm", 13, Bag.BAG_MUTED)
	for slot in SHOP_ITEMS.size():
		var item: int = SHOP_ITEMS[slot]
		var button := Kit.button(setup, Rect2(10 + slot % SHOP_COLUMNS * 64, 132 + slot / SHOP_COLUMNS * SHOP_ROW, 56, 64),
			"", "slot", 13)
		button.tooltip_text = "%s · %d vàng · bấm để thêm vào túi đang xem" % [ITEM_TITLES[item], Economy.BATTLE_ITEM_PRICE]
		button.set("accessibility_name", "Thêm %s" % ITEM_TITLES[item])
		button.pressed.connect(_add_purchase.bind(item))
		var icon := ItemIcon.new(item, 30.0)
		icon.position = Vector2(13, 3)
		button.add_child(icon)
		var title := Kit.text(button, Rect2(0, 32, 56, 16), ITEM_TITLES[item], 13)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# Price under the name with the gold coin, as concept A.
		var price := Kit.text(button, Rect2(23, 48, 30, 15), str(Economy.BATTLE_ITEM_PRICE), 12, Bag.BAG_MUTED)
		price.name = "Price"
		price.draw.connect(func() -> void: Coins.coin(price, Vector2(-7, 7.5), "gold", 5.5))
		purchase_shop_buttons.append(button)
	var shop_rows := ceili(SHOP_ITEMS.size() / float(SHOP_COLUMNS))
	var below_shop := 132 + shop_rows * SHOP_ROW
	wallet_label = Kit.text(setup, Rect2(10, below_shop, 208, 20), "", 14)
	purchase_status = Kit.text(setup, Rect2(10, below_shop + 22, 208, 42), "", 12, Bag.BAG_MUTED)
	purchase_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	purchase_status.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	purchase_status.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	purchase_status.tooltip_text = "Ví P1 trả cho cả hai túi khi vào trận. Mỗi ô dùng một lần; không hoàn khi thoát hoặc chơi lại."
	practice_note = Kit.text(pane, Rect2(10, 32, 208, 120), "Phòng tập không mang đạo cụ mua. Bật kỹ năng và đổi gió ngay trong trận.", 14, Bag.BAG_MUTED)
	practice_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	practice_note.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	practice_note.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	bag_lock = Kit.panel(pane, Rect2(6, 32, 216, 330), Color(Bag.BAG_PARCH, 0.78), Color.TRANSPARENT, 8, 0)
	bag_lock.mouse_filter = Control.MOUSE_FILTER_STOP
	bag_lock_text = Kit.text(bag_lock, Rect2(18, 100, 180, 52), "", 13, Bag.BAG_CREAM)
	bag_lock_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bag_lock_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bag_lock_text.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	bag_lock_text.add_theme_stylebox_override("normal", Kit.box(Bag.BAG_TITLE_BAR, Kit.LIP, 8, 1))


func _build_footer(window: Panel) -> void:
	switch_team_button = Kit.button(seat_cards[0].get_parent(), SWITCH_RECT, "Đổi đội", "cream", 12)
	switch_team_button.set("accessibility_name", "P2 đổi đội")
	switch_team_button.tooltip_text = "Đưa P2 sang ghế trống của đội kia"
	switch_team_button.pressed.connect(func() -> void: state.switch_team(Room.GUEST))
	# State of the room on the first line, help for a locked Bắt đầu under it; both end at the button.
	var foot_width := CTA.position.x - 10.0 - FOOT_X
	play_caption = Kit.outlined(window, Rect2(FOOT_X, CTA.position.y + 2, foot_width, 24), "", 14, Kit.WHITE, 4)
	play_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint_label = Kit.outlined(window, Rect2(FOOT_X, CTA.position.y + 28, foot_width, 44), "", 13, Kit.WHITE, 4)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	hint_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	play_button = Kit.button(window, CTA, "", "gold", 21)
	# Square like Gunny's main button: longer labels ("Hủy  00:42", "Vào phòng tập  ›") wrap to two lines.
	play_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	play_button.pressed.connect(_on_main_pressed)
	play_button.draw.connect(_draw_play_lock)


## Toggle choices light up like the shop's chips: teal turns bright teal, the room tabs turn from gold to red.
## Every chosen toggle (room tab, map, stat rule, bag P1/P2) also wears a tick badge on its corner, so
## the choice reads without colour (SD-02 phase 5, grey-scale check).
func _draw_rule_tick(button: Button, radius := 8.0) -> void:
	if not button.button_pressed:
		return
	_draw_tick(button, Vector2(button.size.x - radius * 0.5, radius * 0.4), radius)


## A white disc with a dark tick, or a bare tick in `ink` when `disc` is transparent.
static func _draw_tick(canvas: CanvasItem, center: Vector2, radius: float, disc := Kit.WHITE, ink := Kit.OUTLINE) -> void:
	canvas.draw_circle(center, radius, ink, true, -1, true)
	canvas.draw_circle(center, radius - 1.5, disc, true, -1, true)
	var k := radius / 8.0
	canvas.draw_polyline(PackedVector2Array([center + Vector2(-3.5, 0.0) * k, center + Vector2(-1.0, 2.5) * k,
		center + Vector2(3.5, -2.5) * k]), ink, maxf(1.5, 2.0 * k), true)


## Small crown on the host tag, left of the words.
func _draw_crown(tag: Label) -> void:
	var base := Vector2(5, tag.size.y * 0.5 + 4)
	var crown := PackedVector2Array([base, base + Vector2(0, -7), base + Vector2(3, -4), base + Vector2(5.5, -9),
		base + Vector2(8, -4), base + Vector2(11, -7), base + Vector2(11, 0)])
	tag.draw_colored_polygon(crown, Bag.BAG_ORANGE)
	crown.append(base)
	tag.draw_polyline(crown, Kit.OUTLINE, 1.2, true)


## Padlock on a locked main button, so "locked" reads by shape as well as by the dim colour.
func _draw_play_lock() -> void:
	if not play_button.disabled or state.phase != Room.Phase.WAITING:
		return
	# Above the words, which fill the middle of the square button.
	var center := Vector2(play_button.size.x * 0.5, 15)
	var ink: Color = Kit.TONES.dim[3]
	play_button.draw_arc(center + Vector2(0, -5), 6.0, PI, TAU, 12, ink, 2.5, true)
	play_button.draw_rect(Rect2(center + Vector2(-9, -5), Vector2(18, 14)), ink)
	play_button.draw_circle(center + Vector2(0, 2), 2.2, Kit.TONES.dim[0], true, -1, true)


func _lit_when_pressed(button: Button, tone := "teal_on") -> void:
	var lit: Array = Kit.TONES[tone]
	var radius := 10 if button.size.y >= 36 else 7
	button.add_theme_stylebox_override("pressed", Kit.box(lit[0], lit[1], radius, 2, lit[2], 3))
	button.add_theme_stylebox_override("hover_pressed", Kit.box(lit[0].lightened(0.08), lit[1], radius, 2, lit[2], 3))
	button.add_theme_color_override("font_pressed_color", lit[3])
	button.add_theme_color_override("font_hover_pressed_color", lit[3])
	if tone == "teal_on":
		button.draw.connect(Kit.K.draw_lit_ring.bind(button))


# --- Actions --------------------------------------------------------------------------------------

func _select_mode(value: int) -> void:
	mode = value as Mode
	_launching = false
	state.set_kind(mode as Room.Kind)
	purchase_seat = 0
	_select_map(selected_map)
	_refresh()
	queue_redraw()


func _select_map(map_id: Maps.Id) -> void:
	var changed := map_id != selected_map
	selected_map = map_id
	for id: Maps.Id in map_buttons:
		map_buttons[id].set_pressed_no_signal(id == map_id)
	if changed:
		_host_changed_settings("sân")
	_refresh()


func _host_changed_settings(what: String) -> void:
	var reset := state.settings_changed()
	if not reset.is_empty():
		_show_toast("Đổi %s · P2 chuẩn bị lại" % what)


func _set_fair_mode(enabled: bool) -> void:
	fair_mode = enabled
	for index in fair_buttons.size():
		fair_buttons[index].set_pressed_no_signal(index == (1 if enabled else 0))
	_refresh_levels()


func _seat_pressed(seat: int) -> void:
	var info: Dictionary = state.seats[seat]
	if info.state == Room.Seat.CLOSED:
		state.toggle_seat(seat)
	elif info.state == Room.Seat.OPEN:
		state.move_player(Room.GUEST, seat)


func _on_main_pressed() -> void:
	if _launching:
		return
	match state.phase:
		Room.Phase.WAITING:
			if not _weapon_problem().is_empty():
				_show_toast(_weapon_problem())
				Kit.pop(player_menu.toolbar.bag, 1.2, 0.22)
				return
			if not _gold_problem().is_empty():
				_show_toast(_gold_problem())
				Kit.pop(wallet_label, 1.15, 0.2)
				return
			if not state.can_start() and mode != Mode.PRACTICE:
				_show_toast(state.block_reason())
				return
			if state.start():
				_launch()
		Room.Phase.SEARCHING:
			state.cancel()


func _select_purchase_seat(seat: int) -> void:
	purchase_seat = seat
	_refresh()


func _add_purchase(item: int) -> void:
	if state.loadout_locked(purchase_seat):
		return
	while purchased_loadouts[purchase_seat].size() < 3:
		purchased_loadouts[purchase_seat].append(-1)
	var slot: int = purchased_loadouts[purchase_seat].find(-1)
	if slot < 0:
		# A fourth pick: nothing changes, the full row and its note nudge to show why.
		Kit.pop(bag_count_label, 1.25, 0.2)
		Kit.pop(purchase_status, 1.15, 0.2)
		return
	purchased_loadouts[purchase_seat][slot] = item
	# The whole room: the cost can lock or reopen Bắt đầu.
	_refresh()
	Kit.pop(purchase_buttons[purchase_seat * 3 + slot].get_node("Icon"), 1.3, 0.18)


func _remove_purchase(seat: int, slot: int) -> void:
	if state.loadout_locked(seat):
		return
	if slot < purchased_loadouts[seat].size():
		purchased_loadouts[seat][slot] = -1
	_refresh()


## Why P1 may not start yet because of the weapon, or "" when a weapon is worn. The weapon comes
## only from the gear bag in the lobby (2026-12-14), not from this room's item bag.
func _weapon_problem() -> String:
	return "" if fighter_loadouts[0].has("weapon") else NO_WEAPON


## Why the wallet cannot pay for the bags this mode carries, or "" when it can.
func _gold_problem() -> String:
	var cost := battle_cost()
	var gold := _gold()
	return "" if cost <= gold else NO_GOLD % [cost, gold]


func _gold() -> int:
	return Economy.balance(Profile.load_profile(), "gold")


func battle_cost() -> int:
	return battle_item_count() * Economy.BATTLE_ITEM_PRICE


## True when the seat's three carry slots all hold an item.
func _bag_full(seat: int) -> bool:
	return purchased_loadouts[seat].size() >= 3 and not purchased_loadouts[seat].has(-1)


## The bags this mode takes into the match: the preview, the payment and the arena all read this
## one list. Trận đơn carries only P1's bag, Phòng tập carries none, Khiêu chiến carries both. P2's
## picks stay in `purchased_loadouts` so they come back when the room returns to Khiêu chiến.
func battle_loadouts() -> Array:
	if mode == Mode.PRACTICE:
		return []
	var seats: Array = purchased_loadouts.duplicate(true)
	if mode != Mode.CHALLENGE:
		seats[1] = []
	return seats


func battle_item_count() -> int:
	var count := 0
	for slots: Array in battle_loadouts():
		for item: int in slots:
			if item >= 0:
				count += 1
	return count


func launching() -> bool:
	return state.busy() or _launching


func _launch() -> void:
	if _launching:
		return
	var duel := mode != Mode.PRACTICE
	var carried := battle_loadouts()
	if duel:
		if Economy.buy_battle_items(battle_item_count()) != OK:
			# The wallet changed since Bắt đầu: stay in the room with seats and ready flags as they were.
			state.abort()
			_show_toast(NO_GOLD_KEPT)
			Kit.pop(wallet_label, 1.15, 0.2)
			return
	_launching = true
	var map_id: int = state.found_map if mode == Mode.SINGLE and state.found_map >= 0 else selected_map
	var arena: Node = ARENAS[map_id].instantiate()
	arena.practice = not duel
	arena.room_mode = mode
	arena.room_map = selected_map
	arena.duel_items_enabled = duel_items_enabled
	arena.purchased_loadouts = carried
	arena.fair_mode = fair_mode
	arena.fighter_loadouts = fighter_loadouts.duplicate(true)
	arena.fighter_hidden = fighter_hidden.duplicate()
	if mode == Mode.CHALLENGE:
		# Khiêu chiến seats each player on a team; Trận đơn and Phòng tập keep P1 Đội Xanh, P2 Đội Cam.
		arena.fighter_teams = PackedInt32Array([Room.team_of(state.seat_of(Room.HOST)),
			Room.team_of(state.seat_of(Room.GUEST))])
	get_tree().change_scene_to_node(arena)


func _return_to_lobby() -> void:
	get_tree().change_scene_to_file("res://ui/lobby.tscn")


func _show_toast(message: String) -> void:
	toast.text = message
	toast.show()
	Kit.pop(toast, 1.1, 0.18)
	var tween := toast.create_tween()
	tween.tween_interval(2.4)
	tween.tween_property(toast, "modulate:a", 0.0, 0.25)
	tween.tween_callback(toast.hide)


# --- Refresh --------------------------------------------------------------------------------------

func _refresh() -> void:
	if play_button == null:
		return
	var busy := state.busy()
	for value in mode_buttons.size():
		mode_buttons[value].set_pressed_no_signal(value == mode)
		mode_buttons[value].disabled = busy
	# The dock pages change the loadout and wallet: closed while the room searches or counts down.
	for tile: Button in [player_menu.person_tile, player_menu.toolbar.bag, player_menu.toolbar.shop, player_menu.toolbar.forge]:
		tile.disabled = busy
		tile.tooltip_text = "Khóa khi đang tìm hoặc vào trận" if busy else ""
	room_title.text = MODE_TITLES[mode]
	room_subtitle.text = MODE_SUBTITLES[mode]
	var title_width := Kit.SERIF.get_string_size(room_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	room_subtitle.position.x = room_title.position.x + title_width + 14
	if mode != Mode.CHALLENGE:
		purchase_seat = 0
	_refresh_seats()
	_refresh_middle()
	_refresh_bag()
	_refresh_main()
	_refresh_motion()


func _refresh_seats() -> void:
	var challenge := mode == Mode.CHALLENGE
	var practice := mode == Mode.PRACTICE
	seat_header.text = "Hai đội" if challenge else ("Bắn bia" if practice else "Đội của bạn")
	if challenge:
		seat_hint.text = "Bấm ghế trống để đổi đội"
	elif state.phase == Room.Phase.SEARCHING:
		seat_hint.text = "Khóa khi tìm"
	else:
		seat_hint.text = "" if practice else "%d/%d" % [state.players().size(), state.open_seats()]
	for chip in team_chips:
		chip.visible = challenge
	range_card.visible = practice
	range_card.get_node("Tip").text = "Gió giữ nguyên giữa các phát.\n\n" + MAP_TIPS[selected_map]
	_refresh_guest_button()
	for seat in Room.SEATS:
		var card := seat_cards[seat]
		var bounds: Rect2 = GRID_SEATS[seat] if challenge else ROOM_SEATS[seat]
		card.visible = not practice or seat == 0
		if not card.visible:
			continue
		card.position = bounds.position
		card.size = bounds.size
		card.set_meta("home", bounds.position)
		_fill_seat(card, seat, challenge)
	# P2's two buttons ride on P2's card, wherever P2 sits.
	var guest_seat := state.seat_of(Room.GUEST)
	for button: Button in [switch_team_button, guest_ready_button]:
		var holder: Control = seat_cards[guest_seat] if challenge and guest_seat >= 0 else seat_cards[0].get_parent()
		if button.get_parent() != holder:
			button.reparent(holder, false)
	switch_team_button.position = SWITCH_RECT.position
	guest_ready_button.position = GUEST_READY_RECT.position
	switch_team_button.visible = challenge and guest_seat >= 0
	switch_team_button.disabled = state.busy() or state.ready[Room.GUEST]
	switch_team_button.tooltip_text = "Hủy chuẩn bị trước khi đổi đội" if state.ready[Room.GUEST] \
		else "Đưa P2 sang ghế trống của đội kia"


func _fill_seat(card: Panel, seat: int, challenge: bool) -> void:
	var info: Dictionary = state.seats[seat]
	var player: int = info.player
	var team := Room.team_of(seat)
	var edge: Color = Kit.TEAMS[team] if challenge else Bag.BAG_SLOT_EDGE
	if player == Room.HOST and not challenge:
		edge = Bag.BAG_ORANGE
	var fill := Bag.BAG_SLOT if info.state == Room.Seat.PLAYER else (Bag.BAG_SLOT_EMPTY if info.state == Room.Seat.OPEN else Color("#d9c7a1"))
	# Open seats draw a dashed edge instead (`_draw_seat`), as in concept A.
	var width := 3 if player >= 0 else (0 if info.state == Room.Seat.OPEN else 2)
	card.add_theme_stylebox_override("panel", Kit.box(fill, edge, 10, width))
	var name_label: Label = card.get_node("Name")
	var meta: Label = card.get_node("Meta")
	var host: Label = card.get_node("Host")
	var stamp: Label = card.get_node("Ready")
	var empty: Label = card.get_node("Empty")
	var action: Button = card.get_node("Action")
	var shut: Button = card.get_node("Close")
	name_label.visible = player >= 0
	meta.visible = player >= 0
	host.visible = player == Room.HOST and mode != Mode.PRACTICE
	# In Khiêu chiến P2's Chuẩn bị button takes the tag's place and shows the ready state itself.
	stamp.visible = player >= 0 and player != Room.HOST and state.ready[player] and not (challenge and player == Room.GUEST)
	empty.visible = player < 0
	action.visible = player < 0 and challenge
	action.size = card.size
	action.disabled = state.busy()
	shut.visible = challenge and info.state == Room.Seat.OPEN and not state.busy()
	var weapon: Control = card.get_node("Weapon")
	weapon.visible = player >= 0
	if player >= 0:
		# Same name as the lobby's plate and character card.
		name_label.text = "Khách P%d%s" % [player + 1, " (bạn)" if player == Room.HOST else ""]
		# Name and level stop short of the weapon badge beside them.
		var text_width := card.size.x - 8.0 - WEAPON_BADGE.x - CARD_EDGE - 4.0
		name_label.position = Vector2(8, card.size.y - CARD_FOOT)
		name_label.size.x = text_width
		meta.text = _seat_meta(player)
		meta.position = Vector2(8, card.size.y - CARD_FOOT + 19)
		meta.size.x = text_width
		stamp.position = Vector2(card.size.x - stamp.size.x - CARD_EDGE, CARD_EDGE)
		# The weapon badge sits in the lower right corner beside the name, below the figure: a Set's
		# kick or prop reaches the seat's lower right (SD-11 Cầu Thủ, gate B 2026-12-18).
		weapon.position = card.size - WEAPON_BADGE - Vector2(CARD_EDGE, CARD_FOOT - WEAPON_BADGE.y - 2.0)
		var weapon_name: String = Catalog.item(fighter_loadouts[player].get("weapon", "")).get("name", "")
		if weapon_name.is_empty():
			weapon.tooltip_text = NO_WEAPON_HELP
		elif player == 0:
			weapon.tooltip_text = "%s · đổi trong Túi" % weapon_name
		else:
			weapon.tooltip_text = "%s · vũ khí mặc định của P%d" % [weapon_name, player + 1]
		weapon.set("accessibility_name", "Vũ khí P%d: %s" % [player + 1, weapon_name if not weapon_name.is_empty() else "chưa trang bị"])
		weapon.queue_redraw()
	else:
		empty.position = Vector2(0, 26 if info.state == Room.Seat.OPEN else 0)
		empty.size = card.size - Vector2(0, empty.position.y)
		if info.state == Room.Seat.CLOSED:
			empty.text = "Ghế đóng\nBấm để mở" if challenge else "Ghế đóng"
			action.tooltip_text = "Mở ghế"
			action.set("accessibility_name", "Mở ghế %d" % (seat + 1))
		elif challenge:
			empty.text = "Đang chờ\nBấm để P2 ngồi đây"
			action.tooltip_text = "P2 ngồi vào ghế này (%s)" % Room.TEAM_NAMES[team]
			action.set("accessibility_name", "P2 ngồi ghế %d, %s" % [seat + 1, Room.TEAM_NAMES[team]])
		else:
			empty.text = "Mời bạn vào\nCần đấu mạng"
	card.set_meta("player", player)


## Hot-seat stand-in for the guest's own main button: P2 readies from its seat card. Ready, it reads
## as the "Đã chuẩn bị" tag (tick, cream) and pressing it again cancels.
func _refresh_guest_button() -> void:
	var guest: bool = state.ready[Room.GUEST]
	guest_ready_button.visible = mode == Mode.CHALLENGE and state.seat_of(Room.GUEST) >= 0
	guest_ready_button.text = "Đã chuẩn bị" if guest else "Chuẩn bị"
	guest_ready_button.tooltip_text = "Bấm để hủy chuẩn bị" if guest else "P2 chốt vũ khí và đạo cụ. Bấm lại để đổi."
	Kit.set_tone(guest_ready_button, "cream" if guest else "green")
	# Ready: the tick on the left marks the state, so the words move right to clear it.
	for style_name in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var style := guest_ready_button.get_theme_stylebox(style_name) as StyleBoxFlat
		style.content_margin_left = 20.0 if guest else -1.0
	var can_toggle := state.phase == Room.Phase.WAITING or state.phase == Room.Phase.COUNTDOWN
	guest_ready_button.disabled = not can_toggle
	guest_ready_button.set("accessibility_name", "P2 hủy chuẩn bị" if guest else "P2 chuẩn bị")


func _seat_meta(player: int) -> String:
	return _level_text(player)


func _level_text(player: int) -> String:
	var profile := Profile.load_profile()
	var level := Profile.character_level(profile)
	var owner := profile if player == 0 else {"items": []}
	var hp := Rules.MAX_HP if fair_mode else int(Economy.weapon_combat(owner, fighter_loadouts[player], level).get("max_hp", Rules.MAX_HP))
	return "Lv%d · %d HP" % [level, hp]


func _refresh_levels() -> void:
	var own := Profile.load_profile()
	for player in rank_tiers.size():
		rank_tiers[player] = 0 if fair_mode else GearRank.tier_of(own if player == 0 else {"items": []}, fighter_loadouts[player])
	if state != null and play_button != null:
		_refresh_seats()


func _refresh_middle() -> void:
	var single := mode == Mode.SINGLE
	var practice := mode == Mode.PRACTICE
	var fight := state.busy() and not practice
	var found := state.phase == Room.Phase.COUNTDOWN
	# Trận đơn shows the matched map once the search finds it.
	var shown: int = state.found_map if single and found and state.found_map >= 0 else (-1 if single else selected_map)
	versus.visible = fight
	map_title.visible = not fight
	map_tip.visible = not fight
	for id: Maps.Id in map_buttons:
		map_buttons[id].visible = not single and not fight
		map_buttons[id].disabled = state.busy()
	for index in map_art.size():
		map_art[index].visible = index == shown
	mystery.visible = shown < 0
	fair_row.visible = not practice and not fight
	for rule in fair_buttons:
		rule.disabled = state.busy()
	for row in info_rows:
		row.visible = not fight
	if single:
		map_title.text = "Bản đồ ngẫu nhiên"
		map_tip.text = "Chốt khi ghép xong"
		# The match kind takes the choices row, where Khiêu chiến has its map buttons.
		info_rows[0].text = "Kiểu ghép:  1v1 · đối thủ là P2 cùng máy"
		info_rows[0].position = Vector2(CHOICES_X, 6)
		info_rows[0].size = Vector2(316, 26)
		info_rows[0].add_theme_font_size_override("font_size", 14)
		info_rows[1].text = TURN_TEXT % TURN_SECONDS
		info_rows[2].text = ""
	else:
		map_title.text = NAMES[selected_map]
		map_tip.text = SUBTITLES[selected_map]
		info_rows[0].text = TURN_TEXT % TURN_SECONDS
		info_rows[0].position = Vector2(134, 44)
		info_rows[0].size = Vector2(206, 20)
		info_rows[0].add_theme_font_size_override("font_size", 12)
		info_rows[1].text = ""
		info_rows[2].text = ""
	if fight:
		count_label.visible = found
		if found:
			clock_label.text = NAMES[shown if shown >= 0 else selected_map]
			clock_label.add_theme_font_size_override("font_size", 22)
		else:
			clock_label.add_theme_font_size_override("font_size", 30)
		_refresh_clock()


func _refresh_clock() -> void:
	if state.phase == Room.Phase.SEARCHING:
		clock_label.text = Room.clock(state.searched)
		var dots := "●●○" if int(state.searched * 2.0) % 2 == 0 else "●○●"
		clock_caption.text = "%s  Thường dưới 1 phút" % dots
		var second := int(state.searched)
		if second != _last_second:
			_last_second = second
			Kit.pop(clock_label, 1.08, 0.15)
			play_button.text = "Hủy  %s" % Room.clock(state.searched)
	elif state.phase == Room.Phase.COUNTDOWN:
		var left := ceili(state.countdown)
		count_label.text = str(left)
		clock_caption.text = "Vào trận sau %d giây · lượt %d giây" % [left, TURN_SECONDS]
		if left != _last_second:
			_last_second = left
			Kit.pop(count_label, 1.5, 0.25)
			play_button.text = "Vào trận  %d" % left


func _refresh_bag() -> void:
	var challenge := mode == Mode.CHALLENGE
	var practice := mode == Mode.PRACTICE
	bag_title.text = "Túi của P%d" % (purchase_seat + 1)
	for seat in 2:
		purchase_seat_buttons[seat].visible = challenge
		purchase_seat_buttons[seat].set_pressed_no_signal(seat == purchase_seat)
	setup.visible = not practice
	practice_note.visible = practice
	var locked := state.loadout_locked(purchase_seat)
	bag_lock.visible = locked
	if state.phase == Room.Phase.COUNTDOWN:
		bag_lock_text.text = "Đã khóa · đang vào trận"
	else:
		bag_lock_text.text = "P%d đã chuẩn bị\nHủy chuẩn bị để đổi" % (purchase_seat + 1)
	_refresh_purchases()


func _refresh_purchases() -> void:
	for seat in 2:
		while purchased_loadouts[seat].size() < BAG_SLOTS:
			purchased_loadouts[seat].append(-1)
		for slot in BAG_SLOTS:
			var item: int = purchased_loadouts[seat][slot]
			var button := purchase_buttons[seat * BAG_SLOTS + slot]
			button.visible = seat == purchase_seat
			button.text = "+" if item < 0 else ""
			var icon: TextureRect = button.get_node("Icon")
			icon.texture = ItemIcon.ICONS.get(item) if item >= 0 else null
			# Slot numbers are positions in the bag, left to right.
			var place := "Ô %d/%d túi P%d" % [slot + 1, BAG_SLOTS, seat + 1]
			button.tooltip_text = "%s · trống · bấm đạo cụ bên dưới để thêm" % place if item < 0 \
				else "%s · %s · bấm để bỏ" % [place, ITEM_TITLES[item]]
			button.set("accessibility_name", "%s: %s" % [place, "trống" if item < 0 else ITEM_TITLES[item]])
	var held: int = BAG_SLOTS - purchased_loadouts[purchase_seat].count(-1)
	var full := _bag_full(purchase_seat)
	bag_count_label.text = "Mang vào trận · %d/%d · đầy" % [held, BAG_SLOTS] if full \
		else "Mang vào trận · %d/%d món" % [held, BAG_SLOTS]
	bag_count_label.add_theme_color_override("font_color", Bag.BAG_ORANGE if full else Bag.BAG_MUTED)
	for slot in purchase_shop_buttons.size():
		var shop := purchase_shop_buttons[slot]
		# Full bag: the shop dims but still answers a click with the full-bag note.
		shop.modulate.a = 0.5 if full else 1.0
		shop.tooltip_text = "Túi P%d đã đầy · bấm ô đang mang để bỏ bớt" % (purchase_seat + 1) if full \
			else "%s · %d vàng · bấm để thêm vào túi P%d" % [ITEM_TITLES[SHOP_ITEMS[slot]], Economy.BATTLE_ITEM_PRICE, purchase_seat + 1]
	wallet_label.text = "Ví P1: %d vàng · Trừ khi vào: %d" % [_gold(), battle_cost()]
	if _gold_problem().is_empty():
		wallet_label.add_theme_color_override("font_color", Bag.BAG_INK)
	else:
		wallet_label.add_theme_color_override("font_color", Bag.BAG_ORANGE)
	purchase_status.text = "Túi P%d đã đầy · bấm ô đang mang để bỏ bớt." % (purchase_seat + 1) if full \
		else "Bấm món để thêm, bấm ô để bỏ. Mỗi món dùng một lần trong trận."
	purchase_status.add_theme_color_override("font_color", Bag.BAG_ORANGE if full else Bag.BAG_MUTED)


func _refresh_main() -> void:
	var phase := state.phase
	play_button.disabled = false
	match phase:
		Room.Phase.WAITING:
			if not _weapon_problem().is_empty():
				play_button.text = "Bắt đầu" if mode != Mode.PRACTICE else "Vào phòng tập  ›"
				play_button.disabled = true
				Kit.set_tone(play_button, "gold")
				play_caption.text = _weapon_problem()
			elif not _gold_problem().is_empty():
				play_button.text = "Bắt đầu"
				play_button.disabled = true
				Kit.set_tone(play_button, "gold")
				play_caption.text = _gold_problem()
			elif mode == Mode.PRACTICE:
				play_button.text = "Vào phòng tập  ›"
				Kit.set_tone(play_button, "gold")
				play_caption.text = "Bắn bia · %s" % NAMES[selected_map]
			elif state.can_start():
				play_button.text = "Bắt đầu"
				Kit.set_tone(play_button, "gold")
				play_caption.text = "Ghép 1v1 · Bản đồ ngẫu nhiên" if mode == Mode.SINGLE \
					else "%d/%d sẵn sàng · %s" % [state.players().size(), state.players().size(), NAMES[selected_map]]
			else:
				play_button.text = "Bắt đầu"
				play_button.disabled = true
				Kit.set_tone(play_button, "gold")
				play_caption.text = state.block_reason()
			var help: String = NO_WEAPON_HELP if not _weapon_problem().is_empty() \
				else NO_GOLD_HELP % Economy.BATTLE_ITEM_PRICE if not _gold_problem().is_empty() else ""
			play_button.tooltip_text = "Enter" if help.is_empty() else help
			hint_label.text = help.replace("\n", " ")
		Room.Phase.SEARCHING:
			play_button.text = "Hủy  %s" % Room.clock(state.searched)
			Kit.set_tone(play_button, "red")
			play_button.tooltip_text = "Hủy tìm trận (Esc)"
			play_caption.text = "Đang tìm đối thủ · vẫn đổi được túi"
		Room.Phase.COUNTDOWN:
			play_button.text = "Vào trận  %d" % ceili(state.countdown)
			play_button.disabled = true
			Kit.set_tone(play_button, "green", true)
			play_caption.text = "Đã tìm thấy · không hủy được nữa" if mode == Mode.SINGLE \
				else "P2 hủy chuẩn bị thì dừng đếm"
	play_button.set("accessibility_name", "%s. %s" % [play_button.text, play_caption.text])
	play_button.queue_redraw()


## Short motions tied to what just changed: the search strip slides in when a search starts, the ready
## stamp lands, a guest who changes seat slides up into the new one.
func _refresh_motion() -> void:
	var phase := state.phase
	if phase != _last_phase:
		_last_second = -1
		if phase == Room.Phase.SEARCHING or phase == Room.Phase.COUNTDOWN:
			Kit.slide_in(versus, Vector2(0, 8))
			if phase == Room.Phase.COUNTDOWN:
				Kit.pop(map_card, 1.15, 0.2)
		_last_phase = phase
		_refresh_clock()
	var ready: bool = state.ready[Room.GUEST]
	var guest_seat := state.seat_of(Room.GUEST)
	if ready and not _last_ready and guest_seat >= 0:
		Kit.pop(guest_ready_button if mode == Mode.CHALLENGE else seat_cards[guest_seat].get_node("Ready"), 1.3, 0.2)
	if guest_seat != _last_guest_seat and _last_guest_seat >= 0 and guest_seat >= 0:
		Kit.slide_in(seat_cards[guest_seat], Vector2(0, 10), 0.2)
	_last_ready = ready
	_last_guest_seat = guest_seat


# --- Draw -----------------------------------------------------------------------------------------

func _draw_seat(card: Panel, seat: int) -> void:
	var player: int = card.get_meta("player", -1)
	if player < 0:
		if state == null or card.size.y <= 0:
			return
		var open: bool = state.seats[seat].state == Room.Seat.OPEN
		var center := Vector2(card.size.x * 0.5, card.size.y * 0.5 - (26 if open else 18))
		if open:
			_draw_dashed_edge(card, Bag.BAG_ORANGE if mode == Mode.CHALLENGE else Bag.BAG_SLOT_EDGE)
			card.draw_circle(center, 17, Bag.BAG_SLOT, true, -1, true)
			card.draw_arc(center, 17, 0, TAU, 32, Bag.BAG_SLOT_EDGE, 2, true)
			card.draw_line(center - Vector2(7, 0), center + Vector2(7, 0), Bag.BAG_ORANGE, 3, true)
			card.draw_line(center - Vector2(0, 7), center + Vector2(0, 7), Bag.BAG_ORANGE, 3, true)
		else:
			# Closed seat: a cross above "Ghế đóng".
			var ink := Color(Bag.BAG_SLOT_EDGE, 0.9)
			card.draw_line(center + Vector2(-11, -11), center + Vector2(11, 11), ink, 4, true)
			card.draw_line(center + Vector2(11, -11), center + Vector2(-11, 11), ink, 4, true)
		return
	# The figure fills the tall card between the role tag and the name line. The fit box reaches
	# FIGURE_HEADROOM above the card because the stage keeps empty room over the head, and is wider
	# than the card so the arm reach does not cap the size.
	var height := card.size.y - CARD_FOOT + FIGURE_HEADROOM
	var area := Rect2(-40.0, card.size.y - CARD_FOOT - height, card.size.x + 80.0, height)
	var fit := Stage.layout(area, FIGURE_MAX_SCALE, FIGURE_SHARE)
	var facing := 1.0 if Room.team_of(seat) == 0 else -1.0
	card.draw_circle(fit.feet + Vector2(0, -2), 14.0 * fit.scale, Color(Bag.BAG_SLOT_EDGE, 0.25), true, -1, true)
	Stage.draw(card, rigs[player], fit, rank_tiers[player], {"facing": facing, "angle": 37.0})


## Rounded dashed edge of an open seat.
func _draw_dashed_edge(card: Panel, color: Color) -> void:
	var r := Rect2(Vector2(1.5, 1.5), card.size - Vector2(3, 3))
	var c := 10.0
	for edge in [[r.position + Vector2(c, 0), Vector2(r.end.x - c, r.position.y)],
			[Vector2(r.end.x, r.position.y + c), r.end - Vector2(0, c)],
			[r.end - Vector2(c, 0), Vector2(r.position.x + c, r.end.y)],
			[Vector2(r.position.x, r.end.y - c), r.position + Vector2(0, c)]]:
		card.draw_dashed_line(edge[0], edge[1], color, 2.0, 7.0, true, true)
	for corner in [[r.position + Vector2(c, c), PI], [Vector2(r.end.x - c, r.position.y + c), PI * 1.5],
			[r.end - Vector2(c, c), 0.0], [Vector2(r.position.x + c, r.end.y - c), PI * 0.5]]:
		card.draw_arc(corner[0], c, corner[1], corner[1] + PI * 0.5, 6, color, 2.0, true)


## Weapon badge in the card corner: icon only, ringed by its rank border. Changing it happens in the bag.
func _draw_weapon_slot(slot: Control, card: Panel) -> void:
	var player: int = card.get_meta("player", -1)
	if player < 0 or player >= fighter_loadouts.size():
		return
	var rect := Rect2(Vector2.ZERO, slot.size)
	var weapon: String = fighter_loadouts[player].get("weapon", "")
	if weapon.is_empty():
		# No weapon worn: an orange-rimmed empty slot with "!", matching the locked Bắt đầu.
		slot.draw_style_box(Kit.box(Bag.BAG_CREAM, Bag.BAG_ORANGE, 8, 2), rect)
		slot.draw_string(Kit.SERIF, Vector2(0, rect.size.y * 0.5 + 7), "!", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 20, Bag.BAG_ORANGE)
		return
	slot.draw_style_box(Kit.box(Bag.BAG_CREAM, Bag.BAG_SLOT_EDGE, 8, 2), rect)
	slot.draw_texture_rect(Catalog.icon(weapon), rect.grow(-3), false)
	GearRank.slot_border(slot, rank_tiers[player])


static var _map_blurred: Texture2D
static var _building_centers := {}


static func _blurred_map() -> Texture2D:
	if _map_blurred == null:
		var image: Image = LOBBY_MAP.get_image()
		if image.is_compressed():
			image.decompress()
		var full := image.get_size()
		image.resize(maxi(1, full.x / BACKDROP_BLUR), maxi(1, full.y / BACKDROP_BLUR), Image.INTERPOLATE_BILINEAR)
		image.resize(full.x, full.y, Image.INTERPOLATE_CUBIC)
		_map_blurred = ImageTexture.create_from_image(image)
	return _map_blurred


static func _building_center(id: String) -> Vector2:
	if _building_centers.is_empty():
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LOBBY_DATA))
		for building: Dictionary in data.buildings:
			var r: Array = building.layer_rect
			_building_centers[building.id] = Vector2(r[0] + r[2] / 2.0, r[1] + r[3] / 2.0)
	return _building_centers.get(id, Vector2(480, 270))


func _draw() -> void:
	var map := _blurred_map()
	var map_size := map.get_size()
	var region_size := map_size / BACKDROP_ZOOM
	var focus := _building_center("practice" if mode == Mode.PRACTICE else "arena") * map_size / Vector2(960, 540)
	var origin := (focus - region_size / 2.0).clamp(Vector2.ZERO, map_size - region_size)
	draw_texture_rect_region(map, Rect2(Vector2.ZERO, size), Rect2(origin, region_size))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.05, 0.02, 0.45))
