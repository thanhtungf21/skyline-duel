extends SceneTree

## Shared driver for the two UI smoke tests (`tests/ui_smoke_client.gd`, `tests/ui_smoke_battle.gd`):
## an isolated profile directory, the main scene, input helpers and the room → arena handoff.
## Not a test by itself: each test overrides `_run`.

const Maps = preload("res://battle/duel_map.gd")
const Rules = preload("res://battle/match_rules.gd")
const Room = preload("res://ui/room_state.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Shop = preload("res://equipment/shop.gd")
const LootBox = preload("res://equipment/loot_box.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const Level = preload("res://equipment/character_level.gd")
const Rig = preload("res://equipment/avatar_rig.gd")

var failed := false
## Map the last Trận đơn search picked (`_play_from_room`).
var last_found_map := -1


func _initialize() -> void:
	call_deferred("_start")


func _start() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Smoke/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory for UI tests")
		quit(1)
		return
	await _run()
	_finish(int(failed))


## Each smoke test puts its checks here.
func _run() -> void:
	pass


## Opens the game's main scene (the lobby) at 960×540.
func _open_main_scene() -> bool:
	root.size = Vector2i(960, 540)
	var result := change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene")))
	if result != OK:
		_check(false, "Could not load the game's main scene")
		return false
	await scene_changed
	await process_frame
	return true


func _finish(exit_code: int) -> void:
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)



func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)



## Start a duel from the room: P2 gets ready in Khiêu chiến, the host presses Bắt đầu, and the
## search and three-second countdown are fast-forwarded. Remembers the map Trận đơn found.
func _play_from_room() -> Node:
	var room = current_scene
	if room.mode == 2 and not room.state.ready[1]:
		await _mouse_click(room.guest_ready_button.get_global_rect().get_center())
	await _mouse_click(room.play_button.get_global_rect().get_center())
	_check(room.launching(), "Bắt đầu starts the search or the countdown")
	var counted := false
	for frame in range(240):
		if not is_instance_valid(room) or current_scene != room:
			break
		room.state.search_seconds = 0.0
		if room.state.phase == Room.Phase.COUNTDOWN:
			if not counted:
				counted = true
				last_found_map = room.state.found_map
				_check(room.play_button.disabled and room.play_button.text.begins_with("Vào trận") and room.count_label.visible,
					"A found match counts down on a locked Vào trận button")
			room.state.countdown = minf(room.state.countdown, 0.02)
		await process_frame
	await _wait_for_scene("Arena")
	var arena := await _scene()
	await _wait_for_turn_controls(arena)
	return arena



func _wait_for_turn_controls(arena: Node) -> void:
	await _frames(ceili(arena.intro_remaining / Rules.STEP) + 2)


func _wait_for_scene(scene_name: String) -> void:
	for frame in range(10):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.name == scene_name:
			return



func _scene() -> Node:
	for frame in 120:
		if current_scene != null and not current_scene.is_queued_for_deletion():
			return current_scene
		await process_frame
	return current_scene


func _frames(count: int) -> void:
	for frame in count:
		await physics_frame


func _mouse_click(position: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	_mouse(position, true, button)
	await _frames(2)
	_mouse(position, false, button)
	await _frames(2)


func _mouse(position: Vector2, pressed: bool, button := MOUSE_BUTTON_LEFT) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.position = position
	event.global_position = position
	event.pressed = pressed
	root.push_input(event, true)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()
