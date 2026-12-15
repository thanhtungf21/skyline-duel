extends SceneTree
## SD-02 phase 6: one dock (Nhân vật, Túi, Cửa hàng, Xưởng, then the locked Nhiệm vụ and Bạn bè) over the
## lobby and every page it opens.
## On each page the four tiles show in order, their left edge stays put, they cover no button of the
## page, the open page's tile is lit and pressing it again closes the page; Tab walks the dock left to
## right and each tile stays big enough to hit at 640×360.
## Run: godot --headless --path . --script res://tests/dock_pages.gd

const Profile = preload("res://equipment/profile.gd")
const Hud = preload("res://ui/lobby_hud.gd")

const PAGES := ["person", "bag", "shop", "forge"]
## 39×35 px at 640×360 is this size in the 960×540 layout.
const MIN_TILE := Vector2(58.5, 52.5)

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Dock Pages/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	change_scene_to_file("res://ui/lobby.tscn")
	var lobby := await _wait_for("Lobby")
	var menu: Control = lobby.player_menu
	var tiles: Array[Button] = menu.dock_tiles()
	var home_left := tiles[0].get_global_rect().position.x
	_check(tiles.size() == 6, "The dock has six tiles")
	# Every dock and right-column button draws painted art; there is no glyph fallback any more.
	for entry in [["person", "person", "Nhân vật"]] + menu.DOCK + menu.SOON:
		_check(Hud.DOCK_ICONS.has(entry[1]), "%s has a painted dock icon" % entry[2])
	for entry in menu.SIDE:
		_check(Hud.SIDE_ICONS.has(entry[1]), "%s has a painted right-column icon" % entry[2])
		_check(menu.side_buttons[entry[0]].material != null, "%s is greyed while locked" % entry[2])
	for key in ["quest", "friends"]:
		var soon: Button = menu.toolbar[key]
		_check(soon in tiles and soon.disabled and soon.material != null, "%s is a locked grey dock tile" % key)
		soon.pressed.emit()
		_check(menu.current_page == "home", "%s opens nothing yet" % key)
	_check_order(tiles, "home")
	for page in PAGES:
		menu.open_from_dock(page)
		await process_frame
		await process_frame
		_check(menu.current_page == page, "%s opens from the dock" % page)
		_check_order(tiles, page)
		_check(is_equal_approx(tiles[0].get_global_rect().position.x, home_left),
			"%s: the dock keeps its left edge" % page)
		for index in tiles.size():
			_check(tiles[index].button_pressed == (index == PAGES.find(page)), "%s: only its own tile is lit" % page)
			var rect := tiles[index].get_global_rect()
			_check(rect.size.x >= MIN_TILE.x and rect.size.y >= MIN_TILE.y,
				"%s: tile %d is %s, at least 39×35 px at 640×360" % [page, index, rect.size])
			_check(Rect2(Vector2.ZERO, Vector2(960, 540)).encloses(rect), "%s: tile %d stays on screen" % [page, index])
		_check_clear(menu, page, tiles)
	# Shop to Túi: the bag tile is open on the shop and replaces it.
	menu.open("home")
	menu.open_from_dock("shop")
	await process_frame
	_check(not menu.toolbar.bag.disabled, "On the shop the Túi tile stays open")
	menu.toolbar.bag.pressed.emit()
	await process_frame
	_check(menu.current_page == "bag" and menu.page_stack.size() == 1, "Túi from the shop replaces the shop")
	# The tile of the open page closes it, like its ×.
	menu.toolbar.bag.pressed.emit()
	await process_frame
	_check(menu.current_page == "home" and menu.page_stack.is_empty(), "Pressing Túi again closes the bag")
	menu.open_from_dock("person")
	menu.open_from_dock("forge")
	await process_frame
	menu.toolbar.forge.pressed.emit()
	await process_frame
	_check(menu.current_page == "person", "Closing Xưởng from its tile shows the character card under it")
	menu.close_page()
	await process_frame
	# Keyboard: Tab walks the dock left to right, Enter opens the focused tile, Esc closes it.
	tiles[0].grab_focus()
	for index in range(1, tiles.size()):
		await _press_key(KEY_TAB)
		_check(tiles[index].has_focus(), "Tab moves from dock tile %d to %d" % [index - 1, index])
	await _press_key(KEY_LEFT)
	_check(tiles[tiles.size() - 2].has_focus(), "← moves back along the dock")
	await _press_key(KEY_ENTER)
	_check(menu.current_page == "home" and menu.hint.visible
		and menu.hint.get_node("Text").text == "Sắp có · Nhiệm vụ", "Enter on the locked Nhiệm vụ tile only says Sắp có")
	for step in 2:
		await _press_key(KEY_LEFT)
	_check(menu.toolbar.shop.has_focus(), "← walks back to Cửa hàng")
	await _press_key(KEY_ENTER)
	_check(menu.current_page == "shop", "Enter opens the focused tile's page")
	await _press_key(KEY_ESCAPE)
	_check(menu.current_page == "home", "Esc closes it")
	_finish(1 if failed else 0)


func _check_order(tiles: Array[Button], page: String) -> void:
	for index in tiles.size():
		_check(tiles[index].is_visible_in_tree(), "%s: dock tile %d is shown" % [page, index])
		if index > 0:
			_check(tiles[index].get_global_rect().position.x > tiles[index - 1].get_global_rect().end.x - 1.0,
				"%s: tiles stay in order, Nhân vật · Túi · Cửa hàng · Xưởng" % page)
		var label := _caption(tiles[index])
		var width := Hud.FONT.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		_check(width <= label.size.x, "%s: caption '%s' fits its label" % [page, label.text])


func _caption(tile: Button) -> Label:
	for child in tile.get_children():
		if child is Label:
			return child
	return Label.new()


## No visible button of the page lies under a dock tile.
func _check_clear(menu: Control, page: String, tiles: Array[Button]) -> void:
	var holder: Node = {"bag": menu.browser, "shop": menu.shop}.get(page, menu.content)
	if holder == null:
		_check(false, "%s: page node missing" % page)
		return
	for node in holder.find_children("*", "BaseButton", true, false):
		var button := node as BaseButton
		if not button.is_visible_in_tree():
			continue
		var rect := button.get_global_rect()
		for tile in tiles:
			_check(not rect.intersects(tile.get_global_rect()),
				"%s: dock tile '%s' covers the page button '%s' at %s" % [page, tile.get("accessibility_name"),
					button.name, rect])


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
		print("PASS: one dock over the lobby and its pages (SD-02 phase 6)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
