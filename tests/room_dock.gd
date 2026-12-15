extends SceneTree
## SD-02 phase 5: the waiting room carries the lobby dock (Nhân vật, Túi, Cửa hàng, Xưởng). Each tile
## opens its page over the room; closing it (× or Esc) comes back to the same room, not the lobby, and
## a weapon taken off in the bag locks Bắt đầu at once. The tiles lock while the room searches. Seat
## tags carry their words in full and the Trận đơn host stands in the tall card.
## Run: godot --headless --path . --script res://tests/room_dock.gd

const Room = preload("res://ui/room_state.gd")
const Profile = preload("res://equipment/profile.gd")
const Hub = preload("res://ui/hub.gd")

const SINGLE := 0
const CHALLENGE := 2

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Room Dock/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	await _check_seats()
	await _check_dock_pages()
	await _check_weapon_change()
	await _check_busy()
	_finish(1 if failed else 0)


func _open_room() -> Node:
	change_scene_to_file("res://ui/hub.tscn")
	var room := await _wait_for("Hub")
	if not room.has_method("menu_open"):
		_check(false, "hub.gd did not load")
		_finish(1)
		await create_timer(10.0).timeout
	return room


func _check_seats() -> void:
	var room := await _open_room()
	room._select_mode(SINGLE)
	await process_frame
	var host: Control = room.seat_cards[0]
	_check(host.size == Hub.ROOM_SEATS[0].size and host.size.y > 240.0, "Trận đơn: the host stands in one tall card")
	var row: Array = room.seat_cards.filter(func(card: Control) -> bool: return card.visible)
	_check(row.size() == 4 and row.all(func(card: Control) -> bool: return card.position.y == host.position.y),
		"Trận đơn: the four seats stand in one row, as in Gunny")
	_check(host.get_node("Host").visible and host.get_node("Host").text == "Chủ phòng", "The host tag reads 'Chủ phòng'")
	_check(host.get_node("Name").text == "Khách P1 (bạn)", "The host is named as on the lobby plate")
	var badge: Control = host.get_node("Weapon")
	_check(badge.visible and badge.size == Hub.WEAPON_BADGE, "The worn weapon is a small badge on the card")
	room._select_mode(CHALLENGE)
	room.guest_ready_button.pressed.emit()
	await process_frame
	var guest: Control = room.seat_cards[room.state.seat_of(Room.GUEST)]
	_check(room.guest_ready_button.get_parent() == guest and room.guest_ready_button.text == "Đã chuẩn bị"
		and room.switch_team_button.get_parent() == guest and not guest.get_node("Ready").visible,
		"Ready P2 reads 'Đã chuẩn bị' on its own seat card, next to Đổi đội")
	for tile in room.player_menu.dock_tiles():
		for button: Button in [room.guest_ready_button, room.switch_team_button]:
			_check(not tile.get_global_rect().intersects(button.get_global_rect()), "The dock clears P2's buttons")
	_check(guest.get_node("Name").text == "Khách P2", "P2 is Khách P2")


func _press_key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await process_frame


func _check_dock_pages() -> void:
	var room := await _open_room()
	var menu: Control = room.player_menu
	_check(menu.toolbar.bag.visible and menu.toolbar.shop.visible and menu.toolbar.forge.visible
		and menu.person_tile.visible, "The room shows the dock: Nhân vật, Túi, Cửa hàng, Xưởng")
	_check(not menu.identity.visible and not menu.toolbar.settings.visible and not menu.wallet_chips[0].visible,
		"The room dock leaves out the lobby's name plate, gear and wallet chips")
	for page in ["bag", "shop", "forge"]:
		menu.toolbar[page].pressed.emit()
		await process_frame
		_check(room.menu_open() and menu.current_page == page, "Dock %s opens its page over the room" % page)
		await _press_key(KEY_ESCAPE)
		_check(current_scene == room and not room.menu_open(), "Esc on %s closes the page and stays in the room" % page)
	menu.person_tile.pressed.emit()
	await process_frame
	_check(menu.current_page == "person", "Nhân vật opens the character card")
	_check(menu.content.get_global_rect().end.y <= menu.person_tile.get_global_rect().position.y,
		"The character card stands clear of the dock, so Mở Túi and Cài đặt stay reachable")
	await _press_key(KEY_ENTER)
	_check(room.state.phase == Room.Phase.WAITING, "Enter under an open page does not start the match")
	menu.close_page()
	await process_frame
	await _press_key(KEY_ESCAPE)
	await _wait_for("Lobby")
	_check(current_scene.name == "Lobby", "With no page open, Esc still leaves for the lobby")


func _check_weapon_change() -> void:
	var room := await _open_room()
	_check(not room.play_button.disabled, "With a weapon worn, Bắt đầu is open")
	room.player_menu.toolbar.bag.pressed.emit()
	await process_frame
	var profile := Profile.load_profile()
	var worn := Profile.loadout(profile)
	var draft := worn.duplicate(true)
	draft.erase("weapon")
	_check(Profile.save_loadout(profile, draft) == OK, "The bag takes the weapon off")
	room.player_menu.close_page()
	await process_frame
	_check(not room.fighter_loadouts[0].has("weapon") and room.play_button.disabled
		and room.play_caption.text == Hub.NO_WEAPON, "Back in the room, Bắt đầu locks for the missing weapon")
	room._on_main_pressed()
	_check(room.toast.visible and room.toast.text == Hub.NO_WEAPON, "Pressing Bắt đầu says the weapon is missing")
	Profile.save_loadout(Profile.load_profile(), worn)


func _check_busy() -> void:
	var room := await _open_room()
	room._select_mode(SINGLE)
	room.state.search_seconds = 999.0
	room._on_main_pressed()
	await process_frame
	_check(room.state.phase == Room.Phase.SEARCHING, "Bắt đầu starts the search")
	_check(room.player_menu.toolbar.bag.disabled and room.player_menu.person_tile.disabled,
		"The dock locks while the room searches")
	var menu: Control = room.player_menu
	menu.toolbar.bag.grab_focus()
	await process_frame
	_check(menu.hint.visible and menu.hint.get_node("Text").text == menu.toolbar.bag.tooltip_text
		and not menu.toolbar.bag.tooltip_text.is_empty(), "Focus on a locked tile shows why it is locked")
	await _press_key(KEY_ENTER)
	_check(not room.menu_open() and room.state.phase == Room.Phase.SEARCHING,
		"Enter on a locked tile opens nothing and leaves the search running")
	room.state.cancel()
	await process_frame
	_check(not room.player_menu.toolbar.bag.disabled, "Cancelling the search reopens the dock")
	room.play_button.grab_focus()
	await process_frame
	_check(not menu.hint.visible, "The reason card goes when focus leaves the tile")
	# Challenge: P2 ready does not lock the dock, its pages only change P1 (SD-02 phase 6, decision 2).
	room._select_mode(CHALLENGE)
	room.guest_ready_button.pressed.emit()
	await process_frame
	_check(not room.state.busy() and not menu.toolbar.bag.disabled and not menu.person_tile.disabled,
		"With P2 ready the dock stays open")
	# The tile of the open page closes it, back to the same room (decision 3).
	menu.toolbar.shop.pressed.emit()
	await process_frame
	menu.toolbar.shop.pressed.emit()
	await process_frame
	_check(current_scene == room and not room.menu_open(), "Pressing Cửa hàng again closes it and stays in the room")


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
		print("PASS: room dock pages, lock reasons, seat tags and tall host card (SD-02 phases 5–6)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
