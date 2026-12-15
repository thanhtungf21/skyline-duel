extends SceneTree
## SD-02 1.5: an exact wallet enters and is charged once; a short wallet stays in the room with a
## reason and keeps its gold; cancelling the search or P2 cancelling ready mid-countdown keeps the
## wallet; a found Trận đơn cannot be cancelled. Re-checks Enter, Esc, P2's locked bag and practice.
## Run: godot --headless --path . --script res://tests/room_wallet.gd

const Room = preload("res://ui/room_state.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Rules = preload("res://battle/match_rules.gd")
const Hub = preload("res://ui/hub.gd")

const SINGLE := 0
const PRACTICE := 1
const CHALLENGE := 2
const F := Rules.Item.FREEZE
const T := Rules.Item.TELEPORT

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Room Wallet/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	await _check_exact_wallet()
	await _check_charged_once()
	await _check_short_wallet()
	await _check_short_at_launch(SINGLE)
	await _check_short_at_launch(CHALLENGE)
	await _check_cancel_search()
	await _check_cancel_ready()
	await _check_found_single()
	await _check_practice()
	await _check_escape()
	_finish(1 if failed else 0)


# --- Cases ----------------------------------------------------------------------------------------

func _check_exact_wallet() -> void:
	var room := await _open_room(100)
	_pick(room, 0, [F, T])
	room.guest_ready_button.pressed.emit()
	_check(not room.play_button.disabled, "Exact wallet: Bắt đầu is open (%s)" % room.play_caption.text)
	room.play_button.pressed.emit()
	await _drive_to_arena(room)
	_check(_gold() == 0, "Exact wallet: 100 − 2×50 leaves 0, got %d" % _gold())


func _check_charged_once() -> void:
	var room := await _open_room(150)
	_pick(room, 0, [F, T])
	room.guest_ready_button.pressed.emit()
	room.play_button.pressed.emit()
	# Enter and a repeat launch while the countdown runs and as the match loads: still one payment.
	_enter(room)
	room.state.countdown = 0.0
	room._launch()
	room._launch()
	room._on_main_pressed()
	await _wait_for("Arena")
	_check(_gold() == 50, "Charged once: 150 − 100 = 50, got %d" % _gold())


func _check_short_wallet() -> void:
	var room := await _open_room(100)
	_pick(room, 0, [F, T])
	room.guest_ready_button.pressed.emit()
	var seats_before: Array = room.state.seats.duplicate(true)
	_set_gold(50)
	room._refresh()
	_check(room.play_button.disabled and room.play_caption.text == Hub.NO_GOLD % [100, 50],
		"Short wallet: Bắt đầu locks with the numbers (%s)" % room.play_caption.text)
	var help: String = Hub.NO_GOLD_HELP % Economy.BATTLE_ITEM_PRICE
	_check(room.hint_label.text.replace("\n", " ") == help.replace("\n", " ") and room.play_button.tooltip_text == help,
		"Short wallet: the hint says how to fix it (%s)" % room.hint_label.text)
	_check(room.wallet_label.get_theme_color("font_color") == preload("res://ui/equipment.gd").BAG_ORANGE,
		"Short wallet: the wallet line turns orange")
	_enter(room)
	await process_frame
	_check(room.state.phase == Room.Phase.WAITING and current_scene == room, "Short wallet: Enter stays in the room")
	_check(room.toast.visible and room.toast.text == Hub.NO_GOLD % [100, 50], "Short wallet: Enter shows the reason (%s)" % room.toast.text)
	_check(_gold() == 50, "Short wallet: the wallet keeps 50, got %d" % _gold())
	_check(room.state.seats == seats_before and room.state.ready[Room.GUEST], "Short wallet: seats and P2's ready stay")
	# Picks stay free; a P2 pick raises the shortfall and the caption follows.
	room.guest_ready_button.pressed.emit()
	room._select_purchase_seat(1)
	room._add_purchase(F)
	_check(room.purchased_loadouts[1].has(F) and room.play_caption.text == Hub.NO_GOLD % [150, 50],
		"Short wallet: P2's pick counts in the shortfall (%s)" % room.play_caption.text)
	# Dropping items until the wallet pays reopens Bắt đầu.
	room._remove_purchase(1, 0)
	room._remove_purchase(0, 1)
	room.guest_ready_button.pressed.emit()
	_check(not room.play_button.disabled and room.hint_label.text.is_empty(),
		"Short wallet: dropping an item reopens Bắt đầu (%s)" % room.play_caption.text)


## The wallet drops after Bắt đầu (or items are added mid-search): the match does not load, the room
## goes back to waiting with seats and ready flags kept, and nothing leaves the wallet.
func _check_short_at_launch(mode: int) -> void:
	var room := await _open_room(100)
	_pick(room, 0, [F, T])
	room._select_mode(mode)
	if mode == CHALLENGE:
		room.guest_ready_button.pressed.emit()
	var seats_before: Array = room.state.seats.duplicate(true)
	room.play_button.pressed.emit()
	_check(room.state.busy(), "%s: Bắt đầu starts" % _name(mode))
	_set_gold(40)
	for frame in 240:
		room.state.search_seconds = 0.0
		if room.state.phase == Room.Phase.COUNTDOWN:
			room.state.countdown = minf(room.state.countdown, 0.02)
		await process_frame
		if not room.state.busy() or current_scene != room:
			break
	await process_frame
	_check(current_scene == room and room.state.phase == Room.Phase.WAITING, "%s: a short wallet at launch stays in the room" % _name(mode))
	_check(room.toast.visible and room.toast.text == Hub.NO_GOLD_KEPT, "%s: the toast says the wallet is kept (%s)" % [_name(mode), room.toast.text])
	_check(_gold() == 40, "%s: the wallet keeps 40, got %d" % [_name(mode), _gold()])
	_check(room.state.seats == seats_before and room.state.ready[Room.GUEST] == (mode == CHALLENGE),
		"%s: seats and ready flags stay as they were" % _name(mode))
	_check(room.play_button.disabled and room.play_caption.text == Hub.NO_GOLD % [100, 40],
		"%s: Bắt đầu now shows the shortfall (%s)" % [_name(mode), room.play_caption.text])


func _check_cancel_search() -> void:
	var room := await _open_room(1000)
	_pick(room, 0, [F])
	room._select_mode(SINGLE)
	room.play_button.pressed.emit()
	_check(room.state.phase == Room.Phase.SEARCHING, "Cancel: Trận đơn searches")
	_escape(room)
	_check(room.state.phase == Room.Phase.WAITING and current_scene == room, "Cancel: Esc stops the search and stays")
	_enter(room)
	_check(room.state.phase == Room.Phase.SEARCHING, "Cancel: Enter searches again")
	room.play_button.pressed.emit()
	_check(room.state.phase == Room.Phase.WAITING, "Cancel: Hủy stops the search")
	await process_frame
	_check(_gold() == 1000, "Cancel: the wallet keeps 1000, got %d" % _gold())


func _check_cancel_ready() -> void:
	var room := await _open_room(1000)
	_pick(room, 0, [F])
	_pick(room, 1, [T])
	room.guest_ready_button.pressed.emit()
	room._select_purchase_seat(1)
	room._add_purchase(F)
	_check(room.purchased_loadouts[1].count(F) == 0, "P2 ready: P2's bag is locked")
	room.play_button.pressed.emit()
	_check(room.state.phase == Room.Phase.COUNTDOWN, "Cancel ready: Khiêu chiến counts down")
	_escape(room)
	_check(room.state.phase == Room.Phase.COUNTDOWN and current_scene == room, "Cancel ready: Esc does not leave mid-countdown")
	room.guest_ready_button.pressed.emit()
	_check(room.state.phase == Room.Phase.WAITING and not room.state.ready[Room.GUEST], "Cancel ready: P2 cancelling stops the countdown")
	room._add_purchase(F)
	_check(room.purchased_loadouts[1].count(F) == 1, "Cancel ready: P2's bag opens again")
	_check(room.play_button.disabled and room.play_caption.text.begins_with("Chờ P2 chuẩn bị"), "Cancel ready: Bắt đầu waits for P2 (%s)" % room.play_caption.text)
	_enter(room)
	_check(room.state.phase == Room.Phase.WAITING and room.toast.visible and room.toast.text.begins_with("Chờ P2 chuẩn bị"),
		"Cancel ready: Enter stays and repeats the reason (%s)" % room.toast.text)
	for frame in 30:
		await process_frame
	_check(_gold() == 1000, "Cancel ready: the wallet keeps 1000, got %d" % _gold())


func _check_found_single() -> void:
	var room := await _open_room(1000)
	_pick(room, 0, [F])
	room._select_mode(SINGLE)
	room.play_button.pressed.emit()
	room.state.search_seconds = 0.0
	for frame in 10:
		await process_frame
		if room.state.phase == Room.Phase.COUNTDOWN:
			break
	_check(room.state.phase == Room.Phase.COUNTDOWN, "Found: the search finds a match")
	_check(room.play_button.disabled and room.play_caption.text == "Đã tìm thấy · không hủy được nữa",
		"Found: Trận đơn cannot be cancelled (%s)" % room.play_caption.text)
	_escape(room)
	room._on_main_pressed()
	_check(room.state.phase == Room.Phase.COUNTDOWN and current_scene == room, "Found: Esc and the button do not cancel")
	_check(_gold() == 1000, "Found: nothing is charged before the match loads")
	await _drive_to_arena(room)
	_check(_gold() == 950, "Found: the match charges one item once, got %d" % _gold())


func _check_practice() -> void:
	var room := await _open_room(0)
	room._select_mode(PRACTICE)
	_check(not room.play_button.disabled and room.play_button.text == "Vào phòng tập  ›",
		"Practice: an empty wallet still enters (%s)" % room.play_caption.text)
	_enter(room)
	await _wait_for("Arena")
	_check(_gold() == 0 and current_scene.practice, "Practice: enters with the wallet untouched")


func _check_escape() -> void:
	var room := await _open_room(1000)
	_escape(room)
	await _wait_for("Lobby")


# --- Helpers --------------------------------------------------------------------------------------

func _open_room(gold: int) -> Node:
	_set_gold(gold)
	change_scene_to_file("res://ui/hub.tscn")
	var room := await _wait_for("Hub")
	if not room.has_method("_select_mode"):
		# hub.gd failed to load: stop here instead of passing over script errors.
		_check(false, "hub.gd did not load")
		_finish(1)
		await create_timer(10.0).timeout
	room._select_mode(CHALLENGE)
	await process_frame
	return room


func _pick(room: Node, seat: int, items: Array) -> void:
	room._select_purchase_seat(seat)
	for item: int in items:
		room._add_purchase(item)


func _drive_to_arena(room: Node) -> void:
	for frame in 240:
		if current_scene != room:
			break
		room.state.search_seconds = 0.0
		if room.state.phase == Room.Phase.COUNTDOWN:
			room.state.countdown = minf(room.state.countdown, 0.02)
		await process_frame
	await _wait_for("Arena")


## Real key presses through the input pipeline: Enter reaches the focused Bắt đầu like a player's.
func _key(_room: Node, keycode: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = keycode
		event.physical_keycode = keycode
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()


func _enter(room: Node) -> void:
	_key(room, KEY_ENTER)


func _escape(room: Node) -> void:
	_key(room, KEY_ESCAPE)


func _set_gold(gold: int) -> void:
	Profile.update(_write_gold.bind(gold))


func _write_gold(profile: Dictionary, gold: int) -> Error:
	profile.wallet.gold = gold
	return OK


func _gold() -> int:
	return Economy.balance(Profile.load_profile(), "gold")


func _name(mode: int) -> String:
	return ["Trận đơn", "Phòng tập", "Khiêu chiến"][mode]


func _wait_for(scene_name: String) -> Node:
	for frame in 120:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.name == scene_name and not current_scene.is_queued_for_deletion():
			return current_scene
	_check(false, "Scene %s did not open" % scene_name)
	return current_scene


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: room wallet charged once, kept on shortfall and cancel, found match locked (SD-02 1.5)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
