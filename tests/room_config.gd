extends SceneTree
## SD-02 1.2: the room's middle column says what the match will be. Trận đơn hides the map until the
## countdown names the one it found, and that is the map the arena loads. Khiêu chiến offers all five
## maps, and the preview name matches the arena. The turn clock reads as a fixed rule. The chosen stat
## rule is marked beyond colour. Changing the map or stat rule makes P2 confirm again and frees P2's bag.
## Run: godot --headless --path . --script res://tests/room_config.gd

const Room = preload("res://ui/room_state.gd")
const Profile = preload("res://equipment/profile.gd")
const Maps = preload("res://battle/duel_map.gd")
const Hub = preload("res://ui/hub.gd")

const SINGLE := 0
const CHALLENGE := 2

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Room Config/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	await _check_single_map()
	for id in Maps.Id.values():
		await _check_challenge_map(id)
	await _check_rules_and_reconfirm()
	_finish(1 if failed else 0)


func _open_room() -> Node:
	change_scene_to_file("res://ui/hub.tscn")
	var room := await _wait_for("Hub")
	if not room.has_method("_select_mode"):
		# hub.gd failed to load: stop here instead of passing over script errors.
		_check(false, "hub.gd did not load")
		_finish(1)
		await create_timer(10.0).timeout
	return room


func _check_single_map() -> void:
	var room := await _open_room()
	room._select_mode(SINGLE)
	_check(room.map_title.text == "Bản đồ ngẫu nhiên" and room.mystery.visible
		and room.play_caption.text == "Ghép 1v1 · Bản đồ ngẫu nhiên", "Trận đơn says the map is random")
	_check(room.info_rows[1].text == "Thời gian:  20 giây/lượt · cố định" and not room.info_rows[1] is BaseButton,
		"Trận đơn shows the turn clock as a fixed rule")
	room.play_button.pressed.emit()
	room.state.search_seconds = 0.0
	for frame in 30:
		await process_frame
		if room.state.phase == Room.Phase.COUNTDOWN:
			break
	var found: int = room.state.found_map
	await process_frame
	_check(found >= 0 and room.clock_label.visible and room.clock_label.text == Hub.NAMES[found],
		"The Trận đơn countdown names the matched map (%s)" % room.clock_label.text)
	room.state.countdown = 0.02
	var arena := await _wait_for("Arena")
	_check(arena.map_id == found, "Trận đơn loads the map the countdown named")


func _check_challenge_map(id: int) -> void:
	var room := await _open_room()
	room._select_mode(CHALLENGE)
	var button: Button = room.map_buttons[id]
	_check(button.visible and not button.disabled, "Khiêu chiến offers %s" % Hub.NAMES[id])
	button.pressed.emit()
	_check(room.selected_map == id and room.map_title.text == Hub.NAMES[id] and room.map_art[id].visible
		and room.map_art.filter(func(art: Node2D) -> bool: return art.visible).size() == 1,
		"Picking %s previews it and only it" % Hub.NAMES[id])
	_check(room.info_rows[0].text == "Thời gian:  20 giây/lượt · cố định", "Khiêu chiến shows the turn clock as a fixed rule")
	room.guest_ready_button.pressed.emit()
	room.play_button.pressed.emit()
	await process_frame
	_check(room.clock_label.text == Hub.NAMES[id], "The Khiêu chiến countdown names %s" % Hub.NAMES[id])
	room.state.countdown = 0.02
	var arena := await _wait_for("Arena")
	_check(arena.map_id == id, "Khiêu chiến on %s loads that map, not %d" % [Hub.NAMES[id], arena.map_id])


func _check_rules_and_reconfirm() -> void:
	var room := await _open_room()
	room._select_mode(CHALLENGE)
	var real: Button = room.fair_buttons[0]
	var fair: Button = room.fair_buttons[1]
	_check(fair.tooltip_text.contains("vũ khí đang đeo") and fair.tooltip_text.contains("chỉ số chuẩn"),
		"The Công bằng tooltip says it keeps the worn weapon with standard stats")
	_check(real.button_pressed and not fair.button_pressed and _draws_tick(real) and not _draws_tick(fair),
		"Only the chosen stat rule carries the tick")
	for change: Callable in [
		func() -> void: fair.button_pressed = true,
		func() -> void: room.map_buttons[(room.selected_map + 1) % Maps.Id.size()].pressed.emit(),
	]:
		room.guest_ready_button.pressed.emit()
		_check(room.state.ready[1] and room.state.loadout_locked(1), "Ready P2's bag is locked")
		change.call()
		_check(not room.state.ready[1] and not room.state.loadout_locked(1) and room.play_button.disabled
			and room.toast.visible, "A host setting change asks P2 to confirm again and frees P2's bag")
	_check(fair.button_pressed and _draws_tick(fair) and not _draws_tick(real), "The tick follows the chosen rule")


## The tick is drawn by `_draw_rule_tick` only on the pressed rule.
func _draws_tick(button: Button) -> bool:
	return button.button_pressed and button.draw.get_connections().any(
		func(link: Dictionary) -> bool: return (link.callable as Callable).get_method() == "_draw_rule_tick")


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
		print("PASS: room map, turn clock, stat rule and P2 reconfirm read as the match plays (SD-02 1.2)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
