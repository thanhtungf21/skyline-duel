extends SceneTree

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

const DIRECT_HIT := 220
const P1_OPENING_SEED := 2

var failed := false
## Map the last Trận đơn search picked (`_play_from_room`).
var last_found_map := -1


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Smoke/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory for UI tests")
		quit(1)
		return
	_check_profile_migration()
	_check_complete_armor_and_standard_styles()
	_check_skill_rules()
	_check_rage_rules()
	_check_temple_rules()
	_check_fixed_terrain_movement()
	_check_practice_rules()
	_check_volley_reactions()
	_check_round_aim()
	root.size = Vector2i(960, 540)
	await _check_admin_aim()
	await _check_camera_and_minimap()
	_check_consecutive_turn_intro()
	var result := change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene")))
	if result != OK:
		push_error("Could not load the game's main scene")
		_finish(1)
		return
	await scene_changed
	await process_frame
	await _check_lobby()
	await _check_default_demo_map()
	_check(is_instance_valid(current_scene) and current_scene.name == "Hub", "The arena entry opens the room")
	var room = current_scene
	_check(room.mode == 0 and room.mode_buttons[0].button_pressed, "The arena entry opens the Trận đơn tab")
	_check(room.selected_map == Maps.Id.WIND_TEMPLE, "A fresh room selects Wind Temple by default")
	_check(not room.map_buttons[Maps.Id.WIND_TEMPLE].visible and room.mystery.visible and room.map_title.text == "Bản đồ ngẫu nhiên",
		"Trận đơn hides the map choice and shows a random map")
	_check(not room.play_button.disabled and room.play_caption.text == "Ghép 1v1 · Bản đồ ngẫu nhiên",
		"A host alone can start Trận đơn")
	_check(not current_scene.fair_mode, "Actual stats are the default")
	_check(current_scene.fair_buttons[0].button_pressed and not current_scene.fair_buttons[1].button_pressed,
		"The first stat rule selects actual stats")
	await _mouse_click(current_scene.fair_buttons[1].get_global_rect().get_center())
	_check(current_scene.fair_mode and current_scene.fair_buttons[1].button_pressed
		and not current_scene.fair_buttons[0].button_pressed and current_scene.seat_cards[0].get_node("Meta").text.ends_with("1000 HP"), "The room can switch to fair stats")
	_check(current_scene.mode_buttons[0].button_pressed, "The stat rule does not change the mode tab")
	_check(current_scene.get("weapon_selectors") == null and current_scene.fighter_loadouts[0].get("weapon")
		== Profile.loadout(Profile.load_profile()).get("weapon"), "The room has no weapon picker and P1 takes the bag's weapon")
	await _mouse_click(current_scene.fair_buttons[0].get_global_rect().get_center())
	await _mouse_click(room.play_button.get_global_rect().get_center())
	_check(room.state.phase == Room.Phase.SEARCHING and room.play_button.text.begins_with("Hủy") and room.versus.visible
		and room.mode_buttons[2].disabled, "Bắt đầu in Trận đơn searches behind a Hủy button with a clock")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _frames(2)
	_check(current_scene == room and room.state.phase == Room.Phase.WAITING and room.play_button.text == "Bắt đầu",
		"Escape cancels the search and stays in the room")
	await _mouse_click(room.mode_buttons[2].get_global_rect().get_center())
	_check(room.mode == 2 and room.play_button.disabled and room.play_caption.text == "Chờ P2 chuẩn bị · 1/2 sẵn sàng",
		"Khiêu chiến waits for P2 and says so under Bắt đầu")
	await _mouse_click(room.map_buttons[Maps.Id.SKYTRAIN].get_global_rect().get_center())
	_check(room.room_subtitle.text == "1v1 cùng máy", "Khiêu chiến says it is 1v1 on one machine")
	var caption_rect: Rect2 = room.play_caption.get_rect()
	var gap: float = room.play_button.get_rect().position.x - caption_rect.end.x
	_check(gap >= 0.0 and gap <= 12.0 and caption_rect.position.y >= room.play_button.get_rect().position.y
		and caption_rect.end.y <= room.play_button.get_rect().end.y, "The blocking reason sits right beside Bắt đầu")
	_check(room.map_title.text == "Đoàn Tàu Mây", "Pointer selection updates the map briefing")
	_check(not room.map_buttons[Maps.Id.WIND_TEMPLE].button_pressed, "Only one map is selected")
	var train_button: Button = room.map_buttons[Maps.Id.SKYTRAIN]
	_check(room.map_buttons.size() == 2 and train_button.get_rect().end.y < room.info_rows[0].position.y,
		"Both map buttons fit above the room info")
	await _mouse_click(room.guest_ready_button.get_global_rect().get_center())
	_check(not room.play_button.disabled
		and room.guest_ready_button.text == "Đã chuẩn bị", "P2 Chuẩn bị unlocks Bắt đầu")
	_check(room.play_caption.text == "2/2 sẵn sàng · Đoàn Tàu Mây", "A ready P2 shows 2/2 and the map")
	room.map_buttons[Maps.Id.WIND_TEMPLE].grab_focus()
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await _frames(2)
	_check(room.map_title.text == "Đền Đỉnh Gió", "Keyboard selection updates the map briefing")
	_check(not room.state.ready[1] and room.toast.visible and room.play_button.disabled,
		"Changing the map asks P2 to confirm again")
	await _mouse_click(room.switch_team_button.get_global_rect().get_center())
	var seated: Array = room.seat_cards.filter(func(card: Panel) -> bool: return card.visible and card.get_meta("player") >= 0)
	_check(room.state.players() == [0, 1] and seated.size() == 2 and room.state.seat_of(0) == 0
		and Room.team_of(room.state.seat_of(1)) == 0, "Đổi đội moves P2 only, nobody is added or dropped")
	await _mouse_click(room.guest_ready_button.get_global_rect().get_center())
	_check(room.play_button.disabled and room.play_caption.text == "Đội Cam chưa có người", "An empty team blocks Bắt đầu")
	await _mouse_click(room.seat_cards[3].get_global_rect().get_center())
	_check(room.state.seat_of(1) == 3 and not room.state.ready[1], "Clicking an open seat moves P2 back to Đội Cam")
	_check_room_weapons(current_scene)
	await process_frame
	var arena = await _play_from_room()
	_check(arena.name == "Arena", "Play opens the arena")
	_check(arena.rigs[0].pose(Vector2.ZERO).outfit == "outfit_male_pilot"
		and not arena.rigs[0]._profile_look().is_empty(),
		"The outfit saved in the bag reaches the arena")
	_check(arena.match_state.map_id == Maps.Id.WIND_TEMPLE and arena.get_node("WindTemple").visible,
		"Wind Temple selection loads matching rules and art")
	var shooter: int = arena.match_state.active
	_check(arena.hud.status_label.text.begins_with("Lượt 1/30  ·  P%d" % (shooter + 1)), "HUD announces the drawn opener and turn limit")
	var seat_hp: PackedInt32Array = arena.match_state.max_hp
	var level := Profile.character_level(Profile.load_profile())
	var p2_loadout: Dictionary = arena.fighter_loadouts[1].duplicate()
	p2_loadout.weapon = Catalog.weapon(p2_loadout).item_id
	var p2_stats := Economy.gear_stats({"items": []}, p2_loadout)
	_check(seat_hp[1] == Level.base_hp(level) + floori(p2_stats.defence / 10.0) + int(p2_stats.max_hp)
		and seat_hp[0] >= Level.base_hp(level), "Each seat's max HP comes from the P1 level, Defence and gear (SD-13)")
	_check(arena.hud.hp_labels[1].text == "%d / %d HP" % [seat_hp[1], seat_hp[1]], "HUD shows full HP")
	_check("hướng dẫn" in arena.hud.feedback_label.text, "The feedback line points new players to the guide")
	var toolbar: Panel = arena.hud.combat_panel
	var items: Array[Button] = arena.hud.item_buttons
	_check(toolbar.position.y > arena.hud.map_panel.get_rect().end.y
		and toolbar.get_global_rect().end.y <= arena.hud.help_button.get_global_rect().position.y,
		"The combat column fits below the minimap and above the bottom controls")
	var numbered_items := [Rules.Item.PLUS_TWO, Rules.Item.TRIPLE, Rules.Item.PLUS_ONE, Rules.Item.DAMAGE_50,
		Rules.Item.DAMAGE_40, Rules.Item.DAMAGE_30, Rules.Item.DAMAGE_20, Rules.Item.DAMAGE_10]
	var numbered_buttons: Array[Button] = [items[Rules.Item.PLUS_TWO], items[Rules.Item.TRIPLE], items[Rules.Item.PLUS_ONE],
		arena.hud.damage_buttons[1], arena.hud.damage_buttons[4], arena.hud.damage_buttons[0],
		arena.hud.damage_buttons[3], arena.hud.damage_buttons[2]]
	_check(items[Rules.Item.FREEZE] == null and arena.hud.bag_buttons.size() == 3
		and arena.hud.bag_buttons.all(func(slot: Button) -> bool: return slot.get_parent() == arena.hud.support_panel),
		"The lower group holds the three bag slots, not fixed items (SD-02 4.3)")
	var last_y := -1.0
	for slot in numbered_buttons.size():
		var button := numbered_buttons[slot]
		var shortcut: Label = button.get_child(1)
		_check(button.visible and button.position.y > last_y and shortcut.text == str(slot + 1),
			"Combat slot %d is labeled and in order" % (slot + 1))
		_check(button.size == Vector2(30, 30), "Combat slot %d uses a square frame" % (slot + 1))
		last_y = button.position.y
	_check(items[Rules.Item.TELEPORT].get_child(1).text == "F"
		and items[Rules.Item.TELEPORT].get_parent() == arena.hud.angle_dial.get_parent()
		and not items[Rules.Item.TELEPORT].get_global_rect().intersects(arena.hud.power_strip.get_global_rect())
		and not arena.hud.support_panel.get_global_rect().intersects(arena.hud.dock_bars[0].get_global_rect()),
		"Bay sits by the dial and the center tools fit beside the meters")
	var guard_rect: Rect2 = arena.hud.skill_buttons[Rules.Skill.GUARD].get_global_rect()
	_check(arena.hud.skill_buttons[Rules.Skill.GUARD].get_parent() == items[Rules.Item.TELEPORT].get_parent()
		and not guard_rect.intersects(items[Rules.Item.TELEPORT].get_global_rect())
		and not guard_rect.intersects(arena.hud.power_strip.get_global_rect()),
		"Khiên sits next to Bay on the left of the dock (SD-02 4.3)")
	var hotkeys := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8]
	for slot in hotkeys.size():
		_key(hotkeys[slot], true)
		_key(hotkeys[slot], false)
		var item: int = numbered_items[slot]
		var state: Rules = arena.match_state
		_check(state.item_used(item), "Digit %d uses the labeled item" % (slot + 1))
		var left := state.stamina[state.active]
		_key(hotkeys[slot], true)
		_key(hotkeys[slot], false)
		if item == Rules.Item.PLUS_ONE or item == Rules.Item.PLUS_TWO:
			_check(state.item_uses(item) == 2, "Digit %d uses +1/+2 a second time (SD-07 D7b)" % (slot + 1))
		else:
			_check(state.item_used(item) and state.stamina[state.active] == left,
				"Digit %d pressed again neither cancels nor refunds (SD-07)" % (slot + 1))
		state._clear_loadout()
		state.stamina[state.active] = state.stamina_cap(state.active)
		arena._refresh_hud()
	_key(KEY_9, true)
	_key(KEY_9, false)
	_check(not arena.match_state.item_used(Rules.Item.FREEZE), "Digit 9 does not select Freeze")
	var spawn := Maps.spawn(Maps.DEFAULT_MAP, shooter)
	var inward := 1 if shooter == 0 else -1
	var inward_key := KEY_RIGHT if shooter == 0 else KEY_LEFT
	_key(inward_key, true)
	await _frames(8)
	_key(inward_key, false)
	await _frames(2)
	var after_move: Vector2 = arena.match_state.feet[shooter]
	_check((after_move.x - spawn.x) * inward > 0
		and arena.match_state.stamina[shooter] < arena.match_state.stamina_cap(shooter),
		"Holding the inward arrow walks and spends stamina")
	await _frames(4)
	_check(arena.match_state.feet[shooter] == after_move, "Releasing the arrow stops movement")
	var outward_key := KEY_LEFT if shooter == 0 else KEY_RIGHT
	_key(outward_key, true)
	await _frames(6)
	_key(outward_key, false)
	_check((arena.match_state.feet[shooter].x - after_move.x) * inward < 0,
		"Holding the outward direction moves the active fighter")
	arena.match_state.stamina[shooter] = 0
	var stopped: Vector2 = arena.match_state.feet[shooter]
	arena._walk(inward)
	_check(arena.match_state.facing[shooter] == inward and arena.match_state.feet[shooter] == stopped,
		"Movement controls turn the fighter without walking at zero stamina")
	await _frames(1)
	_check(arena.hud.movement_warning.visible and not arena.hud.feedback_label.visible
		and arena.hud.feedback_label.text == "Thể lực không đủ để di chuyển.",
		"The HUD reports insufficient stamina when movement is attempted")
	arena._restart()
	await _frames(2)
	_check(arena.match_state.feet[shooter] == spawn
		and arena.hud.dock_bars[1].value == arena.match_state.stamina_cap(shooter), "Restart resets position and movement")
	arena.match_state.stamina[shooter] = Rules.ITEM_COSTS[Rules.Item.PLUS_ONE]
	arena._walk(inward)
	await _frames(1)
	_check("Hết thể lực cho +1, +2, x3." in arena.hud.feedback_label.text,
		"Walking below an item's cost names the items it priced out")
	_check("Thiếu 1 thể lực (còn 109, cần 110)" in arena.hud.item_buttons[Rules.Item.PLUS_ONE].tooltip_text,
		"A priced-out item says how much stamina is missing")
	# SD-07 reward balloon: minimap mark, free slot framed and lit, the reward line flies to the toolbar.
	arena.match_state.balloon = Vector2(480, 200)
	arena.match_state.free_item[shooter] = Rules.Item.DAMAGE_30
	arena.match_state.stamina[shooter] = 0
	arena._refresh_hud()
	var free_button: Button = arena.hud.damage_buttons[arena.hud.DAMAGE_ITEMS.find(Rules.Item.DAMAGE_30)]
	_check(arena.hud.free_slot == free_button and not free_button.disabled
		and not (free_button.get_child(0) as Control).dimmed and "Miễn thể lực" in free_button.tooltip_text,
		"The free balloon item stays usable at zero stamina and its slot is marked")
	arena.hud.play_balloon_reward(Vector2(480, 200), Rules.Item.DAMAGE_30, shooter)
	await _frames(2)
	_check(arena.hud.balloon_rewards.size() == 1, "A picked balloon plays its reward on the HUD")
	arena._restart()
	await _frames(2)
	_check(not arena.match_state.has_balloon() and arena.match_state.free_item[shooter] == -1,
		"Restart clears the balloon and the free item")
	arena._restart()
	await _wait_for_turn_controls(arena)
	shooter = arena.match_state.active
	arena.match_state.wind = 2.1

	var angle_before: float = arena.angle
	_key(KEY_UP, true)
	_key(KEY_UP, false)
	await _frames(2)
	_check(is_equal_approx(arena.angle, angle_before + 1.0) and arena.hud.angle_label.text == "%d°" % roundi(angle_before + 1.0),
		"Even a tap between frames adjusts and displays exactly one degree")
	_key(KEY_DOWN, true)
	await _frames(4)
	_check(is_equal_approx(arena.angle, angle_before), "Holding an arrow pauses 0.1 s after the first step (GM-17)")
	# 25 frames held (0.42 s): repeats every 0.04 s from 0.1 s, so about eight more degrees.
	await _frames(21)
	_key(KEY_DOWN, false)
	var repeated_angle: float = arena.angle
	await _frames(8)
	var turned: float = angle_before - repeated_angle
	_check(turned >= 7.0 and turned <= 9.0 and is_equal_approx(arena.angle, repeated_angle),
		"Held aim turns 1° per 0.04 s like DDTank41 and stops immediately at key release (got %s°)" % turned)
	var dial_transform: Transform2D = arena.hud.angle_dial.get_global_transform()
	var dial_point: Vector2 = arena.hud.ANGLE_CENTER + Vector2.from_angle(deg_to_rad(-58.0)) * Vector2(arena.hud.dial_facing, 1) * 19.0
	await _mouse_click(dial_transform * dial_point)
	_check(is_equal_approx(arena.angle, 58.0), "Clicking the dial sets the angle in the active seat's direction")
	_mouse(dial_transform * dial_point, true)
	var aim_drag := InputEventMouseMotion.new()
	aim_drag.position = dial_transform * (arena.hud.ANGLE_CENTER + Vector2.from_angle(deg_to_rad(-65.0)) * Vector2(arena.hud.dial_facing, 1) * 19.0)
	aim_drag.global_position = aim_drag.position
	aim_drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(aim_drag, true)
	_mouse(aim_drag.position, false)
	_check(is_equal_approx(arena.angle, 65.0), "Dragging the dial updates aim in whole degrees")
	_check("sang phải" in arena.hud.wind_label.text, "HUD describes positive wind direction")
	_check(arena.hud.vane_wind == 2.1 and not arena.hud.vane_has_previous,
		"The wind arrow shows the signed field wind and hides history on the first turn")
	_key(KEY_6, true)
	_key(KEY_6, false)
	await _frames(2)
	var thirty: int = Rules.ITEM_COSTS[Rules.Item.DAMAGE_30]
	_check(arena.hud.stamina_bars[shooter].value == arena.match_state.stamina_cap(shooter) - thirty, "The +30% shortcut spends stamina")
	await _mouse_click(arena.hud.damage_buttons[1].get_global_rect().get_center())
	var fifty: int = Rules.ITEM_COSTS[Rules.Item.DAMAGE_50]
	_check(arena.match_state.damage_items.size() == 2 and "×1,8" in arena.last_shot,
		"The +50% button stacks with +30% and reports the total multiplier")
	await _mouse_click(arena.hud.skill_buttons[Rules.Skill.GUARD].get_global_rect().get_center())
	_check(arena.hud.stamina_bars[shooter].value == arena.match_state.stamina_cap(shooter) - thirty - fifty - Rules.SKILL_COSTS[0],
		"The shield button spends stamina")
	_check("Khiên" in arena.hud.stamina_labels[shooter].text, "The HUD shows a shield when armed")
	_check(arena.hud.buff_panel.visible and arena.hud.buff_guard.visible
		and arena.hud.buff_items[Rules.Item.DAMAGE_30].visible and arena.hud.buff_items[Rules.Item.DAMAGE_50].visible,
		"The buff strip shows both damage items and Guard")
	var buffs: Rect2 = arena.hud.buff_panel.get_global_rect()
	var ruler: Rect2 = arena.hud.power_strip.get_global_rect()
	_check(is_equal_approx(buffs.position.x, ruler.position.x) and buffs.end.y < ruler.position.y,
		"The active buffs are aligned above the power ruler")

	arena.hud.restart_button.grab_focus()
	var aim_ticks: int = arena.match_state.aim_ticks
	_key(KEY_SPACE, true)
	await _frames(6)
	_check(arena.power > 0.0 and not arena.match_state.damage_items.is_empty(),
		"Holding Space charges power even when Restart has focus")
	_check("Đang tích lực" in arena.hud.status_label.text, "HUD shows charging state")
	_check(arena.match_state.aim_ticks == aim_ticks and arena.hud.countdown_caption.text == "Tạm dừng",
		"Keyboard charging pauses the aim clock and shows the pause on the HUD")
	_key(KEY_SPACE, false)
	await _frames(2)
	_check(arena.match_state.phase == Rules.Phase.FLIGHT, "Releasing Space launches the shot")
	_check(not arena.rigs[shooter].pose(Vector2.ZERO).weapon_art.is_empty()
		and arena.rigs[1 - shooter].pose(Vector2.ZERO).weapon_art.is_empty(),
		"The launch plays the attack pose only for the shooter")
	_check(not arena.hud.power_enabled, "Aim controls are disabled during flight")
	_check(arena.hud.buff_panel.visible, "The buff strip remains visible during the volley")
	_check(arena.hud.skill_buttons[0].disabled and arena.hud.damage_buttons[0].disabled,
		"Combat skills are disabled during flight")
	_check(arena.hud.last_power > 0.0 and is_equal_approx(arena.hud.last_power * 100.0, roundf(arena.hud.last_power * 100.0)),
		"The released power and its remembered value land on a whole percentage point")

	for frame in range(180):
		if arena.match_state.turn == 2:
			break
		await physics_frame
	_check(arena.match_state.turn == 2, "The shot resolves and passes the turn")
	await _wait_for_turn_controls(arena)
	_check("Lượt 2/30  ·  P%d" % (2 - shooter) in arena.hud.status_label.text, "HUD announces the new shooter")
	_check(arena.hud.power_enabled, "Aim controls are enabled for the next turn")
	_check(not arena.hud.buff_panel.visible, "The next seat starts with an empty buff strip")
	_check(not arena.hud.vane_has_previous and is_equal_approx(arena.match_state.last_aim_wind[shooter], 2.1),
		"The next player's first turn hides the other player's wind history")
	_check(arena.hud.get_node_or_null("fire") == null and not "fire" in arena.hud, "The HUD has no fire button")

	var strip_transform: Transform2D = arena.hud.power_strip.get_global_transform()
	var scale_rect: Rect2 = arena.hud.POWER_SCALE
	for mark in [0.0, 0.01, 0.63, 0.64, 1.0]:
		var ruler_point := strip_transform * Vector2(lerpf(scale_rect.position.x, scale_rect.end.x, mark), scale_rect.position.y + 1.0)
		await _mouse_click(ruler_point)
		_check(is_equal_approx(arena.hud.power_mark, mark) and arena.power == 0.0 and arena.match_state.phase == Rules.Phase.AIM,
			"The ruler sets the exact force mark %s without charging" % mark)
	var ruler_point := strip_transform * Vector2(scale_rect.position.x + scale_rect.size.x * 0.57, 4)
	_mouse(strip_transform * Vector2(scale_rect.get_center().x, 4), true)
	var drag := InputEventMouseMotion.new()
	drag.position = ruler_point
	drag.global_position = ruler_point
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(drag, true)
	_check(is_equal_approx(arena.hud.power_mark, 0.57), "Dragging updates the exact mark before release")
	_mouse(ruler_point, false)
	await _mouse_click(ruler_point, MOUSE_BUTTON_RIGHT)
	_check(arena.hud.power_mark < 0.0 and arena.power == 0.0, "Right click clears the mark without charging")
	aim_ticks = arena.match_state.aim_ticks
	_key(KEY_SPACE, true)
	await _frames(6)
	_check(arena.power > 0.0, "Holding Space charges power")
	_check(arena.match_state.aim_ticks == aim_ticks, "Charging pauses the aim clock")
	_key(KEY_SPACE, false)
	await _frames(2)
	_check(arena.match_state.phase == Rules.Phase.FLIGHT, "Releasing Space fires")

	arena._restart()
	await _wait_for_turn_controls(arena)
	shooter = arena.match_state.active
	_check(arena.match_state.turn == 1 and arena.hud.hp_bars[1].value == arena.match_state.max_hp[1], "Restart resets the match and HUD")
	_check(arena.hud.status_label.text.begins_with("Lượt 1/30  ·  P%d" % (shooter + 1)), "HUD shows the rematch opener")
	_check(arena.hud.stamina_bars[shooter].value == arena.match_state.stamina_cap(shooter) and arena.hud.last_power < 0.0,
		"Restart restores stamina and clears the previous power mark")
	arena.match_state.rage[shooter] = Rules.MAX_RAGE
	await _frames(2)
	_check(arena.hud.rage_bars[shooter].value == Rules.MAX_RAGE and not arena.hud.rage_button.disabled,
		"Full rage updates the meter and enables the button")
	await _mouse_click(arena.hud.rage_button.get_global_rect().get_center())
	_check(arena.match_state.rage_armed and arena.hud.buff_rage.visible, "The rage button arms the next shot and shows the buff")
	_check(arena.match_state.rage[shooter] == 0, "SD-07 D1: arming Pow empties the bar at once")
	_key(KEY_Q, true)
	_key(KEY_Q, false)
	await _frames(1)
	_check(arena.match_state.rage_armed and arena.hud.rage_button.disabled, "Q cannot cancel an armed Pow (SD-07)")
	_check(arena.hud.item_icons[Rules.Item.TRIPLE].locked and arena.hud.item_buttons[Rules.Item.TRIPLE].disabled
		and "Pow" in arena.hud.item_buttons[Rules.Item.TRIPLE].tooltip_text,
		"Pow locks x3: black and white with a padlock and a tooltip naming Pow")
	_check(not arena.hud.item_icons[Rules.Item.PLUS_ONE].locked and not arena.hud.item_buttons[Rules.Item.PLUS_ONE].disabled,
		"SD-07 D2: +1 stays usable after Pow")
	await _mouse_click(arena.hud.item_buttons[Rules.Item.PLUS_ONE].get_global_rect().get_center())
	_check(arena.hud.buff_items[Rules.Item.PLUS_ONE].is_visible_in_tree(),
		"Clicking +1 in the vertical toolbar updates the buff strip")
	await _mouse_click(arena.hud.item_buttons[Rules.Item.PLUS_ONE].get_global_rect().get_center())
	_check(arena.match_state.item_uses(Rules.Item.PLUS_ONE) == 2 and arena.hud.buff_panel.visible,
		"Clicking +1 again uses it a second time instead of clearing it (SD-07 D7b)")
	_check(arena.hud.item_buttons[Rules.Item.PLUS_ONE].disabled and not arena.hud.item_icons[Rules.Item.PLUS_ONE].locked
		and arena.hud.item_icons[Rules.Item.PLUS_TWO].locked, "A full +1/+2/x3 group locks the unused slots only")
	arena.match_state._clear_loadout()
	arena.match_state.rage_armed = false
	arena.match_state.stamina[shooter] = arena.match_state.stamina_cap(shooter)
	var bags := [[], []]
	bags[shooter] = [Rules.Item.TELEPORT, Rules.Item.FREEZE]
	arena.match_state.set_bags(bags)
	arena._refresh_hud()
	var fly_button: Button = arena.hud.item_buttons[Rules.Item.TELEPORT]
	var freeze_button: Button = arena.hud.bag_buttons[1]
	_check(freeze_button.is_visible_in_tree() and not freeze_button.disabled and arena.hud.bag_icons[1].item == Rules.Item.FREEZE
		and arena.hud.bag_icons[0].item == Rules.Item.TELEPORT and arena.hud.bag_empty_labels[2].visible,
		"Bag slots follow the room bag in order and an empty slot says Trống")
	await _mouse_click(freeze_button.get_global_rect().get_center())
	_check(arena.match_state.item_used(Rules.Item.FREEZE) and arena.match_state.bag_spent[shooter][1],
		"The bag slot uses carried Freeze")
	_check(arena.hud.bag_buttons[0].disabled and arena.hud.bag_icons[0].locked, "Freeze locks the bought Bay slot")
	await _mouse_click(arena.hud.bag_buttons[2].get_global_rect().get_center())
	_check(arena.last_shot.begins_with("Ô túi 3 · Trống"), "Clicking an empty bag slot says why")
	_key(KEY_1, true)
	_key(KEY_1, false)
	_check(arena.last_shot.begins_with("+2 · Không dùng cùng Băng"), "A locked number key says why on the feedback line")
	_check(fly_button.disabled and arena.hud.item_icons[Rules.Item.TELEPORT].locked
		and arena.hud.item_icons[Rules.Item.PLUS_ONE].locked, "Freeze locks Bay and +1")
	_key(KEY_F, true)
	_key(KEY_F, false)
	_check(arena.match_state.item_used(Rules.Item.FREEZE) and not arena.match_state.item_used(Rules.Item.TELEPORT),
		"F cannot swap a used Freeze for Bay")
	arena.match_state._clear_loadout()
	arena.match_state.stamina[shooter] = arena.match_state.stamina_cap(shooter)
	arena._refresh_hud()
	_key(KEY_F, true)
	_key(KEY_F, false)
	await _frames(1)
	_check(arena.match_state.item_used(Rules.Item.TELEPORT) and arena.hud.buff_items[Rules.Item.TELEPORT].is_visible_in_tree(),
		"F uses Bay and shows it above the power ruler")
	_check(arena.hud.dial_min == 0.0 and arena.hud.dial_max == 90.0, "Bay activates the expanded angle range")
	arena._advance_rigs()
	var bay_rig = arena.rigs[shooter]
	_check(bay_rig.fly_throw and bay_rig._hand().get("action") == "throw" and bay_rig._hand().has("held")
		and bay_rig._weapon_id() == Catalog.weapon(bay_rig.loadout).combat.id,
		"Bay throws the paper plane from the hand while the equipped weapon stays slung, like DDTank41")
	_key(KEY_F, true)
	_key(KEY_F, false)
	_check(arena.match_state.item_used(Rules.Item.TELEPORT), "F does not cancel a used Bay")
	# SD-07 D3 would carry Bay's stamina into the pass delay; start the pass checks from a plain loadout.
	arena.match_state._clear_loadout()
	arena.match_state.stamina[shooter] = arena.match_state.stamina_cap(shooter)
	arena._refresh_hud()
	arena.match_state.rage[shooter] = 0
	arena.match_state.wind = 2.1
	await _mouse_click(arena.hud.pass_button.get_global_rect().get_center())
	_check(arena.match_state.active == 1 - shooter and arena.match_state.turn == 2
		and arena.match_state.rage[shooter] == Rules.PASS_RAGE, "The pass button hands the turn over with rage")
	_check("bỏ lượt" in arena.last_shot, "The feedback line reports the pass")
	await _wait_for_turn_controls(arena)
	arena.match_state.wind = -3.4
	_key(KEY_P, true)
	_key(KEY_P, false)
	await _frames(2)
	_check(arena.match_state.active == shooter and arena.match_state.turn == 3, "P passes the turn too")
	_check(arena.hud.vane_has_previous and is_equal_approx(arena.hud.vane_previous, 2.1),
		"Hiệp trước compares against the same seat's previous playable turn")
	await _check_charge_cycle(arena)
	arena._restart()
	await _wait_for_turn_controls(arena)
	shooter = arena.match_state.active
	_check(arena.match_state.map_id == Maps.DEFAULT_MAP, "Restart keeps the selected map")
	_check(not arena.hud.help_open(), "The guide starts closed")
	_check(arena.hud.item_buttons[0].text.is_empty() and "Space" in arena.hud.power_strip.tooltip_text,
		"The compact HUD keeps input hints in tooltips")
	aim_ticks = arena.match_state.aim_ticks
	_key(KEY_SPACE, true)
	await _frames(3)
	_check(arena.power > 0.0, "A shot was charging before opening the guide")
	_key(KEY_H, true)
	_key(KEY_H, false)
	await process_frame
	_check(arena.hud.help_open(), "H opens the guide")
	_key(KEY_SPACE, false)
	var guide_angle: float = arena.angle
	var guide_feet: Vector2 = arena.match_state.feet[shooter]
	_key(KEY_RIGHT, true)
	_key(KEY_UP, true)
	_key(KEY_3, true)
	_key(KEY_3, false)
	await _mouse_click(arena.hud.power_strip.get_global_transform() * arena.hud.POWER_BAR.get_center())
	_key(KEY_RIGHT, false)
	_key(KEY_UP, false)
	_check(arena.angle == guide_angle and arena.match_state.feet[shooter] == guide_feet,
		"The open guide blocks keyboard aiming and movement")
	_check(arena.power == 0.0 and arena.match_state.phase == Rules.Phase.AIM and not arena.match_state.item_used(Rules.Item.PLUS_ONE),
		"Opening the guide cancels a charge and blocks firing and item shortcuts")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await process_frame
	_check(not arena.hud.help_open() and current_scene == arena, "Escape closes the guide before leaving")
	await _frames(3)
	_check(arena.match_state.aim_ticks < aim_ticks and arena.match_state.turn == 1,
		"Canceling the charge resumes the same turn clock")
	await _mouse_click(arena.hud.help_button.get_global_rect().get_center())
	_check(arena.hud.help_open(), "The ? button opens the guide")
	await _mouse_click(arena.hud.help_close.get_global_rect().get_center())
	_check(not arena.hud.help_open(), "The close button dismisses the guide")
	await _check_duel_reward(arena)
	_key(KEY_ESCAPE, true)
	for frame in range(4):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.name == "Hub":
			break
	_check(is_instance_valid(current_scene) and current_scene.name == "Hub", "Escape returns to the hub")
	_key(KEY_ESCAPE, false)
	await _mouse_click(current_scene.map_buttons[Maps.Id.SKYTRAIN].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_shop_buttons[0].get_global_rect().get_center())
	_check(current_scene.purchased_loadouts[0][0] == Rules.Item.FREEZE,
		"Clicking the Freeze icon adds it to P1's purchased slots")
	await _mouse_click(current_scene.purchase_buttons[0].get_global_rect().get_center())
	_check(current_scene.purchased_loadouts[0][0] == -1, "Clicking a carried icon removes it")
	await _mouse_click(current_scene.purchase_seat_buttons[1].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_shop_buttons[1].get_global_rect().get_center())
	_check(current_scene.purchased_loadouts[1][0] == Rules.Item.TELEPORT, "The shop adds to the selected seat")
	await _mouse_click(current_scene.purchase_buttons[3].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_seat_buttons[0].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_shop_buttons[0].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_shop_buttons[0].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_shop_buttons[0].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_shop_buttons[1].get_global_rect().get_center())
	_check("đầy" in current_scene.purchase_status.text and current_scene.purchased_loadouts[0].count(Rules.Item.FREEZE) == 3,
		"A full bag refuses another item and explains why")
	await _mouse_click(current_scene.purchase_buttons[1].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_buttons[2].get_global_rect().get_center())
	var empty_wallet := Profile.load_profile().duplicate(true)
	empty_wallet.wallet.gold = 0
	var ledger_size: int = empty_wallet.ledger.size()
	_check(Economy._buy_battle_items(empty_wallet, 1) != OK and empty_wallet.wallet.gold == 0
		and empty_wallet.ledger.size() == ledger_size, "Insufficient gold leaves the wallet and ledger unchanged")
	var gold_before: int = Economy.balance(Profile.load_profile(), "gold")
	arena = await _play_from_room()
	_check(Economy.balance(Profile.load_profile(), "gold") == gold_before - Economy.BATTLE_ITEM_PRICE
		and arena.match_state.item_charges[0].get(Rules.Item.FREEZE, 0) == 1,
		"Starting the match charges the selected item and carries one use")
	var freeze_slot: int = arena.match_state.bags[0].find(Rules.Item.FREEZE)
	if arena.match_state.active != 0:
		_check(arena.hud.bag_buttons.all(func(slot: Button) -> bool: return slot.disabled),
			"P2 does not see P1's purchased Freeze")
		await _mouse_click(arena.hud.pass_button.get_global_rect().get_center())
		await _wait_for_turn_controls(arena)
	var bought_freeze: Button = arena.hud.bag_buttons[freeze_slot]
	_check(arena.match_state.active == 0 and bought_freeze.is_visible_in_tree() and not bought_freeze.disabled,
		"P1's purchased Freeze appears when P1 can use it")
	await _mouse_click(bought_freeze.get_global_rect().get_center())
	_check(arena.match_state.item_used(Rules.Item.FREEZE), "The purchased Freeze button works after entering from the room")
	arena.match_state._clear_loadout()
	arena.match_state.stamina[0] = arena.match_state.stamina_cap(0)
	arena._refresh_hud()
	_check(arena.match_state.map_id == Maps.Id.SKYTRAIN and arena.get_node("Skytrain").visible,
		"Skytrain selection opens its own arena")
	_check(not arena.practice and "Chơi lại" in arena.hud.restart_button.tooltip_text, "Duel matches keep the duel HUD")
	_check(arena.hud.item_buttons[0].visible and not arena.hud.items_off_label.visible,
		"Standard combat items remain available")
	_key(KEY_3, true)
	_key(KEY_3, false)
	_key(KEY_F, true)
	_key(KEY_F, false)
	_check(not arena.match_state.item_used(Rules.Item.TELEPORT), "F respects the room item switch")
	_check(arena.match_state.can_use_item(Rules.Item.PLUS_ONE), "Standard combat items are available without purchase")
	_check(arena.match_state.can_use_item(Rules.Item.DAMAGE_30) and arena.hud.damage_buttons[0].visible,
		"Damage items stay available when match items are off")
	arena._restart()
	_check(arena.match_state.items_enabled and arena.match_state.item_charges[0].get(Rules.Item.FREEZE, 0) == 0,
		"Restart does not restore purchased items")
	_check(arena.hud.bag_empty_labels.all(func(label: Label) -> bool: return label.visible),
		"Restart clears the purchased Freeze slot")
	await _wait_for_turn_controls(arena)
	await _check_practice_flow()
	if not failed:
		print("PASS: lobby, player toolbar, shop, bag, wallet, workshop, room tabs, all maps, movement, aim, fire, skills, damage, HUD, restart, practice range and return paths")
	_finish(int(failed))


func _finish(exit_code: int) -> void:
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)


func _check_complete_armor_and_standard_styles() -> void:
	var profile := Profile._starter_profile()
	var armor := "shirt_commander"
	var parts := Catalog.clothing_parts(armor).values()
	profile.items = profile.items.filter(func(record: Dictionary) -> bool: return record.item_id not in parts)
	var price := Economy.price(Economy.Action.BUY, armor)
	profile.wallet.bound = price - 1
	_check(Economy._transact(profile, Economy.Action.BUY, armor) != OK
		and parts.all(func(id: String) -> bool: return Profile.item_record(profile, id).is_empty()),
		"An unaffordable armor kit grants none of its parts")
	profile.wallet.bound = price
	_check(Economy._transact(profile, Economy.Action.BUY, armor) == OK and profile.wallet.bound == 0
		and parts.all(func(id: String) -> bool: return Profile.is_active(Profile.item_record(profile, id))),
		"One purchase grants shirt, pants and boots together")
	# Legacy save: the Ống gió carried an upgrade and were worn; they retire and Sấm Sét inherits it.
	profile.items.append({"instance_id": "old-clay", "item_id": "weapon_clay", "enhance_level": 2, "composition": {"luck": 3}})
	profile.items.append({"instance_id": "old-standard", "item_id": "weapon_standard"})
	profile.loadouts[0].slots.weapon = "weapon_clay"
	profile.blowpipes_retired = false
	var migrated := Profile._upgrade(profile)
	var heir := Economy.upgrade_stats(migrated, {"weapon": "weapon_lightning"})
	_check(heir.attack == 0 and heir.luck == 30
		and Economy.weapon_level(migrated, Catalog.item("weapon_lightning")) == 2
		and Economy.weapon_combat(migrated, {"weapon": "weapon_lightning"}).damage == 266
		and Profile.item_record(migrated, "weapon_clay").is_empty()
		and Profile.item_record(migrated, "weapon_standard").is_empty()
		and migrated.loadouts[0].slots.weapon == "weapon_lightning",
		"The retired Ống gió hand their upgrade to Sấm Sét and leave the save")
	_check(Profile._upgrade(migrated.duplicate(true)) == migrated, "Retiring the Ống gió twice changes nothing")
	# Regression: Sấm Sét already composed in another family keeps it and takes the best rank per family.
	var composed := {"loadouts": [], "blowpipes_retired": false, "items": [
		{"instance_id": "basic-weapon_lightning", "item_id": "weapon_lightning", "composition": {"defence": 4, "luck": 1}},
		{"instance_id": "old-clay", "item_id": "weapon_clay", "enhance_level": 2, "composition": {"luck": 3}},
		{"instance_id": "old-brass", "item_id": "weapon_brass", "composition": {"luck": 2, "attack": 2}}]}
	Profile._retire_blowpipes(composed)
	var composed_heir := Profile.item_record(composed, "weapon_lightning")
	_check(composed_heir.get("composition", {}) == {"defence": 4, "luck": 3, "attack": 2},
		"Sấm Sét keeps a family only it had and takes the best rank per family from the Ống gió")
	var composed_again: Dictionary = composed.duplicate(true)
	composed_again.blowpipes_retired = false
	Profile._retire_blowpipes(composed_again)
	_check(composed_again.items == composed.items, "Retiring a composed Sấm Sét twice changes nothing")
	var xp_only := {"loadouts": [], "blowpipes_retired": false, "items": [
		{"instance_id": "basic-weapon_lightning", "item_id": "weapon_lightning", "composition": {"agility": 2}},
		{"instance_id": "old-clay", "item_id": "weapon_clay", "enhance_level": 3}]}
	Profile._retire_blowpipes(xp_only)
	_check(Profile.item_record(xp_only, "weapon_lightning").get("composition", {}) == {"agility": 2},
		"Ống gió with an upgrade but no Hợp thành leave the composition of Sấm Sét alone")
	for weapon: Dictionary in Catalog.options("weapon"):
		var expected := 225 if weapon.item_id == "weapon_cannon" else (230 if weapon.item_id in ["weapon_minotaur", "weapon_boomerang"] else 220)
		_check(Economy.weapon_damage(weapon, 0) == expected, "Base damage matches the Gunny baseline for %s" % weapon.name)
		# Special weapons (Búa Minotaur, Boomerang, from the chest) sit outside the WOW point budget.
		if not weapon.get("special", false):
			var base := Economy.weapon_attributes(weapon, 0)
			var last := Economy.weapon_attributes(weapon, 12)
			_check(base.attack + base.defence + base.agility + base.luck == 418
				and last.attack + last.defence + last.agility + last.luck == 650,
				"The basic weapon has the WOW point budget at +0 and +12")
	var cannon := Catalog.item("weapon_cannon")
	_check(Economy.weapon_damage(cannon, 1) == 248 and Economy.weapon_damage(cannon, 5) == 362,
		"Cannon enhancement rounds the final damage from its 225 baseline")
	var cannon_milestones := [
		{"attack": 275, "defence": 66, "agility": 44, "luck": 33},
		{"attack": 330, "defence": 79, "agility": 52, "luck": 39},
		{"attack": 330, "defence": 79, "agility": 52, "luck": 39},
		{"attack": 429, "defence": 102, "agility": 68, "luck": 51},
	]
	var milestone_levels := [7, 8, 11, 12]
	for i in milestone_levels.size():
		var level: int = milestone_levels[i]
		_check(Economy.weapon_attributes(cannon, level) == cannon_milestones[i],
			"All four Cannon attributes match the Gunny baseline at +%d" % level)


func _check_profile_migration() -> void:
	var legacy := {
		"schema_version": 1, "active_loadout_id": "default",
		"items": [
			{"instance_id": "original-hat", "item_id": "hat_scout"},
			{"instance_id": "original-kit", "item_id": Economy.FORGE_ITEM},
			{"instance_id": "original-set", "item_id": "outfit_female_courier"},
		],
		"loadouts": [{"id": "default", "set_overlay": true, "frame": "female",
			"slots": {"hat": "original-hat", "shirt": "original-kit", "outfit": "original-set"}}],
	}
	var file := FileAccess.open(Profile.PATH, FileAccess.WRITE)
	if file == null:
		_check(false, "A v1 fixture can be written in the isolated profile directory")
		return
	file.store_string(JSON.stringify(legacy))
	file.close()
	var legacy_look := Profile.loadout(Profile.load_profile())
	_check(not legacy_look.has("hat") and not legacy_look.has("outfit") and legacy_look.frame == "female"
		and Catalog.wears_clothing_parts(legacy_look, Economy.FORGE_ITEM),
		"A v1 profile repairs its approved kit and drops unavailable attire from the active look")
	var unavailable := {"shirt": "shirt_quilt", "hat": "hat_scout", "hair": "hair_ponytail", "weapon": "weapon_cannon"}
	# The front figure shows the NV0e base clothes; the battle model still falls back to the Pilot kit.
	var base_art := ProfileArt.look(Catalog.battle_look(unavailable))
	_check(Catalog.playable_loadout(unavailable) == {"weapon": "weapon_cannon"} and base_art.get("body") == 0
		and not Catalog.fitting_look(unavailable).has("shirt"),
		"An expired or retired outfit resolves to the compatible base art without equipping extra stats")
	_check(Economy.use_stone(Economy.StoneAction.ENHANCE, Economy.FORGE_ITEM, Stones.key("enhance", 1), "migration") == OK,
		"A wallet transaction migrates a v1 profile")
	var migrated := Profile.load_profile()
	_check(Profile.owned_count(migrated, "hair_bob") == 1
		and Profile.owned_count(migrated, "hair_tousled") == 1
		and Profile.owned_count(migrated, "hair_swept") == 0,
		"An existing profile receives Bob once and keeps Swept as a shop offer")
	_check(int(migrated.schema_version) == Profile.VERSION
		and Profile.item_record(migrated, "hat_scout").instance_id == "original-hat"
		and Economy.balance(migrated, "gold") == int(Profile.STARTING_WALLET.gold),
		"Migration preserves archived item IDs and enhancement costs no Gold")
	_check(Profile.item_record(migrated, "outfit_female_courier").instance_id == "original-set"
		and Catalog.offer("glasses_mist").is_empty() and Economy.transact(Economy.Action.BUY, "glasses_mist") != OK
		and Profile.save_loadout(migrated, {"hat": "hat_scout"}) == ERR_INVALID_DATA,
		"Archived items keep their instance but cannot be purchased or equipped")
	for id: String in Catalog.HIDDEN_HATS:
		var fixture := migrated.duplicate(true)
		fixture.items.append({"instance_id": "hidden-hat-fixture", "item_id": id})
		fixture.loadouts[0].slots.hat = "hidden-hat-fixture"
		_check(not Profile.loadout(fixture).has("hat")
			and fixture.loadouts[0].slots.hat == "hidden-hat-fixture"
			and fixture.items.back().item_id == id,
			"A saved hidden hat stays owned but is excluded from the active look: %s" % id)
	var basic_weapons: Array = migrated.items.filter(func(record: Dictionary) -> bool:
		return Catalog.item(record.item_id).has("combat"))
	_check(basic_weapons.size() == 9 and Profile.item_record(migrated, "weapon_minotaur").is_empty()
		and Profile.item_record(migrated, "weapon_boomerang").is_empty(),
		"Existing profiles receive all nine basic weapons once, never the chest-only Búa Minotaur or Boomerang")
	var outfit_id := "outfit_male_wind_ninja"
	var outfit_instance: String = Profile.item_record(migrated, outfit_id).instance_id
	var dressed := Profile.loadout(migrated)
	dressed.outfit = outfit_id
	dressed.weapon = "weapon_lightning"
	dressed.frame = "male"  # the v1 fixture is female (playable since MB-6); the ninja Set is male
	_check(Profile.save_loadout(migrated, dressed) == OK, "An existing profile can save a granted outfit")
	var reopened := Profile.load_profile()
	_check(Profile.loadout(reopened) == dressed and Profile.item_record(reopened, outfit_id).instance_id == outfit_instance,
		"Reopening restores an available Set with the same instance")
	_check_stones()
	DirAccess.remove_absolute(Profile.PATH)
	if FileAccess.file_exists(Profile.BACKUP):
		DirAccess.remove_absolute(Profile.BACKUP)


func _check_stones() -> void:
	var enhance := Economy.StoneAction.ENHANCE
	var compose := Economy.StoneAction.COMPOSE
	var merge := Economy.StoneAction.MERGE
	var target := Economy.FORGE_ITEM
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = 100_000
		var armour := Profile.item_record(data, target)
		armour.enhance_level = 0
		armour.enhance_xp = 0
		return OK) == OK, "The stone fixture starts the armour at +0")
	for tier in range(2, 6):
		_check(Economy.use_stone(enhance, target, Stones.key("enhance", tier), "enhance-%d" % tier) == OK
			and Economy.level(Profile.load_profile()) == tier - 1, "A tier %d stone reaches +%d for sure" % [tier, tier - 1])
	var tier_five_enhance := Stones.key("enhance", 5)
	var tier_one_enhance := Stones.key("enhance", 1)
	_check(is_equal_approx(Stones.enhance_chance(9, 5, 3), 57.6) and Stones.enhance_chance(5, 5, 2) == 100.0
		and is_equal_approx(Stones.enhance_chance(1, 1, 1), 80.0)
		and is_equal_approx(Stones.enhance_chance(12, 5, 3, true), 9.0)
		and Stones.enhance_chance(1, 1, 4) == 0.0,
		"Enhancement chance follows gunny-online: base × 2^(tier−1) × stones, ×1.25 with luck, 1–3 stones")
	_check(is_equal_approx(Stones.enhance_chance(9, 1, 1, Stones.LUCKY_15), 1.2 * 1.15)
		and is_equal_approx(Stones.enhance_chance(9, 1, 1, Stones.LUCKY), 1.5)
		and is_equal_approx(Stones.enhance_chance(9, 1, 1, Stones.LUCKY_50), 1.8)
		and is_equal_approx(Stones.enhance_chance(9, 1, 1, Stones.PROTECT), 1.2)
		and Economy.charm_price(Stones.LUCKY_15) == 120 and Economy.charm_price(Stones.LUCKY_50) == 600,
		"Luck charms multiply by 1.15, 1.25 and 1.5 and cost 120, 200 and 600 Gold")
	var mixed := Profile.load_profile()
	var mixed_armour := Profile.item_record(mixed, target)
	mixed_armour.enhance_level = 8
	mixed_armour.enhance_xp = Stones.LEVEL_XP[8]
	mixed.stones[tier_one_enhance] = 2
	mixed.stones[tier_five_enhance] = 1
	var recipe := {"stones": {tier_one_enhance: 2, tier_five_enhance: 1}, "lucky": Stones.LUCKY}
	_check(is_equal_approx(Economy.enhance_preview(mixed, target, recipe).chance, 27.0),
		"Mixed tiers add their chances before the luck multiplier")
	_check(Economy._enhance(mixed, target, recipe, "mixed-miss", 0.9) == OK
		and Economy.stone_receipt(mixed, "mixed-miss").stones == {
			tier_one_enhance: -2, tier_five_enhance: -1, Stones.LUCKY: -1}
		and Stones.count(mixed, tier_one_enhance) == 0 and Stones.count(mixed, tier_five_enhance) == 0
		and Economy.level(mixed) == 7,
		"A mixed-tier miss spends each selected stack and records the downgrade")
	mixed.stones[tier_one_enhance] = 2
	_check(Economy._enhance(mixed, target, recipe, "mixed-miss", 0.9) == ERR_ALREADY_EXISTS
		and Economy._enhance(mixed, target, recipe, "mixed-short", 0.0) == ERR_CANT_ACQUIRE_RESOURCE
		and Stones.count(mixed, tier_one_enhance) == 2,
		"A replay or a short stack leaves the remaining stones available")
	var request := Economy.enhance_request(tier_one_enhance)
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.stones[tier_one_enhance] = 4
		return Economy._enhance(data, target, request, "enhance-miss", 0.99)) == OK,
		"A missed enhancement records its transaction")
	var missed := Profile.load_profile()
	_check(not Economy.stone_receipt(missed, "enhance-miss").success and Economy.level(missed) == 4
		and Stones.count(missed, tier_one_enhance) == 3 and int(missed.wallet.gold) == 100_000,
		"A miss below +5 keeps the level, spends the stone and costs no Gold")
	_check(Profile.update(func(data: Dictionary) -> Error:
		return Economy._enhance(data, target, request, "enhance-hit", 0.0)) == OK
		and Economy.level(Profile.load_profile()) == 5, "A hit raises the armour to +5")
	_check(Profile.update(func(data: Dictionary) -> Error:
		var armour := Profile.item_record(data, target)
		armour.enhance_level = 11
		armour.enhance_xp = Stones.LEVEL_XP[11]
		data.stones[tier_one_enhance] = 4
		return Economy._enhance(data, target, request, "enhance-cap", 0.0)) == OK
		and Economy.level(Profile.load_profile()) == 12
		and Economy.upgrade_stats(Profile.load_profile(), {"shirt": target}).guard == roundi(60 * pow(1.1, 12) - 60)
		and Economy.upgrade_stats(Profile.load_profile(), {"shirt": target}).defence == 0,
		"Armour reaches the same +12 cap as weapons and adds Hộ giáp ×1.1 per level, never Thủ")
	_check(Economy.can_enhance(Catalog.item("hat_chieftain")) and not Economy.can_enhance(Catalog.item("glasses_round"))
		and Economy.can_forge(Catalog.item("glasses_round")) and not Economy.can_forge(Catalog.item("hair_short")),
		"Only hats, shirts and weapons enhance; glasses compose; hair does neither")
	_check(Economy.enhance(target, Economy.enhance_request(""), "empty") != OK
		and Economy.enhance_problem(Profile.load_profile(), target, Economy.enhance_request(tier_five_enhance, 4)) != "",
		"Enhancement needs one to three stones")
	var previous := Profile.load_profile()
	var level_one := Stones.key("enhance", 1)
	_check(Economy.use_stone(enhance, target, level_one, "capped") != OK
		and Stones.count(Profile.load_profile(), level_one) == Stones.count(previous, level_one),
		"Enhancement cap preserves stones")
	var fixture_id := Stones.key("defence", 1)
	_check(Economy.use_stone(merge, "", fixture_id, "merge") == OK
		and Economy.use_stone(merge, "", fixture_id, "merge") == ERR_ALREADY_EXISTS
		and Stones.count(Profile.load_profile(), fixture_id) == 0
		and Stones.count(Profile.load_profile(), Stones.key("defence", 2)) == 1,
		"Four stones merge into one of the same family and retry is idempotent")
	var attack := Stones.key("attack", 1)
	_check(Profile.update(func(data: Dictionary) -> Error:
		return Economy._use_stone(data, compose, target, attack, "first-compose", 0.0)) == OK,
		"Tier 1 composition succeeds")
	var record := Profile.item_record(Profile.load_profile(), target)
	_check(record.composition.attack == 1 and Economy.use_stone(compose, target, attack, "same-tier") != OK,
		"Hợp thành refuses an equal or lower tier")
	var tier_five := Stones.key("attack", 5)
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.stones[tier_five] = 2
		return Economy._use_stone(data, compose, target, tier_five, "miss", 0.99)) == OK,
		"Failed composition records its transaction")
	var after := Profile.load_profile()
	_check(not Economy.stone_receipt(after, "miss").success and Stones.count(after, tier_five) == 1
		and Profile.item_record(after, target).composition.attack == 1,
		"A miss consumes the stone but preserves the old attribute")
	# XR-N1: luck charms multiply the Hợp thành chance, capped at 100%, and are spent either way.
	_check(Stones.compose_chance(5, Stones.LUCKY_50) == 7.5 and Stones.compose_chance(4, Stones.LUCKY) == 12.5
		and Stones.compose_chance(1, Stones.LUCKY_50) == 100.0 and Stones.compose_chance(3) == 30.0,
		"Luck charms multiply the Hợp thành chance up to 100%")
	var luck_five := Stones.key("luck", 5)
	var agility_five := Stones.key("agility", 5)
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[luck_five] = 1
		data.stones[agility_five] = 1
		data.stones[Stones.LUCKY_50] = 1
		data.stones[Stones.LUCKY_15] = 1
		data.stones.erase(Stones.LUCKY)
		data.wallet.gold = maxi(Economy.balance(data, "gold"), 2000)
		return OK)
	_check(Economy.stone_problem(Profile.load_profile(), compose, target, luck_five, Stones.LUCKY).begins_with("Đã hết"),
		"Hợp thành refuses a luck charm the player does not have")
	_check(Profile.update(func(data: Dictionary) -> Error:
		return Economy._use_stone(data, compose, target, luck_five, "charm-hit", 0.07, Stones.LUCKY_50)) == OK
		and Economy.stone_receipt(Profile.load_profile(), "charm-hit").success
		and Stones.count(Profile.load_profile(), Stones.LUCKY_50) == 0,
		"A 50% luck charm turns a 7 roll into a tier 5 hit and is spent")
	_check(Profile.update(func(data: Dictionary) -> Error:
		return Economy._use_stone(data, compose, target, agility_five, "charm-miss", 0.9, Stones.LUCKY_15)) == OK
		and not Economy.stone_receipt(Profile.load_profile(), "charm-miss").success
		and Stones.count(Profile.load_profile(), Stones.LUCKY_15) == 0,
		"A luck charm is spent on a Hợp thành miss too")
	_check(Profile.update(func(data: Dictionary) -> Error:
		return Economy._use_stone(data, compose, target, tier_five, "hit", 0.0)) == OK
		and Economy.upgrade_stats(Profile.load_profile(), {"shirt": target}).attack == 50,
		"Successful tier 5 composition replaces the bonus and feeds equipped gear")
	_check(Economy.use_stone(merge, "", tier_five, "cap-merge") != OK, "Tier 5 cannot be merged")
	_check(Stones.merge_chance("enhance", 3) == 90.0 and Stones.merge_chance("attack", 3) == 100.0
		and Stones.merge_chance("enhance", 4) == 70.0 and Stones.merge_chance("luck", 4) == 70.0
		and Stones.merge_chance("luck", 5) == 0.0, "Dung luyện chances follow DDTank41")
	var merge_source := Stones.key("agility", 4)
	var merge_product := Stones.key("agility", 5)
	var products := Stones.count(Profile.load_profile(), merge_product)
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.stones[merge_source] = Stones.MERGE_COUNT
		data.wallet.gold = maxi(Economy.balance(data, "gold"), 1000)
		return Economy._use_stone(data, merge, "", merge_source, "merge-miss", 0.7)) == OK
		and not Economy.stone_receipt(Profile.load_profile(), "merge-miss").success
		and Stones.count(Profile.load_profile(), merge_source) == 0
		and Stones.count(Profile.load_profile(), merge_product) == products,
		"A missed Dung luyện spends all four stones and makes nothing")
	var standard := Catalog.item("weapon_lightning")
	var weapon_stone := Stones.key("enhance", 5)
	_check(Profile.update(func(data: Dictionary) -> Error:
		var weapon := Profile.item_record(data, "weapon_lightning")
		if weapon.is_empty():
			weapon = Profile.new_item("weapon_lightning")
			data.items.append(weapon)
		weapon.enhance_level = 5
		weapon.enhance_xp = 153
		weapon.composition = {"attack": 2}
		data.stones[weapon_stone] = 8
		return OK) == OK, "The weapon fixture starts with a saved old +5 upgrade")
	for attempt in 7:
		_check(Profile.update(func(data: Dictionary) -> Error:
			return Economy._enhance(data, "weapon_lightning", Economy.enhance_request(weapon_stone), "weapon-milestone-%d" % attempt, 0.0)) == OK,
			"A weapon enhancement goes through a real forge transaction")
		var data := Profile.load_profile()
		var level := Economy.weapon_level(data, standard)
		_check(level == 6 + attempt, "Weapon levels survive reloading at every milestone")
		var attributes := Economy.weapon_attributes(standard, level)
		var expected_attack: int = attributes.attack + 20
		_check(Economy.gear_stats(data, {"weapon": "weapon_lightning"}).attack == expected_attack,
			"The milestone scales weapon points, then adds composition")
		if level == 12:
			var combat := Economy.weapon_combat(data, {"weapon": "weapon_lightning"})
			_check(combat.damage == 690 and is_equal_approx(combat.attack_multiplier, 1.0 + expected_attack / 1000.0)
				and is_equal_approx(combat.armor, Rules.damage_reduction(combat.guard, float(attributes.defence)))
				and combat.agi == attributes.agility
				and combat.luck == attributes.luck and is_equal_approx(combat.crit, Rules.crit_chance(attributes.luck, expected_attack)),
				"The +12 weapon upgrade reaches the combat config on all four attributes")
	_check(Economy.use_stone(enhance, "weapon_lightning", weapon_stone, "weapon-cap") != OK
		and Stones.count(Profile.load_profile(), weapon_stone) == 1, "Weapon +12 rejects another stone")
	_check(Profile.update(func(data: Dictionary) -> Error:
		var weapon := Profile.item_record(data, "weapon_lightning")
		weapon.enhance_level = 6
		weapon.enhance_xp = Stones.LEVEL_XP[6]
		data.stones[Stones.key("enhance", 1)] = 3
		data.stones[Stones.LUCKY] = 1
		data.stones[Stones.PROTECT] = 1
		return Economy._enhance(data, "weapon_lightning", Economy.enhance_request(Stones.key("enhance", 1), 1, true, true),
			"weapon-protected", 0.99)) == OK, "A protected attempt records its transaction")
	var guarded := Profile.load_profile()
	_check(Economy.weapon_level(guarded, standard) == 6 and Stones.count(guarded, Stones.LUCKY) == 0
		and Stones.count(guarded, Stones.PROTECT) == 0, "Protection keeps +6 on a miss and both charms are spent")
	_check(Economy.enhance_problem(guarded, "weapon_lightning", Economy.enhance_request(Stones.key("enhance", 1), 1, true)) != "",
		"A charm cannot be used without stock")
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.key("enhance", 1)] = 3
		data.stones[Stones.LUCKY_15] = 2
		data.stones[Stones.LUCKY_50] = 2
		data.stones[Stones.PROTECT] = 1
		return Economy._enhance(data, "weapon_lightning", Economy.enhance_request(Stones.key("enhance", 1), 1, Stones.LUCKY_50, true),
			"weapon-luck-50", 0.99)) == OK, "An attempt with the 50% luck charm records its transaction")
	var one_charm := Profile.load_profile()
	_check(Stones.count(one_charm, Stones.LUCKY_50) == 1 and Stones.count(one_charm, Stones.LUCKY_15) == 2
		and one_charm.ledger[-1].stones.get(Stones.LUCKY_50) == -1 and not one_charm.ledger[-1].stones.has(Stones.LUCKY_15),
		"An attempt spends only the one luck charm it names")
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = Economy.charm_price(Stones.PROTECT) + 50
		return Economy._buy_charm(data, Stones.PROTECT)) == OK
		and Stones.count(Profile.load_profile(), Stones.PROTECT) == 1
		and Economy.balance(Profile.load_profile(), "gold") == 50
		and Profile.load_profile().ledger[-1].operation == "buy_charm",
		"A protection charm is bought for gold at the forge")
	_check(Economy.charm_problem(Profile.load_profile(), Stones.LUCKY) == "Thiếu Vàng"
		and Profile.update(func(data: Dictionary) -> Error: return Economy._buy_charm(data, Stones.LUCKY)) != OK,
		"A charm purchase is refused without enough gold")
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.PROTECT] = 0
		return OK)
	_check(Profile.update(func(data: Dictionary) -> Error:
		return Economy._enhance(data, "weapon_lightning", Economy.enhance_request(Stones.key("enhance", 1), 2),
			"weapon-drop", 0.99)) == OK
		and Economy.weapon_level(Profile.load_profile(), standard) == 5
		and Stones.count(Profile.load_profile(), Stones.key("enhance", 1)) == 0,
		"An unprotected miss from +5 or higher drops one level")


func _check_room_weapons(room) -> void:
	var saved: Array[Dictionary] = room.fighter_loadouts.duplicate(true)
	var legacy := {"weapon": "weapon_fruit"}
	_check(Catalog.demo_loadout(legacy).weapon == Catalog.DEMO_DEFAULT_WEAPON
		and legacy.weapon == "weapon_fruit", "A legacy weapon falls back to Cannon for the demo without rewriting the loadout")
	_check(not Catalog.demo_loadout({"hat": "hat_chieftain"}).has("weapon"), "No worn weapon stays empty for the room to refuse")
	# Chest-only weapons (Búa Minotaur, Boomerang) show on the player's seat only once won; the guest seat lists all.
	var chest_only := Catalog.DEMO_WEAPONS.filter(func(id: String) -> bool:
		return Catalog.item(id).get("acquisition", "") == "chest")
	_check(chest_only == ["weapon_minotaur", "weapon_boomerang"], "Búa Minotaur and Boomerang come only from the chest")
	# P1 fights with the bag's weapon, P2 with Sấm Sét; the room offers no picker (2026-12-14).
	_check(room.fighter_loadouts[1].get("weapon") == Catalog.DEMO_DEFAULT_WEAPON, "P2 takes Sấm Sét by default")
	room.fighter_loadouts[0].weapon = "weapon_lightning"
	room.fighter_loadouts[1].weapon = "weapon_grenade"
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.key("enhance", 2)] = Stones.count(data, Stones.key("enhance", 2)) + 1
		return OK) == OK, "The room fixture holds a sure-hit enhancement stone")
	_check(Economy.use_stone(Economy.StoneAction.ENHANCE, "weapon_lightning",
		Stones.key("enhance", 2), "room-weapon-enhancement") == OK, "The worn weapon can be enhanced")
	var fair = load("res://battle/wind_temple.tscn").instantiate()
	fair.fair_mode = true
	fair.fighter_loadouts = room.fighter_loadouts.duplicate(true)
	root.add_child(fair)
	fair.set_physics_process(false)
	_check(fair.match_state.max_hp == PackedInt32Array([1000, 1000])
		and fair.match_state.weapons[0].id == "lightning" and fair.match_state.weapons[1].id == "grenade"
		and fair.match_state.weapons[0].damage == 220 and not fair.match_state.weapons[0].has("agi"),
		"Fair mode keeps weapon mechanics and ignores equipment upgrades")
	_check(fair.rigs[0].loadout.get("weapon") == "weapon_lightning"
		and fair._volley_weapon() == "lightning", "Fair mode uses the selected weapon appearance and effects")
	var before_forfeit := Profile.load_profile()
	fair.hud.set_help_open(true)
	for child in fair.hud.help_panel.get_children():
		if child is Button and child.text == "P1 đầu hàng":
			child.pressed.emit()
			break
	fair.hud.show_rewards(fair.match_state)
	_check(fair.match_state.winner == 1 and "Đầu hàng" in fair.hud.reward_message.text,
		"Surrender reports the winner and reason in the result")
	fair._claim_duel_reward(0)
	var after_forfeit := Profile.load_profile()
	_check(fair.hud.reward_cards[0].disabled and not fair.hud.reward_room.disabled
		and Economy.balance(after_forfeit, "gold") == Economy.balance(before_forfeit, "gold")
		and after_forfeit.xp == before_forfeit.xp and after_forfeit.glass_shards == before_forfeit.glass_shards,
		"Surrendering P1 cannot receive gold, shards or XP and may leave")
	_check(not fair.match_state._wind_locked, "The Fair room never applies the rookie wind lock")
	fair.queue_free()
	for action in ["_request_restart", "_request_return"]:
		var leaving = load("res://battle/wind_temple.tscn").instantiate()
		root.add_child(leaving)
		leaving.set_physics_process(false)
		leaving.call(action)
		_check(leaving.match_state.finish_reason == "surrender" and leaving.match_state.winner == 1,
			"%s during a duel records P1 surrender" % action)
		leaving.queue_free()
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fair_mode = false
	arena.fighter_loadouts = room.fighter_loadouts.duplicate(true)
	root.add_child(arena)
	arena.set_physics_process(false)
	_check(arena.match_state._wind_locked == (arena.seat_levels[0] > 0 and arena.seat_levels[0] <= Rules.WIND_ROOKIE_MAX_LEVEL),
		"Actual-stat rooms keep the rookie wind lock by level")
	_check(arena.match_state.weapons[0].id == "lightning" and arena.match_state.weapons[1].id == "grenade"
		and arena.match_state.active == 0, "Selected weapons and agility reach the match")
	_check(arena.match_state.weapons[0].damage == 242 and arena.match_state.weapons[1].damage == 220,
		"The match uses enhanced P1 damage and the stock P2 weapon")
	arena.match_state.weapons[0].crit = 0.0
	arena.match_state._apply_blast(arena.match_state.fighter(1).get_center(), 1.0, Rules.Ammo.NORMAL)
	var attacker: Dictionary = arena.match_state.weapons[0]
	var defender: Dictionary = arena.match_state.weapons[1]
	var reduction := Rules.damage_reduction(defender.guard, defender.defence)
	var expected_damage := roundi(242.0 * attacker.attack_multiplier * (1.0 - reduction))
	_check(defender.armor >= Rules.damage_reduction(0.0, 275.0) and attacker.attack_multiplier >= 1.033
		and arena.match_state.health[1] == arena.match_state.max_hp[1] - expected_damage, "A hit applies enhanced damage, attack and defence")
	# SD-12 GM-10: every bullet that takes HP floats its own number; a critical one is flagged and named in the feedback line.
	arena._consume_events()
	_check(arena.damage_popups.size() == 1 and arena.damage_popups[0].seat == 1
		and arena.damage_popups[0].amount == expected_damage and not arena.damage_popups[0].crit,
		"A plain hit floats one number with the HP lost over the target")
	arena.match_state.weapons[0].crit = 1.0
	arena.match_state._apply_blast(arena.match_state.fighter(1).get_center(), 1.0, Rules.Ammo.NORMAL)
	arena._consume_events()
	var crit_popup: Dictionary = arena.damage_popups.back()
	_check(arena.damage_popups.size() == 2 and crit_popup.crit and crit_popup.duration == arena.CRIT_POPUP_DURATION
		and crit_popup.anchor != arena.damage_popups[0].anchor and "Bạo kích" in arena.volley_notes,
		"A critical hit floats a separate critical number and notes Bạo kích")
	# Review R1: bullets of one volley land frames apart; a later number never reuses a slot still on screen.
	arena.damage_popups.clear()
	for bullet in 3:
		for popup in arena.damage_popups:
			popup.age += 0.2
		arena._spawn_damage_popup(1, 205, true)
	var anchors: Array = arena.damage_popups.map(func(popup: Dictionary) -> Vector2: return popup.anchor)
	_check(anchors[0] != anchors[1] and anchors[1] != anchors[2] and anchors[0] != anchors[2],
		"Staggered bullets of one volley float at separate spots")
	arena._restart()
	_check(arena.damage_popups.is_empty(), "Restart clears floating numbers")
	_check(arena.match_state.weapons[0].id == "lightning" and arena.match_state.weapons[0].damage == 242,
		"Restart retains the room selection and enhanced damage")
	arena.queue_free()
	room.fighter_loadouts.assign(saved)


func _check_charge_cycle(arena) -> void:
	arena._restart()
	await _wait_for_turn_controls(arena)
	arena.match_state.aim_ticks = 2
	_key(KEY_SPACE, true)
	var third_frames := roundi(arena.CHARGE_SECONDS / 3.0 / Rules.STEP)
	await _frames(third_frames)
	_check(absf(arena.power - 1.0 / 3.0) < 0.02 and not arena.charge_returning,
		"After a third of the charge time the power bar reaches one third")
	var peak_frames := roundi(arena.CHARGE_SECONDS / Rules.STEP)
	await _frames(peak_frames - third_frames + 20)
	_check(arena.charge_returning and arena.power > 0.0 and arena.power < 1.0 and arena.match_state.aim_ticks == 2,
		"A held charge rebounds from full power even when the turn clock is nearly out")
	var shown_power: float = arena.hud.power_value
	_key(KEY_SPACE, false)
	_check(arena.match_state.phase == Rules.Phase.FLIGHT and is_equal_approx(arena.hud.last_power, shown_power),
		"Releasing during rebound launches at the displayed power")

	arena._restart()
	await _wait_for_turn_controls(arena)
	var shooter: int = arena.match_state.active
	_key(KEY_SPACE, true)
	await _frames(peak_frames * 2 + 4)
	_check(arena.match_state.turn == 2 and arena.match_state.phase == Rules.Phase.AIM and arena.power == 0.0
		and arena.match_state.rage[shooter] == 0 and arena.match_state.flights.is_empty() and arena.hud.last_power < 0.0,
		"Returning to zero loses exactly one duel turn without a projectile or manual-pass rage")
	_key(KEY_SPACE, false)
	await _frames(4)
	_check(arena.match_state.turn == 2 and arena.match_state.phase == Rules.Phase.AIM,
		"Releasing the expired charge cannot fire on the new turn")
	await _check_ddtank_controls(arena)


## SD-12 GM-17: DDTank41 controls. Space alone charges in whole 1% steps (4.0 s to full), a click on the
## ruler only moves the mark, W/S turn like ↑/↓ (1° at once, then 25° a second after 0.1 s), A/D walk, and
## Space held while walking waits for the fighter to stop.
func _check_ddtank_controls(arena) -> void:
	arena._restart()
	await _wait_for_turn_controls(arena)
	_check(is_equal_approx(arena.CHARGE_SECONDS, 4.0), "The bar fills in 4.0 s (got %s)" % arena.CHARGE_SECONDS)
	_key(KEY_SPACE, true)
	var whole := true
	for frame in 50:
		await _frames(1)
		whole = whole and is_equal_approx(arena.power * 100.0, roundf(arena.power * 100.0))
	_check(whole and absf(arena.power - 0.20) <= 0.011, "Charging moves in whole percents, 1%% per 0.04 s (got %s after 50 frames)" % arena.power)
	_key(KEY_SPACE, false)
	await _frames(1)
	_check(arena.match_state.phase == Rules.Phase.FLIGHT and is_equal_approx(arena.hud.last_power * 100.0,
		roundf(arena.hud.last_power * 100.0)), "Space fires a whole percent")

	arena._restart()
	await _wait_for_turn_controls(arena)
	var bar: Vector2 = arena.hud.power_strip.get_global_transform() * arena.hud.POWER_BAR.get_center()
	_mouse(bar, true)
	await _frames(30)
	_check(arena.power == 0.0 and arena.charge_source == arena.ChargeSource.NONE and arena.hud.power_mark > 0.0,
		"Holding the mouse on the track sets the mark and does not charge")
	_mouse(bar, false)
	await _frames(2)
	_check(arena.match_state.phase == Rules.Phase.AIM, "Releasing the mouse on the track does not fire")

	var start: float = clampf(45.0, arena.match_state.min_angle(), arena.match_state.max_angle() - 20.0)
	arena._set_angle(start)
	_key(KEY_W, true)
	await _frames(1)
	_check(is_equal_approx(arena.angle, start + 1.0), "W turns the gun up 1° at once")
	await _frames(30)
	var held: float = arena.angle - start
	_check(held >= 10.0 and held <= 14.0, "Holding W turns about 25° a second after 0.1 s (got %s° in 0.5 s)" % held)
	_key(KEY_W, false)
	var top: float = arena.angle
	_key(KEY_S, true)
	_key(KEY_S, false)
	await _frames(1)
	_check(is_equal_approx(arena.angle, top - 1.0), "S turns the gun down 1°")

	var feet: Vector2 = arena.match_state.feet[arena.match_state.active]
	_key(KEY_D, true)
	await _frames(6)
	_check(arena.match_state.feet[arena.match_state.active] != feet, "D walks like →")
	_key(KEY_SPACE, true)
	await _frames(6)
	_check(arena.charge_source == arena.ChargeSource.NONE and arena.power == 0.0, "Space waits while the fighter walks")
	_key(KEY_D, false)
	await _frames(6)
	_check(arena.charge_source == arena.ChargeSource.KEYBOARD, "The held Space charges once the fighter stops")
	_key(KEY_SPACE, false)
	await _frames(2)


func _check_duel_reward(arena) -> void:
	var before := Profile.load_profile()
	arena._restart()
	arena.match_state.wind = 0.0
	arena.match_state.health[1 - arena.match_state.active] = 1
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.angle = 45.0
	arena.power = 0.48
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	for step in range(210):
		if arena.match_state.phase == Rules.Phase.FINISHED:
			break
		await physics_frame
	var hud = arena.hud
	_check(arena.match_state.phase == Rules.Phase.FINISHED and hud.reward_open()
		and hud.reward_title.text == "P%d thắng trận" % (arena.match_state.winner + 1)
		and hud.reward_cards.size() == 3 and hud.reward_cards[0].has_focus(),
		"An actual finishing shot opens the reward draw and focuses the first card")
	var unclaimed := Profile.load_profile()
	var shooter_won: bool = arena.match_state.winner == 0
	var level := Level.level_for_xp(int(before.get("xp", 0)))
	var expected_xp := Level.duel_xp(shooter_won, arena.match_state.damage_dealt[0], 1 if shooter_won else 0, level, level)
	_check(arena.reward_xp == expected_xp and int(unclaimed.xp) == int(before.get("xp", 0)) + expected_xp
		and arena.reward_xp_before == int(before.get("xp", 0)),
		"A finished duel credits P1's experience at once, without waiting for a card (SD-13)")
	_check(("+%d KN" % expected_xp) in hud.reward_xp_label.text, "The reward strip shows the experience just earned")
	hud.show_rewards(arena.match_state, Level.xp_for_level(13) - 5, 32)
	_check(hud.reward_xp_label.text.begins_with("Lên cấp 13!") and "HP %d → %d" % [Level.base_hp(12), Level.base_hp(13)]
		in hud.reward_xp_label.text and not hud.reward_xp_bar.visible, "A level-up names the new level and base HP")
	hud.show_rewards(arena.match_state, arena.reward_xp_before, arena.reward_xp)
	_check(Economy.grant_duel_xp(arena.reward_match_id, expected_xp) == ERR_ALREADY_EXISTS
		and int(Profile.load_profile().xp) == int(unclaimed.xp), "A duel's experience is credited only once")
	_check(Economy.balance(unclaimed, "gold") == Economy.balance(before, "gold")
		and int(unclaimed.glass_shards) == int(before.glass_shards), "Rewards wait for a card choice")
	for key in [KEY_ESCAPE, KEY_R, KEY_H]:
		_key(key, true)
		_key(key, false)
	_check(current_scene == arena and hud.reward_open() and not hud.help_open(),
		"Match shortcuts cannot dismiss the unclaimed reward draw")
	var gold := Economy.REWARD_GOLD + int(arena.reward_bonuses[1])
	await _mouse_click(hud.reward_cards[1].get_global_rect().get_center())
	var after := Profile.load_profile()
	_check("+%d Vàng" % gold in hud.reward_cards[1].text
		and not hud.reward_replay.disabled and not hud.reward_room.disabled
		and Economy.balance(after, "gold") == Economy.balance(before, "gold") + gold
		and int(after.glass_shards) == int(before.glass_shards) + Economy.REWARD_SHARDS,
		"The chosen card reveals the credited Gold and shard and enables navigation")
	await _mouse_click(hud.reward_cards[2].get_global_rect().get_center())
	_check(Economy.reward_duel(arena.reward_match_id) == ERR_ALREADY_EXISTS
		and Economy.balance(Profile.load_profile(), "gold") == Economy.balance(after, "gold"),
		"A second card and a replayed receipt cannot pay twice")
	var completed_id: String = arena.reward_match_id
	await _mouse_click(hud.reward_replay.get_global_rect().get_center())
	_check(not hud.reward_open() and arena.match_state.phase == Rules.Phase.AIM
		and arena.reward_match_id != completed_id, "Playing again resets the draw for the next duel")

	# Exercise the same end-of-match transition for a tie and a failed save.
	Profile.update(func(profile: Dictionary) -> Error:
		profile.wallet.gold = Profile.MAX_BALANCE
		return OK)
	arena.match_state.health[0] = 0
	arena.match_state.health[1] = 0
	arena.match_state.winner = -1
	arena.match_state.phase = Rules.Phase.FINISHED
	await process_frame
	await physics_frame
	await process_frame
	_check(hud.reward_open() and hud.reward_title.text == "Hòa trận", "A tie opens the same reward draw")
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await process_frame
	_check(hud.reward_cards[0].text == "Thử lưu lại" and hud.reward_cards[1].disabled
		and not hud.reward_room.disabled and hud.reward_replay.disabled,
		"A failed save allows retrying the same card or leaving the room")
	Profile.update(func(profile: Dictionary) -> Error:
		profile.wallet.gold = after.wallet.gold
		return OK)
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await process_frame
	_check(hud.reward_replay.has_focus() and int(Profile.load_profile().glass_shards) == int(after.glass_shards) + Economy.REWARD_SHARDS,
		"Enter retries the selected reward and focuses replay after a successful save")


## SD-12 GM-11: the camera frames the seat on turn, follows the shot, and the minimap frame and clicks move it.
func _check_camera_and_minimap() -> void:
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	var state: Rules = arena.match_state
	state.wind = 0.0
	var hud = arena.hud
	var view: Rect2 = arena.view_rect()
	_check(view.size == Maps.VIEW_SIZE and view.has_point(state.feet[state.active]), "The camera opens on the seat on turn")
	_check(arena.position == -view.position and hud.view_rect == view, "The world scrolls under a still HUD and the minimap frame matches")
	_check(not view.has_point(state.feet[1 - state.active]), "On the wide field the opponent starts outside the view")
	arena._toggle_peek()
	for step in 120:
		await physics_frame
	_check(arena.view_rect().has_point(state.feet[1 - state.active]), "V shows the opponent")
	arena._toggle_peek()
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = hud.MAP_AREA.position + Vector2(72, 40)
	hud._on_map_input(event)
	_check(arena.camera_manual and arena.camera_manual_center.is_equal_approx(Vector2(720, 400)),
		"A minimap click looks at the matching field point")
	for step in 120:
		await physics_frame
	_check(arena.view_rect().get_center().distance_to(Vector2(720, 400)) < 4.0, "The camera reaches the minimap point")
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	_check(not arena.camera_manual and not arena.camera_peek, "Charging brings the camera back to the shooter")
	arena.angle = 45.0
	arena.power = 0.6
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	var followed := true
	for step in 400:
		await physics_frame
		if state.phase != Rules.Phase.FLIGHT:
			break
		if step > 30 and not arena.view_rect().grow(40.0).has_point(state.projectile):
			followed = false
	_check(followed, "The camera keeps the shot in view")
	var shooter_after: int = state.active
	for step in 150:
		await physics_frame
	_check(arena.view_rect().has_point(state.feet[shooter_after]), "After the blast the camera moves to the next seat")
	arena.queue_free()
	await process_frame


func _check_admin_aim() -> void:
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await _wait_for_turn_controls(arena)
	arena.match_state.wind = 0.0
	arena._set_angle(20.0)
	var button: Button = arena.hud.admin_aim_button
	_check(button != null and button.visible and not button.disabled, "The debug HUD exposes the aim calculator")
	if button != null:
		await _mouse_click(button.get_global_rect().get_center())
		# The default Sấm Sét's launch point includes the MB-21 ground sink.
		_check(arena.angle == 20.0 and arena.hud.power_mark == 0.57 and "Trúng thẳng" in arena.last_shot
			and arena.match_state.turn == 1 and arena.match_state.flights.is_empty(),
			"The admin button places the recommended angle and power mark without firing (got %s°, %s)"
				% [arena.angle, arena.hud.power_mark])
		arena._update_admin_path()
		_check(arena.admin_trace and arena.admin_path.size() > 2 and arena.admin_impact.is_finite(),
			"The admin calculator draws a red preview path to the predicted impact")
		arena._set_angle(35.0)
		var previous_end: Vector2 = arena.admin_impact
		arena._update_admin_path()
		_check(arena.admin_impact != previous_end, "The admin preview follows the angle")
	arena._set_angle(45.0)
	var shortcut := InputEventKey.new()
	shortcut.keycode = KEY_D
	shortcut.ctrl_pressed = true
	shortcut.shift_pressed = true
	shortcut.pressed = true
	root.push_input(shortcut)
	_check(arena.hud.power_mark == 0.48, "Ctrl+Shift+D calculates aim in a debug match (got %s)" % arena.hud.power_mark)
	arena.free()


func _check_volley_reactions() -> void:
	# On the temple with no wind, 45° at 48% hits the other seat and 20° at 40% hits the gate.
	var cases := [
		["Freeze hits", Rules.Item.FREEZE, 0, 45.0, 0.48, false, "P2 bị đóng băng"],
		["Freeze misses", Rules.Item.FREEZE, 0, 20.0, 0.40, true, "Băng trượt"],
		["P1 teleports", Rules.Item.TELEPORT, 0, 45.0, 0.48, false, "P1 đã bay tới chỗ mới"],
		["P2 teleports", Rules.Item.TELEPORT, 1, 45.0, 0.48, false, "P2 đã bay tới chỗ mới"],
		["P1 teleports under cooldown", Rules.Item.TELEPORT, 0, 45.0, 0.48, false, "P1 đã bay tới chỗ mới", true],
		["Normal shot hits", -1, 0, 45.0, 0.48, false, "P2 mất"],
		["Normal shot misses", -1, 0, 20.0, 0.40, true, "Chạm đá"],
		["Normal shot hits self", -1, 0, 80.0, 0.0, true, "P1 mất"],
		["Normal shot leaves the arena", -1, 0, 45.0, 1.0, true, "ra ngoài sân"],
	]
	for shot: Array in cases:
		var arena = load("res://battle/wind_temple.tscn").instantiate()
		root.add_child(arena)
		arena.set_physics_process(false)
		var shooter: int = shot[2]
		arena.match_state.active = shooter
		arena.match_state.wind = 0.0
		var bay_cooldown := shot.size() > 7
		if bay_cooldown:
			arena.match_state.delay[1 - shooter] = 10000
		if shot[0] == "Normal shot hits self":
			# SD-09: a 0% drop lands 29 px from the feet, past Sấm Sét's 26.4 px reach; Lựu Đạn's 47 px hole reaches it.
			arena.match_state.weapons[shooter].crater = 47.0
		if shot[1] >= 0:
			arena._use_item(shot[1])
		arena._start_charge(arena.ChargeSource.KEYBOARD)
		arena.angle = shot[3]
		arena.power = shot[4]
		arena._release_charge(arena.ChargeSource.KEYBOARD)
		var turn_before: int = arena.match_state.turn
		var bay_flash := false
		for _step in range(400):
			if arena.match_state.phase != Rules.Phase.FLIGHT:
				break
			arena._advance_shot()
			if not arena.teleport_visual.is_empty():
				# Bay lands at once like DDTank41: the shooter stands on the new spot and the turn has already passed.
				bay_flash = true
				_check(arena.match_state.phase == Rules.Phase.AIM and arena.match_state.turn == turn_before + 1
					and arena.teleport_visual.get("seat", -1) == shooter
					and arena.teleport_visual.get("to", Vector2.INF) == arena.match_state.feet[shooter],
					"%s moves the shooter and changes the turn on landing" % shot[0])
				arena.teleport_visual.age = arena.TELEPORT_FLASH_DURATION - Rules.STEP * 0.5
				arena._physics_process(Rules.STEP)
				_check(arena.teleport_visual.is_empty(), "%s clears the Bay flash on time" % shot[0])
		_check(arena.match_state.phase != Rules.Phase.FLIGHT and shot[6] in arena.last_shot,
			"%s resolves with the expected feedback" % shot[0])
		_check((arena.rigs[shooter]._shake == 0.0) == shot[5], "%s reacts according to the outcome" % shot[0])
		_check(arena.rigs[1 - shooter]._shake == INF, "%s never shakes the other seat" % shot[0])
		if shot[1] == Rules.Item.TELEPORT:
			_check(bay_flash, "%s flashes both Bay spots" % shot[0])
		if bay_cooldown:
			arena._refresh_hud()
			var bay: Button = arena.hud.item_buttons[Rules.Item.TELEPORT]
			_check(bay.disabled and "Hồi sau 1 lượt nữa" in bay.tooltip_text and arena.hud.item_icons[Rules.Item.TELEPORT].charges == 1,
				"Bay HUD reports the remaining cooldown on the slot and in its tooltip")
			arena._pass_turn()
			_check(not bay.disabled and arena.match_state.charges_left(Rules.Item.TELEPORT) == 1,
				"Bay HUD re-enables when the cooldown expires")
		arena.free()
	var teleport_arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(teleport_arena)
	teleport_arena.set_physics_process(false)
	_check(is_equal_approx(teleport_arena.TELEPORT_FLASH_DURATION, 0.3),
		"The Bay flash lasts 0.3 s and never holds the turn")
	teleport_arena.volley_shooter = 0
	var origin: Vector2 = teleport_arena.match_state.feet[0]
	teleport_arena.match_state.events.clear()
	teleport_arena.match_state.events.append({"type": "teleport", "from": origin, "to": origin, "ok": false})
	teleport_arena._consume_events()
	_check(teleport_arena.teleport_visual.is_empty(), "Blocked teleport produces no teleport visual")
	var reduced_before := Rig.reduced_motion
	Rig.reduced_motion = true
	teleport_arena.match_state.events.append({"type": "teleport", "from": origin, "to": origin + Vector2(100, 0), "ok": true})
	teleport_arena._consume_events()
	_check(teleport_arena.teleport_visual.is_empty() and not teleport_arena.rigs[0].is_flying(),
		"Reduced motion teleports immediately without flight or moving streaks")
	Rig.reduced_motion = reduced_before
	teleport_arena.free()


## SD-12 GM-14: ↑/↓ and the angle dial re-aim the rounds still waiting in a +1/+2 volley.
func _check_round_aim() -> void:
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.intro_remaining = 0.0
	var state: Rules = arena.match_state
	state.wind = 0.0
	arena._use_item(Rules.Item.PLUS_TWO)
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.angle = 50.0
	arena.power = 0.6
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	_check(state.next_round_pending() and "Viên 2/3" in arena.last_shot and arena.hud.dial_enabled,
		"A +2 volley announces the second round and keeps the angle dial live")
	var up := InputEventKey.new()
	up.keycode = KEY_UP
	up.pressed = true
	arena._input(up)
	up = up.duplicate()
	up.pressed = false
	arena._input(up)
	_check(is_equal_approx(state.next_round_angle(), 51.0) and is_equal_approx(arena.angle, 51.0)
		and "51°" in arena.last_shot, "↑ during the volley re-aims the next round by one degree")
	arena.hud.angle_selected.emit(55.0)
	_check(is_equal_approx(state.next_round_angle(), 55.0), "The angle dial re-aims the next round")
	var second_round_angle := NAN
	for _step in range(600):
		if state.phase != Rules.Phase.FLIGHT:
			break
		arena._physics_process(Rules.STEP)
		if is_nan(second_round_angle) and state.flights.any(func(flight: Dictionary) -> bool: return flight.round == 1):
			second_round_angle = state.next_round_angle()
			_check(state.flights.any(func(flight: Dictionary) -> bool: return flight.round == 0),
				"The second round leaves while the first is still airborne")
	_check(second_round_angle == 55.0, "The second round leaves at the re-aimed angle")
	_check(state.phase == Rules.Phase.AIM and arena.hud.dial_enabled and not state.next_round_pending(),
		"After the volley the dial belongs to the next aim phase")
	arena.queue_free()


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)


func _check_lobby() -> void:
	var lobby = await _scene()
	_check(lobby.name == "Lobby", "Game opens in the lobby")
	var menu = lobby.player_menu
	var browser = menu.browser
	_check(not lobby.area_buttons["practice"].disabled, "The practice range is open")
	_check(lobby.area_buttons["duel"].has_focus(), "The arena entry has keyboard focus")

	await _mouse_click(menu.identity.get_global_rect().get_center())
	_check(menu.current_page == "person" and is_instance_valid(menu.portrait), "The player portrait opens the profile on the island")
	_check(menu.stat_chips.size() == 4 and menu.stat_chips.all(func(chip: Label) -> bool:
		var font := chip.get_theme_font("font")
		var points := chip.get_theme_font_size("font_size")
		var widest := font.get_string_size("9999", HORIZONTAL_ALIGNMENT_LEFT, -1, points).x
		return widest <= chip.size.x and menu.content.get_global_rect().encloses(chip.get_global_rect())),
		"Person stat chips fit four-digit values without trimming")
	var hub_summary := Economy.profile_summary(Profile.load_profile(), Catalog.demo_loadout(Profile.loadout(Profile.load_profile())))
	var hub_attack: String = "%s %s" % [menu.stat_chips[0].get_meta("caption").text, menu.stat_chips[0].text]
	_check(hub_attack == "Công %d" % hub_summary.stats.attack, "The Person card shows total Công from the shared summary")
	_check(menu.content.get_global_rect().end.y <= menu.toolbar_panel.get_global_rect().position.y,
		"The Person page stays above the toolbar")
	var retired := ["hat_scout", "glasses_mist", "shirt_quilt"]
	for slot: String in ["hair", "outfit"]:
		for definition: Dictionary in Catalog.options(slot):
			if not Catalog.can_equip(definition.item_id):
				retired.append(definition.item_id)
	_check(Profile.update(func(data: Dictionary) -> Error:
		for id: String in retired:
			data.items.append(Profile.new_item(id))
		# SD-16: the shop sells this Set, so a new guest starts without it.
		for id: String in ["outfit_male_wind_ninja"]:
			if Profile.item_record(data, id).is_empty():
				data.items.append(Profile.new_item(id))
		return OK) == OK, "The fixture owns archived clothes and the shop Set")
	await _mouse_click(menu.toolbar.bag.get_global_rect().get_center())
	_check(menu.current_page == "bag" and browser.visible, "The toolbar opens the owned inventory")
	_check(retired.all(func(id: String) -> bool: return not browser.visible_ids.has(id)),
		"The bag hides retired clothing even when the profile owns it")
	_check(Catalog.offers().all(func(offer: Dictionary) -> bool: return not retired.has(offer.item_id)),
		"The shop hides every incompatible hair and set")
	for id: String in retired:
		var slot: String = Catalog.item(id).slot_type
		_check(not Catalog.playable_loadout({slot: id}).has(slot),
			"Archived item %s cannot appear on a saved look" % id)
	var saved: Dictionary = browser.committed.duplicate()
	browser.show_owned("weapon_cannon")
	_check(browser.detail_value.text == "Sát thương 225", "The bag shows the balanced Cannon damage")
	var cannon_card: Button = browser.cards[browser.visible_ids.find("weapon_cannon")]
	browser.scroller.ensure_control_visible(cannon_card)
	await _frames(2)
	await _mouse_click(cannon_card.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _mouse_click(cannon_card.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(browser.draft.weapon == "weapon_cannon" and Profile.loadout(Profile.load_profile()).get("weapon") == "weapon_cannon"
		and browser.get("save_button") == null and browser.get("cancel_button") == null,
		"Right-click wears a weapon and saves it at once, with no Undo or Save button (D9)")
	_check(Profile.save_loadout(Profile.load_profile(), saved) == OK, "The fixture can restore its archived weapon")
	browser.show_page(Profile.load_profile())
	await _mouse_click(browser.bag_tabs.fashion.get_global_rect().get_center())
	var sets := Array(browser.visible_ids).filter(func(id: String) -> bool: return Catalog.item(id).slot_type == "outfit")
	_check(sets.size() == 2 and "outfit_male_pilot" in sets and "outfit_male_wind_ninja" in sets,
		"Thời trang lists only the compatible Set presets")
	browser.show_owned("outfit_male_pilot")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.draft.get("outfit") == "outfit_male_pilot"
		and browser.rig.pose(Vector2.ZERO).outfit == "outfit_male_pilot",
		"Wearing a set updates the shared rig")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.draft == saved and Profile.loadout(Profile.load_profile()) == saved, "Taking off a set restores and saves the original outfit")
	# SD-11 MB-11: dressing a female model, the Bag keeps the male Set but will not put it on.
	browser.draft.frame = "female"
	browser.show_owned("outfit_male_pilot")
	_check(browser.detail_action.disabled and browser.detail_status.text == "Chỉ nhân vật nam mặc được."
		and browser.detail_type.text.ends_with("· Nam") and "outfit_male_pilot" in browser.visible_ids,
		"The bag lists a Set made for the other model, labels it and locks Mặc Set")
	browser._activate()
	_check(not browser.draft.has("outfit") and browser.status.text == "Chỉ nhân vật nam mặc được.",
		"Activating the other model's Set says why and wears nothing")
	await _restore_bag(browser, saved)
	browser.show_owned(Economy.FORGE_ITEM)
	_check(browser.selected_id == Economy.FORGE_ITEM and browser.detail_name.text.begins_with("Áo Phi công"),
		"Selecting the forgeable Áo shows its detail")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.draft != saved and browser.committed == browser.draft and Profile.loadout(Profile.load_profile()) == browser.draft
		and browser.status.text.begins_with("Đã "), "Wearing or taking off saves at once and says so in the title bar")
	await _restore_bag(browser, saved)
	browser._set_bag_tab("gear")
	var quick_card: Button = browser.cards[browser.visible_ids.find("shirt_utility")]
	browser.scroller.ensure_control_visible(quick_card)
	await _frames(2)
	await _mouse_click(quick_card.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(Catalog.wears_clothing_parts(browser.draft, "shirt_utility") and browser.selected_id == "shirt_utility"
		and Catalog.wears_clothing_parts(Profile.loadout(Profile.load_profile()), "shirt_utility"), "Right-click wears and saves all parts of an Áo")
	await _mouse_click(quick_card.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(Catalog.wears_clothing_parts(browser.draft, "shirt_utility"), "Right-click on worn gear keeps it equipped")
	await _restore_bag(browser, saved)
	await _frames(2)
	browser.show_owned(browser.visible_ids[0] if browser.visible_ids[0] != "shirt_utility" else browser.visible_ids[1])
	quick_card = browser.cards[browser.visible_ids.find("shirt_utility")]
	browser.scroller.ensure_control_visible(quick_card)
	await _frames(2)
	await _mouse_click(quick_card.get_global_rect().get_center())
	var hinted: bool = browser.status.text == "Bấm lần nữa để mặc" \
		and not Catalog.wears_clothing_parts(browser.draft, "shirt_utility")
	await _mouse_click(quick_card.get_global_rect().get_center())
	_check(hinted and Catalog.wears_clothing_parts(browser.draft, "shirt_utility")
		and Catalog.wears_clothing_parts(Profile.loadout(Profile.load_profile()), "shirt_utility"), "A second left click wears and saves the chosen Áo")
	await _mouse_click(quick_card.get_global_rect().get_center())
	_check(Catalog.wears_clothing_parts(browser.draft, "shirt_utility"), "Clicking worn gear again does not take it off")
	await _restore_bag(browser, saved)
	await _frames(2)
	browser.show_owned(browser.visible_ids[0] if browser.visible_ids[0] != "shirt_utility" else browser.visible_ids[1])
	quick_card = browser.cards[browser.visible_ids.find("shirt_utility")]
	quick_card.grab_focus()
	for press in 2:
		_key(KEY_ENTER, true)
		_key(KEY_ENTER, false)
		await _frames(2)
	_check(Catalog.wears_clothing_parts(Profile.loadout(Profile.load_profile()), "shirt_utility"), "Enter twice on a focused tile wears and saves it")
	_check(_bag_sizes(browser).is_empty(), "Trang bị text is at least 10 px and its buttons at least 17 px: %s" % [_bag_sizes(browser)])
	await _restore_bag(browser, saved)
	await _mouse_click(browser.bag_tabs.props.get_global_rect().get_center())
	browser.show_owned("glass_shard")
	_check(browser.bag_tab == "props" and "glass_shard" in browser.visible_ids and browser.detail_value.text.begins_with("Số lượng"),
		"Inventory materials sit in Đạo cụ with a count")
	await _frames(2)
	_check(browser.secondary_action.size.y >= 30 and browser.detail_panel.visible
		and (not browser.secondary_action.visible
			or browser.detail_panel.get_global_rect().encloses(browser.secondary_action.get_global_rect()))
		and not browser.detail_action.get_global_rect().intersects(browser.secondary_action.get_global_rect()),
		"The item menu buttons are at least 30 px tall and apart")
	_check(_bag_sizes(browser).is_empty(), "Đạo cụ text is at least 10 px and its buttons at least 17 px: %s" % [_bag_sizes(browser)])
	var prop_tile: StyleBoxFlat = browser.cards[0].get_theme_stylebox("normal")
	var prop_plate: StyleBoxFlat = browser.detail_panel.get_theme_stylebox("panel")
	_check(prop_tile.bg_color == browser.BAG_CELL and prop_plate.bg_color == browser.K.PAPER
		and browser.detail_name.get_theme_color("font_color") == browser.BAG_TITLE
		and browser.detail_type.get_theme_color("font_color") == browser.BAG_INK,
		"Props share the cream cells and brown-name item menu of the other tabs (C3, Pha E)")
	var bound_chip: Label = browser.wallet_values.bound
	var billion: String = browser.short_balance(1_000_000_000)
	_check(bound_chip.text == browser.short_balance(Economy.balance(browser.profile, "bound"))
		and bound_chip.get_theme_font("font").get_string_size(billion, HORIZONTAL_ALIGNMENT_LEFT, -1,
			bound_chip.get_theme_font_size("font_size")).x <= bound_chip.size.x
		and not browser.status.get_global_rect().intersects(bound_chip.get_parent().get_global_rect()),
		"The bag footer shows the bound-coin balance and a billion still fits its chip")
	var now := int(Time.get_unix_time_from_system())
	_check(browser._short_left({"expires_at": now + 2 * 86400 - 60}) == "2n"
		and browser._short_left({"expires_at": now + 5 * 3600 - 60}) == "5g"
		and browser._short_left({"expires_at": now + 4 * 86400}).is_empty() and browser._short_left({}).is_empty(),
		"Tiles mark only items that run out within three days")
	await _mouse_click(browser.bag_tabs.gear.get_global_rect().get_center())
	browser.show_owned(Economy.FORGE_ITEM)
	await _frames(2)
	var forge_worn := Catalog.wears_clothing_parts(browser.draft, Economy.FORGE_ITEM)
	var compare: String = browser.detail_compare.get_parsed_text()
	_check(compare.begins_with("Đang" if forge_worn else "Nếu mặc")
		and browser.detail_panel.get_global_rect().encloses(browser.detail_compare.get_global_rect())
		and browser.detail_panel.visible and not browser.detail_panel.get_global_rect().intersects(
			browser.cards[browser.visible_ids.find(browser.selected_id)].get_global_rect()),
		"The item menu shows the stat change of the selected garment beside its cell, not over it (Pha E)")
	var fitted := Economy.profile_summary(browser.profile, Catalog.demo_loadout(browser.draft))
	var totals_match: bool = browser.bag_tabs.fashion.get_meta("title") == "Thời trang" and browser.slots.size() == 8
	_check("face" in browser.FIT_SLOTS and "eyes" in browser.FIT_SLOTS, "The bag opens the Face and Eyes slots")
	for key: String in ["attack", "defence", "agility", "luck"]:
		totals_match = totals_match and browser.stat_values[key].text == str(fitted.stats[key])
	totals_match = totals_match and browser.derived_values.max_hp.text == str(fitted.combat.max_hp) \
		and browser.derived_values.stamina.text == str(Rules.stamina_for_agility(fitted.stats.agility)) \
		and browser.derived_values.damage.text == str(fitted.combat.damage) \
		and browser.stat_values.attack.text == hub_attack.get_slice(" ", 1) \
		and browser.power_label.text == str(fitted.power)
	for value: Label in browser.derived_values.values() + browser.stat_values.values() + [browser.power_label]:
		for label: Label in [value, value.get_meta("caption")]:
			# Two-line captions (Nhanh / nhẹn) are measured line by line.
			for line in label.text.split("\n"):
				totals_match = totals_match and label.get_theme_font("font").get_string_size(line,
					HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x <= label.size.x
	_check(totals_match, "The Character tab totals match Economy and the lobby Person card")
	# Lực chiến previews the selected garment: the arrow and the Nếu mặc line agree with Economy.
	var power_gear: Dictionary = browser._try_on(Catalog.demo_loadout(browser.draft))
	var power_step := 0 if power_gear.is_empty() else \
		Economy.combat_power(browser.profile, power_gear) - int(fitted.power)
	_check(browser.power_delta.text == ("" if power_step == 0 else ("▲%d" % power_step if power_step > 0 else "▼%d" % -power_step)),
		"The Lực chiến arrow previews the selected garment (%s, want %d)" % [browser.power_delta.text, power_step])
	_check(_bag_sizes(browser).is_empty(), "Sheet text is at least 10 px and its buttons at least 17 px: %s" % [_bag_sizes(browser)])
	# Pha F: stat hats and shirts sit in Trang bị, glasses and Sets in Thời trang.
	var gain := ""
	for tab: String in ["gear", "fashion"]:
		browser._set_bag_tab(tab)
		for id: String in browser.visible_ids:
			browser.show_owned(id)
			if browser.detail_compare.visible and browser.detail_compare.text.contains(browser.BAG_UP.to_html(false)):
				gain = id
				break
		if not gain.is_empty():
			break
	_check(not gain.is_empty() and browser._fit_target() == ("kit" if Catalog.item(gain).slot_type == "shirt" else Catalog.item(gain).slot_type),
		"Choosing a garment lights the slot it goes into")
	await _frames(2)
	_check(browser.stat_deltas.values().any(func(label: Label) -> bool: return label.text.begins_with("▲")),
		"Choosing a better garment shows an up arrow beside the total before wearing it")
	browser._activate(true)
	await _frames(2)
	_check(browser.stat_deltas.values().all(func(label: Label) -> bool: return label.text.is_empty()),
		"Once worn (and saved) the stat arrows clear")
	await _restore_bag(browser, saved)
	await _mouse_click(browser.fit_tiles[5].get_global_rect().get_center())
	_check(browser.bag_tab == "gear" and browser.selected_id == Catalog.demo_loadout(browser.draft).weapon,
		"The weapon slot opens Trang bị on the staged weapon")
	var worn_weapon: String = browser.draft.get("weapon", "")
	await _mouse_click(browser.fit_tiles[5].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(not worn_weapon.is_empty() and not browser.draft.has("weapon")
		and not Profile.loadout(Profile.load_profile()).has("weapon") and browser.status.text.begins_with("Đã tháo"),
		"Right click on the worn weapon slot takes the weapon off and saves")
	_check(not browser.unequip_slot("weapon"), "An empty slot has nothing to take off")
	var bare = load("res://ui/hub.tscn").instantiate()
	root.add_child(bare)
	await _frames(2)
	_check(bare.play_button.disabled and bare.play_caption.text == "Chưa trang bị vũ khí · trang bị trong Túi"
		and "Túi" in bare.play_button.tooltip_text, "With no weapon worn the room locks Bắt đầu and says why")
	bare._on_main_pressed()
	_check(bare.state.phase == Room.Phase.WAITING and bare.toast.visible, "Pressing Bắt đầu without a weapon only shows the reason")
	bare.queue_free()
	await _frames(2)
	await _mouse_click(browser.fit_tiles[0].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(not browser.draft.has("hat") or saved.get("hat", "").is_empty(), "Right click takes off the worn hat too")
	await _restore_bag(browser, saved)

	await _mouse_click(browser.close_button.get_global_rect().get_center())
	# SD-16: the shop is its own full-screen panel with a fitting room and a cart.
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.wallet.bound = int(data.wallet.bound) + 1000
		return OK) == OK, "The fixture tops up Xu khóa for the cart")
	await _mouse_click(menu.toolbar.shop.get_global_rect().get_center())
	var shop = menu.shop
	_check(menu.current_page == "shop" and shop.visible and not browser.visible and shop.section == "featured"
		and menu.toolbar_panel.visible, "The toolbar opens the full-screen shop on Featured")
	# SD-02 2026-12-15: the dock stays on Túi and Cửa hàng, in the strip under the page (DDTank41 MainToolBar).
	for tile: Control in [menu.person_tile, menu.toolbar.bag, menu.toolbar.shop, menu.toolbar.forge]:
		_check(tile.visible and tile.get_global_rect().position.y >= 480.0 and tile.get_global_rect().end.y <= 540.0,
			"The %s tile sits in the strip under the full-screen shop" % tile.name)
	_check(menu.toolbar.shop.button_pressed and not menu.toolbar.settings.visible,
		"The shop tile reads as open and the gear stays hidden over the shop")
	var today := Shop.featured(shop.day)
	var today_ids := PackedStringArray([today.hero]) + PackedStringArray(today.deals)
	_check(shop.bulk_rows[0].visible and shop.bulk_ids == PackedStringArray(shop.BULK) and Catalog.item(today.hero).slot_type == "outfit"
		and shop.card_ids.slice(0, today_ids.size()) == today_ids and shop.card_ids.has("weapon_cannon"),
		"Mua nhiều lists the stacks; Hot lists today's set and deals first, then the rest")
	_check(Array(today.deals).all(func(id: String) -> bool: return Shop.price(id, shop.day) < Shop.list_price(id)),
		"Featured deals cost less for the day")
	# The hero turns daily once two or more Sets are on sale (SD-11 hid Thuyền trưởng and Trinh sát).
	var set_count := Array(Shop.items("apparel", shop.day)).filter(func(id: String) -> bool:
		return Catalog.item(id).slot_type == "outfit").size()
	_check(Shop.featured(shop.day) == today and (set_count < 2 or Shop.featured(shop.day + 1).hero != today.hero),
		"The featured rotation repeats within a day and turns the next day")
	await _mouse_click(shop.section_tabs.apparel.get_global_rect().get_center())
	_check(shop.section == "apparel" and shop.card_ids.has("hair_swept") and shop.card_ids.has("outfit_male_wind_ninja")
		and not shop.card_ids.has("glasses_mist"),
		"Apparel lists compatible cosmetics and sets, never archived ones")
	shop.search.text = "Kính Sương"
	shop.search.text_changed.emit(shop.search.text)
	_check(shop.card_ids.is_empty() and shop.empty_label.visible, "An archived cosmetic is absent from shop search")
	var shop_item := "hat_aviator"
	shop.search.text = "Mũ Phi công"
	shop.search.text_changed.emit(shop.search.text)
	_check(shop.card_ids == PackedStringArray([shop_item]), "Shop search narrows the item cards")
	shop.cards[0].mouse_entered.emit()
	_check(shop.info.visible and shop.info_body.text.contains("Công +5") and shop.info_body.text.contains("Hộ giáp 60"),
		"Hovering a hat shows its four stats and Hộ giáp")
	shop.cards[0].mouse_exited.emit()
	await _mouse_click(shop.cards[0].get_global_rect().get_center())
	shop.search.text = Catalog.item("hair_swept").name
	shop.search.text_changed.emit(shop.search.text)
	await _mouse_click(shop.cards[0].get_global_rect().get_center())
	_check(shop.trial.get("hat") == shop_item and shop.trial.get("hair") == "hair_swept"
		and shop.rig.loadout.hat == shop_item and shop.rig.loadout.hair == "hair_swept"
		and Catalog.fitting_look(shop.rig.loadout).get("hair") == "hair_swept",
		"The fitting room keeps several items on the figure at once")
	_check(shop.cart.has(shop_item) and shop.cart.has("hair_swept") and Profile.loadout(Profile.load_profile()) == saved,
		"Trying on unowned items fills the cart without touching the saved loadout")
	shop.cards[0].focus_entered.emit()
	_check(shop.info.visible and shop.info_body.text.contains("May +5") and not shop.info_body.text.contains("Hộ giáp"),
		"Keyboard focus shows hair stats without Hộ giáp")
	shop.cards[0].focus_exited.emit()
	await _mouse_click(shop.section_tabs.items.get_global_rect().get_center())
	var stone_id := Stones.key("enhance", 1)
	_check(shop.card_ids[0] == stone_id and Shop.currency(stone_id) == "gold", "Forge sells stones for Gold")
	await _mouse_click(shop.cards[0].get_global_rect().get_center())
	await _mouse_click(shop.cards[0].get_global_rect().get_center())
	_check(int(shop.cart.get(stone_id, 0)) == 2 and shop.trial.size() == 2, "Clicking a stone twice puts two in the cart")
	shop._change_count(stone_id, 1)
	shop._change_count(stone_id, -1)
	_check(int(shop.cart.get(stone_id, 0)) == 2 and shop.cart_list.get_child_count() == shop.cart.size()
		and not shop.cart_empty.visible, "The cart stepper changes a stone line and each line has a row")
	shop._pick("weapon_cannon")
	_check(not shop.trial.has("weapon") and not shop.fit_tiles.has("weapon") and not shop.rig.loadout.has("weapon")
		and shop.section_tabs.items.text == "Đạo cụ", "Weapons skip the fitting room, which shows looks only")
	var before_buy := Profile.load_profile()
	var quoted := Shop.quote(shop.cart, shop.day)
	_check(not shop.buy_button.disabled and shop.buy_button.text == "Mua 4 món", "The buy button counts every line")
	await _mouse_click(shop.buy_button.get_global_rect().get_center())
	_check(shop.dialog.visible and shop.dialog_text.text.contains("Tổng"), "Buying opens a confirmation with the total")
	await _mouse_click(shop.dialog_ok.get_global_rect().get_center())
	var after_buy := Profile.load_profile()
	_check(Economy.balance(after_buy, "bound") == Economy.balance(before_buy, "bound") - int(quoted.bound)
		and Economy.balance(after_buy, "gold") == Economy.balance(before_buy, "gold") - int(quoted.gold)
		and Profile.is_active(Profile.item_record(after_buy, shop_item))
		and Profile.is_active(Profile.item_record(after_buy, "hair_swept"))
		and Stones.count(after_buy, stone_id) == Stones.count(before_buy, stone_id) + 2
		and after_buy.ledger.size() == before_buy.ledger.size() + 1,
		"One purchase charges each currency once, grants every line and writes one ledger entry")
	_check(shop.cart.is_empty() and shop.bag_link.visible and shop.status.text.begins_with("Đã mua 4 món"),
		"A finished purchase empties the cart and links to the bag")
	var gold_before_one := Economy.balance(after_buy, "gold")
	await _mouse_click(shop.card_buys[0].get_global_rect().get_center())
	_check(shop.qty_view.visible and not shop.dialog.visible and shop.qty_count == 1 and shop.qty_edit.text == "1"
		and shop.cart.is_empty(), "A stone card's Mua asks how many first, starting at one, outside the cart")
	await _mouse_click(shop.qty_ok.get_global_rect().get_center())
	_check(shop.dialog.visible and shop.dialog_ok.text == "Mua 1 món" and not shop.qty_view.visible,
		"Confirming the quantity opens the order confirmation for that count")
	await _mouse_click(shop.dialog_ok.get_global_rect().get_center())
	after_buy = Profile.load_profile()
	_check(Stones.count(after_buy, stone_id) == Stones.count(before_buy, stone_id) + 3
		and Economy.balance(after_buy, "gold") == gold_before_one - Shop.price(stone_id, shop.day),
		"Mua on a card buys one stone at once")
	_check(Shop.buy({shop_item: 1}, Shop.quote({shop_item: 1}, shop.day)) != OK
		and Economy.balance(Profile.load_profile(), "bound") == Economy.balance(after_buy, "bound"),
		"A purchase cannot charge again for an owned item")
	_check(Shop.buy({stone_id: 1}, {"gold": 1}) == ERR_INVALID_DATA
		and Stones.count(Profile.load_profile(), stone_id) == Stones.count(after_buy, stone_id),
		"A stale price is rejected without charging")
	# Bulk buying: type a count, use quick steps and Tối đa, in the picker and in the cart.
	Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = 5000
		return OK)
	shop.profile = Profile.load_profile()
	var unit := Shop.price(stone_id, shop.day)
	shop._ask_buy_card(stone_id)
	shop.qty_edit.text = "4x2"
	shop.qty_edit.text_changed.emit(shop.qty_edit.text)
	_check(shop.qty_edit.text == "42" and shop.qty_count == 42 and shop.qty_total.text.begins_with("Tổng"),
		"Typing a quantity keeps digits and updates the total as you type")
	shop.qty_edit.text = "999"
	shop.qty_edit.text_changed.emit(shop.qty_edit.text)
	_check(shop.qty_count == Shop.MAX_STACK and shop.qty_edit.text == str(Shop.MAX_STACK) and shop.qty_ok.disabled
		and not shop.qty_issue.text.is_empty(), "A 999 count that Gold cannot pay for locks Mua with a reason")
	shop.qty_edit.text = ""
	shop.qty_edit.text_changed.emit("")
	_check(shop.qty_ok.disabled and shop.qty_issue.text == "Nhập số lượng", "An empty field cannot be bought")
	shop._set_quantity(Shop.max_count(shop.profile, {}, stone_id, shop.day))
	_check(shop.qty_count == mini(Shop.MAX_STACK, int(5000.0 / unit)) and not shop.qty_ok.disabled,
		"Tối đa is what the Gold in hand pays for, capped at the stack limit")
	var gold_pay: int = shop.qty_count
	var stones_pay: int = Stones.count(Profile.load_profile(), stone_id)
	await _mouse_click(shop.qty_ok.get_global_rect().get_center())
	await _mouse_click(shop.dialog_ok.get_global_rect().get_center())
	var bulk := Profile.load_profile()
	_check(Stones.count(bulk, stone_id) == stones_pay + gold_pay and bulk.ledger.back().operation == "shop",
		"A bulk quantity is bought in one transaction")
	_check(Shop.max_count(bulk, {stone_id: 1}, stone_id, shop.day) == Shop.max_count(bulk, {}, stone_id, shop.day)
		and Shop.max_count(bulk, {}, "hat_aviator", shop.day) == 0,
		"max_count ignores the line itself and is zero for wearables")
	shop.cart = {stone_id: 3}
	shop._refresh_cart()
	var amount: LineEdit = null
	for child in shop.cart_list.get_child(0).get_children():
		if child is LineEdit:
			amount = child
	amount.text = "120"
	amount.text_changed.emit("120")
	_check(int(shop.cart[stone_id]) == 120 and shop.cart_list.get_child(0).get_children().has(amount)
		and shop.cart_title.text == "Giỏ hàng (120)", "Typing in a cart row sets the count without rebuilding the row")
	shop._change_count(stone_id, 10)
	_check(int(shop.cart[stone_id]) == 130, "The +10 step adds ten")
	shop._cart_max(stone_id)
	_check(int(shop.cart[stone_id]) == maxi(1, Shop.max_count(Profile.load_profile(), {}, stone_id, shop.day)),
		"Max fills the cart line to what can be paid for")
	shop.cart.clear()
	# The bulk buy spent the Gold; give the later box checks their Gold back.
	Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = gold_before_one
		return OK)
	shop.profile = Profile.load_profile()
	shop._refresh()
	# SD-17: the lucky box opens its own view with public odds; buy one there, then open it.
	shop._show_box("box_lucky")
	_check(shop.box_view.visible and shop.box_open_one.disabled and not shop.box_buy.disabled
		and shop.box_view.get_child(1).get_node("Odds/Rows").get_child_count() == LootBox.rewards("box_lucky").size(),
		"The box view lists every reward line and waits for a box")
	await _mouse_click(shop.box_buy.get_global_rect().get_center())
	_check(shop.dialog.visible and shop.dialog_ok.text == "Mua 1 món", "Buying a box confirms one box")
	await _mouse_click(shop.dialog_ok.get_global_rect().get_center())
	_check(shop.box_view.visible and not shop.box_open_one.disabled and LootBox.count(Profile.load_profile(), "box_lucky") == 1,
		"The bought box shows in the view, ready to open")
	await _mouse_click(shop.box_open_one.get_global_rect().get_center())
	var opened := Profile.load_profile()
	_check(LootBox.count(opened, "box_lucky") == 0 and shop.box_drops.size() == 1 and shop.box_tiles[0].visible
		and opened.ledger.back().operation == "box_open", "Mở 1 spends the box and shows its drop")
	shop._close_box()
	_check(not shop.box_view.visible, "The box view closes")
	# SD-18: the fortune chest view buys a chest and a key, opens the ring and spins once.
	Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = maxi(int(data.wallet.gold), 1000)
		data.stones.erase("chest_fortune")
		data.stones.erase("key_fortune")
		data.erase("fortune")
		return OK)
	shop.profile = Profile.load_profile()
	# Picking a card hides the bag link; the bag-link checks below still need it.
	var bag_link_shown: bool = shop.bag_link.visible
	shop._pick("chest_fortune")
	var fortune = shop.fortune
	_check(fortune.visible and fortune.tiles.size() == 18 and fortune.open_button.text.begins_with("Mua rương")
		and fortune.spin_button.disabled, "The fortune view shows a sample ring and offers a chest")
	await _mouse_click(fortune.open_button.get_global_rect().get_center())
	_check(shop.dialog.visible and shop.dialog_ok.text == "Mua 1 món", "Buying a chest confirms one chest")
	await _mouse_click(shop.dialog_ok.get_global_rect().get_center())
	_check(fortune.visible and fortune.open_button.text == "Mở rương"
		and Stones.count(Profile.load_profile(), "chest_fortune") == 1, "The bought chest is ready to open")
	await _mouse_click(fortune.open_button.get_global_rect().get_center())
	_check(not fortune.open_button.visible and fortune.spin_button.disabled and fortune.issue_label.text.contains("cần 1")
		and fortune.buy_keys.text.begins_with("Mua 1 chìa"), "An open ring waits for one key and says so")
	await _mouse_click(fortune.buy_keys.get_global_rect().get_center())
	await _mouse_click(shop.dialog_ok.get_global_rect().get_center())
	_check(not fortune.spin_button.disabled and fortune.spin_button.text == "Quay · 1 chìa", "One key unlocks the first spin")
	await _mouse_click(fortune.spin_button.get_global_rect().get_center())
	var spun := Profile.load_profile()
	_check(fortune.is_spinning() and fortune.spin_button.text == "Bỏ qua" and Stones.count(spun, "key_fortune") == 0
		and spun.ledger.back().operation == "fortune_spin", "Quay saves the spin, then the light runs")
	await _mouse_click(fortune.spin_button.get_global_rect().get_center())
	var shown := 0.0
	for slot: int in fortune._chances:
		shown += fortune._chances[slot]
	_check(not fortune.is_spinning() and fortune._won.size() == 1 and fortune.won_tiles[0].visible
		and fortune._chances.size() == 17 and is_equal_approx(shown, 100.0), "Bỏ qua lands the light; 17 chances add up to 100%")
	fortune.escape()
	_check(not fortune.visible, "Escape closes the fortune view")
	shop.bag_link.visible = bag_link_shown
	var owner := {"items": [Profile.new_item("outfit_male_wind_ninja")], "stones": {},
		"wallet": {"gold": 0, "premium": 0, "bound": 9999}}
	_check(Shop.problem(owner, {"outfit_male_wind_ninja": 1}, shop.day).begins_with("Đã có")
		and Shop.problem(owner, {Stones.key("luck", 3): 1}, shop.day) == "Thiếu 750 Vàng",
		"Owned sets cannot be bought twice and missing Gold names the shortfall")
	await _mouse_click(shop.bag_link.get_global_rect().get_center())
	_check(menu.current_page == "bag" and browser.selected_id == shop_item, "The bag link opens the bought item")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(Profile.loadout(Profile.load_profile()).hat == shop_item, "Wearing the purchased cosmetic saves it")
	# SD-17/SD-18: the box, the chest and its key sit in the bag's Props tab and open their shop screen.
	Profile.update(func(d: Dictionary) -> Error:
		d.stones.box_lucky = 1
		d.stones.chest_fortune = 1
		d.stones.key_fortune = 2
		return OK)
	menu.open("bag")
	browser.show_owned("key_fortune")
	_check(browser.bag_tab == "props" and browser.detail_type.text == "Hòm"
		and browser.detail_action.text == "Dùng ở rương", "The bag lists the fortune key under Hòm")
	_check(["box_lucky", "chest_fortune", "key_fortune"].all(func(id: String) -> bool: return id in browser.visible_ids),
		"Đạo cụ shows the box, the chest and the key")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(menu.current_page == "shop" and shop.fortune.visible, "The key opens the fortune chest screen in the shop")
	shop.fortune.close()
	menu.open("bag")
	browser.show_owned("box_lucky")
	_check(browser.detail_action.text == "Mở hòm", "The lucky box offers to open it")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(menu.current_page == "shop" and shop.box_view.visible and shop.box_id == "box_lucky",
		"The lucky box opens the box screen in the shop")
	menu.open("bag")
	# SD-11 MB-12: with one playable model the card is locked; with two it asks first and takes the
	# male Set back to the bag.
	var before_card := Profile.loadout(Profile.load_profile())
	var male_look := {"frame": "male", "outfit": "outfit_male_pilot", "hair": "hair_short"}
	Profile.update(func(d: Dictionary) -> Error:
		d.stones.card_gender = 1
		return Profile._set_loadout(d, male_look))
	menu.open("bag")
	Catalog.PLAYABLE_FRAMES.assign(["male"])
	browser.show_owned("card_gender")
	_check(browser.bag_tab == "props" and browser.detail_type.text == "Thẻ" and browser.detail_action.text == "Dùng thẻ"
		and browser.detail_action.disabled and browser.detail_status.text == "Chưa mở đổi giới tính.",
		"With one model the bag shows the gender card with Dùng thẻ locked and says why")
	Catalog.PLAYABLE_FRAMES.assign(["male", "female"])
	_check(shop.chips.any(func(chip: Button) -> bool: return chip.text == "Thẻ"), "Since MB-6 the shop shows the card chip")
	browser.show_owned("card_gender")
	_check(not browser.detail_action.disabled and browser.detail_status.text.is_empty(), "With two bodies the card can be used")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.gender_confirmation.visible and browser.gender_confirmation.ok_button.text == "Đổi giới"
		and browser.gender_confirmation.window.size.y >= 200
		and browser.gender_confirmation.dialog_text.contains("từ nam sang nữ")
		and browser.gender_confirmation.dialog_text.contains("Tự tháo về Túi: Tóc Ngắn, Set Phi công"),
		"Dùng thẻ asks first and names the hair (T1 takes its place) and the Set that come off")
	browser.gender_confirmation.hide()
	browser._complete_gender_change()
	var changed := Profile.load_profile()
	_check(Profile.loadout(changed).get("frame") == "female" and not Profile.loadout(changed).has("outfit")
		and not Profile.loadout(changed).has("hair") and not changed.stones.has("card_gender")
		and browser.status.text == "Đã đổi sang nhân vật nữ. Đã tháo 2 món về Túi.",
		"Confirming spends the card, changes the body and reports the hair and Set taken off")
	await _restore_bag(browser, before_card)

	await _mouse_click(browser.close_button.get_global_rect().get_center())
	_check(menu.current_page == "shop" and shop.visible, "Closing a bag opened from the shop returns to the shop")
	await _mouse_click(shop.close_button.get_global_rect().get_center())
	_check(menu.toolbar.size() == 6 and not menu.toolbar.has("topup"), "The client has no top-up entry")
	await _mouse_click(menu.toolbar.forge.get_global_rect().get_center())
	var workshop = menu.workshop
	_check(workshop.item_cells.size() > 1 and workshop.prop_cells.size() > 0 and workshop.stone_slots.size() == 3,
		"The forge shows the bench, the equipment grid and the prop grid together")
	await _mouse_click(workshop.item_cells[1].get_global_rect().get_center())
	_check(workshop.target_id == workshop._shown_targets()[1], "Clicking an equipment cell puts it on the bench")
	workshop._switch(Economy.StoneAction.COMPOSE)
	workshop._choose_filter("glasses")
	_check(Catalog.item(workshop.target_id).slot_type == "glasses" and workshop.item_cells.size() == workshop._shown_targets().size()
		and workshop._shown_targets().size() <= 14 and workshop._target_kinds().size() >= 4,
		"The equipment grid filters by kind and glasses can be forged")
	workshop._choose_filter("hat")
	workshop._switch(Economy.StoneAction.ENHANCE)
	_check(not workshop._target_kinds().any(func(kind: Array) -> bool: return kind[0] == "glasses"),
		"The Cường hóa grid leaves glasses out")
	await _mouse_click(workshop.item_cells[0].get_global_rect().get_center())
	var forge_tier_one := Stones.key("enhance", 1)
	var forge_tier_two := Stones.key("enhance", 2)
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[forge_tier_one] = 3
		data.stones[forge_tier_two] = 1
		return OK)
	workshop.profile = Profile.load_profile()
	workshop.enhance_stones.clear()
	workshop._build()
	await _mouse_click(workshop.prop_cells[0].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _mouse_click(workshop.prop_cells[1].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _mouse_click(workshop.prop_cells[1].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(workshop.enhance_stones == [forge_tier_one, forge_tier_two],
		"Right click mixes tiers in the forge and respects each stack's stock")
	await _mouse_click(workshop.prop_cells[0].get_global_rect().get_center())
	await _mouse_click(workshop.prop_cells[0].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(workshop.enhance_stones == [forge_tier_one, forge_tier_two, forge_tier_one],
		"Left click can still add a stone, and the fourth stone is blocked")
	await _mouse_click(workshop.stone_slots[1].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(workshop.enhance_stones == [forge_tier_one, "", forge_tier_one],
		"Right click removes only the selected bench stone and leaves the others in place")
	await _mouse_click(workshop.prop_cells[1].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(workshop.enhance_stones == [forge_tier_one, forge_tier_two, forge_tier_one],
		"Right click in the bag fills the first empty bench slot")
	await _mouse_click(workshop.stone_slots[1].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _mouse_click(workshop.stone_slots[2].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _mouse_click(workshop.stone_slots[0].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(workshop.enhance_stones.is_empty() and workshop.action_button.disabled
		and Stones.count(Profile.load_profile(), forge_tier_one) == 3,
		"Right click can empty the bench without spending any stones")
	await _mouse_click(workshop.prop_cells[1].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _mouse_click(workshop.charm_buttons[0].get_global_rect().get_center())
	_check(workshop.lucky == workshop.shown_luck and not workshop.lucky.is_empty(),
		"The luck charm toggles from the forge panel")
	await _mouse_click(workshop.charm_buttons[0].get_global_rect().get_center())
	_check(workshop.lucky.is_empty(), "The luck charm slot turns off again")
	var tab_names := []
	for tab in workshop.TABS:
		tab_names.append(tab[0])
	_check(tab_names == ["Cường hóa", "Hợp thành", "Khảm nạm", "Dát vàng", "Di chuyển"],
		"The forge tabs are Cường hóa, Hợp thành, Khảm nạm, Dát vàng, Di chuyển")
	var tab_buttons: Array = workshop.surface.get_children().filter(func(node: Node) -> bool: return node is BaseButton and node.button_group != null)
	for index in [2, 3]:
		var locked_tab: BaseButton = tab_buttons[index]
		_check(locked_tab.disabled and locked_tab.tooltip_text.begins_with("Sắp có"),
			"%s is a disabled Sắp có tab" % workshop.TABS[index][0])
	for soon_mode in [workshop.MODE_INLAY, workshop.MODE_GILD]:
		var mode_before: int = workshop.mode
		workshop._switch(soon_mode)
		await process_frame
		_check(workshop.mode == mode_before, "A locked forge tab keeps the current bench")
	workshop._switch(Economy.StoneAction.ENHANCE)
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.LUCKY_15] = 1
		data.stones[Stones.LUCKY_50] = 1
		return OK)
	workshop.profile = Profile.load_profile()
	workshop._choose_prop(Stones.LUCKY_50)
	workshop._choose_prop(Stones.LUCKY_15)
	_check(workshop.lucky == Stones.LUCKY_15 and workshop.shown_luck == Stones.LUCKY_15
		and workshop._enhance_request().lucky == Stones.LUCKY_15,
		"Picking another luck charm in the prop grid replaces the one in use")
	workshop._choose_prop(Stones.LUCKY_15)
	workshop.shown_luck = Stones.LUCKY
	Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = maxi(Economy.balance(data, "gold"), 1000)
		return OK)
	workshop.profile = Profile.load_profile()
	workshop._build()
	var charms_before := Stones.count(workshop.profile, Stones.LUCKY)
	var gold_before := Economy.balance(workshop.profile, "gold")
	await _mouse_click(workshop.buy_buttons[0].get_global_rect().get_center())
	_check(Stones.count(Profile.load_profile(), Stones.LUCKY) == charms_before + 1
		and Economy.balance(Profile.load_profile(), "gold") == gold_before - Economy.charm_price(Stones.LUCKY)
		and workshop.status.text.begins_with("Đã mua"), "The forge buy button sells a luck charm for gold")
	await _mouse_click(workshop.prop_cells[0].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	workshop.continuous = true
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	_check(workshop.banner.visible and workshop.status.text.begins_with("Thành công"), "A forge shows the result banner")
	_check(not workshop.running and workshop.enhance_stones == ["", forge_tier_one]
		and Stones.count(Profile.load_profile(), forge_tier_one) == 2,
		"Continuous enhancement stops when one tier runs out and keeps the remaining selection")
	_check(workshop.notice != null and workshop.status.text.contains("Đã dừng rèn liên tục"),
		"Continuous enhancement says on screen that it stopped")
	# A charm that runs out stops the run even with stones left, and its slot empties.
	var stock_before: Dictionary = Profile.load_profile().stones.duplicate()
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[forge_tier_one] = 3
		data.stones[Stones.PROTECT] = 1
		return OK)
	workshop.profile = Profile.load_profile()
	workshop._build()
	_check(not workshop.protect, "The protection slot starts empty even with charms in stock")
	await _mouse_click(workshop.charm_buttons[1].get_global_rect().get_center())
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	_check(not workshop.running and not workshop.protect and workshop.notice != null
		and workshop.notice.get_child(1).text == "Hết %s" % Stones.CHARMS[Stones.PROTECT].name
		and Stones.count(Profile.load_profile(), forge_tier_one) == 2,
		"Running out of a charm stops continuous enhancement with a notice")
	Profile.update(func(data: Dictionary) -> Error:
		data.stones = stock_before
		return OK)
	workshop.profile = Profile.load_profile()
	workshop.continuous = false
	# Hợp thành: pick a stone in the stock grid, then compose it onto a clean item at 100%.
	var compose_target: String = workshop._forgeable_ids()[0]
	var kept_stones: Dictionary = Profile.load_profile().stones.duplicate()
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.key("attack", 1)] = 1
		data.stones[Stones.key("enhance", 1)] = Stones.MERGE_COUNT
		data.wallet.gold = maxi(Economy.balance(data, "gold"), 1000)
		for record in data.items:
			if record is Dictionary and record.item_id == compose_target:
				record.composition = {}
		return OK)
	workshop.profile = Profile.load_profile()
	workshop.target_id = compose_target
	workshop._switch(1)
	var attack_cell: Button
	for cell in workshop.prop_cells:
		if cell.get_meta("stone_id") == Stones.key("attack", 1):
			attack_cell = cell
	_check(attack_cell != null and workshop.item_cells.size() == workshop._shown_targets().size(),
		"Hợp thành shows the equipment row and the owned attribute stones")
	await _mouse_click(attack_cell.get_global_rect().get_center())
	_check(workshop.stone_id == Stones.key("attack", 1) and not workshop.action_button.disabled,
		"Clicking a stone puts it on the Hợp thành bench")
	# A level 1 stone is 80% on its own; the 25% charm makes this click certain.
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.LUCKY] = 1
		return OK)
	workshop.lucky = Stones.LUCKY
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	_check(int(Profile.item_record(Profile.load_profile(), compose_target).get("composition", {}).get("attack", 0)) == 1
		and workshop.banner.visible and workshop.status.text.begins_with("Thành công"),
		"Hợp thành raises the attribute rank and shows the result")
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.key("attack", 3)] = 1
		data.stones[Stones.LUCKY_15] = 1
		return OK)
	workshop.profile = Profile.load_profile()
	workshop.lucky = ""
	workshop.shown_luck = Stones.LUCKY_15
	workshop._choose_stone(Stones.key("attack", 3))
	await _mouse_click(workshop.charm_buttons[0].get_global_rect().get_center())
	_check(workshop.lucky == Stones.LUCKY_15 and workshop._compose_luck() == Stones.LUCKY_15
		and not workshop.action_button.disabled, "The Hợp thành bench takes a luck charm")
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	_check(Stones.count(Profile.load_profile(), Stones.LUCKY_15) == 0 and workshop.banner.visible,
		"Hợp thành spends the luck charm on the attempt")
	# Dung luyện: four level 1 stones become one level 2, and the bench follows the new stone.
	var level_two := Stones.count(Profile.load_profile(), Stones.key("enhance", 2))
	workshop._switch(2)
	for cell in workshop.prop_cells:
		if cell.get_meta("stone_id") == Stones.key("enhance", 1):
			await _mouse_click(cell.get_global_rect().get_center())
	_check(workshop.stone_id == Stones.key("enhance", 1) and not workshop.action_button.disabled,
		"Dung luyện puts four stones of one tier on the bench")
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	_check(Stones.count(Profile.load_profile(), Stones.key("enhance", 2)) == level_two + 1
		and Stones.count(Profile.load_profile(), Stones.key("enhance", 1)) == 0
		and workshop.stone_id == Stones.key("enhance", 2) and workshop.status.text.begins_with("Đã dung luyện"),
		"Dung luyện turns four stones into the next tier")
	# Di chuyển: two weapons swap level and Hợp thành; the fee is the higher level × 200 Gold.
	var swap_ids: PackedStringArray = workshop._weapon_ids()
	_check(swap_ids.size() >= 2, "The forge has two weapons to swap")
	var swap_a := swap_ids[0]
	var swap_b := swap_ids[1]
	Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = 5000
		var first := Profile.item_record(data, swap_a)
		first.enhance_level = 9
		first.enhance_xp = Stones.LEVEL_XP[9]
		first.composition = {"attack": 3}
		var second := Profile.item_record(data, swap_b)
		second.enhance_level = 3
		second.enhance_xp = Stones.LEVEL_XP[3]
		second.composition = {"luck": 2}
		return OK)
	workshop.profile = Profile.load_profile()
	workshop.transfer_a = ""
	workshop.transfer_b = ""
	workshop._switch(workshop.MODE_TRANSFER)
	_check(workshop.action_button.disabled and workshop.item_cells.size() == swap_ids.size(),
		"Di chuyển starts with empty slots and a disabled button")
	await _mouse_click(workshop.item_cells[0].get_global_rect().get_center())
	await _mouse_click(workshop.item_cells[1].get_global_rect().get_center())
	_check(workshop.transfer_a == swap_a and workshop.transfer_b == swap_b and not workshop.action_button.disabled
		and Economy.transfer_fee(workshop.profile, swap_a, swap_b) == 9 * Economy.TRANSFER_FEE_PER_LEVEL,
		"Clicking two weapons fills A then B and prices the swap by the higher level")
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	var swapped := Profile.load_profile()
	_check(Stones.enhance_level(Profile.item_record(swapped, swap_a), 12) == 3
		and Stones.enhance_level(Profile.item_record(swapped, swap_b), 12) == 9
		and int(Profile.item_record(swapped, swap_a).composition.get("luck", 0)) == 2
		and int(Profile.item_record(swapped, swap_b).composition.get("attack", 0)) == 3
		and Economy.balance(swapped, "gold") == 5000 - 9 * Economy.TRANSFER_FEE_PER_LEVEL
		and workshop.banner.visible and workshop.status.text.begins_with("Đã đổi"),
		"Di chuyển swaps level and Hợp thành, charges the fee and shows the result")
	var swap_receipt := Profile.new_id()
	_check(Economy.transfer(swap_a, swap_b, swap_receipt) == OK
		and Economy.transfer(swap_a, swap_b, swap_receipt) == ERR_ALREADY_EXISTS
		and Economy.transfer(swap_a, swap_a, Profile.new_id()) != OK
		and Stones.enhance_level(Profile.item_record(Profile.load_profile(), swap_a), 12) == 9,
		"A replayed receipt and a same-weapon swap change nothing")
	Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = 100
		return OK)
	workshop.profile = Profile.load_profile()
	workshop._build()
	_check(workshop.action_button.disabled and Economy.transfer_problem(workshop.profile, swap_a, swap_b).begins_with("Thiếu"),
		"Di chuyển blocks when Gold is short")
	workshop.transfer_a = ""
	workshop.transfer_b = ""
	# Empty Hợp thành bench leads to the shop; the stock the bag checks need comes back afterwards.
	Profile.update(func(data: Dictionary) -> Error:
		for family: String in Stones.FAMILIES:
			for tier in range(1, Stones.MAX_TIER + 1):
				if family != "enhance":
					data.stones.erase(Stones.key(family, tier))
		return OK)
	workshop.profile = Profile.load_profile()
	workshop._switch(1)
	_check(workshop.prop_cells.is_empty() and workshop.action_button.text == "Mua đá",
		"An empty Hợp thành bench offers the shop")
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	_check(menu.current_page == "shop", "Mua đá opens the shop")
	Profile.update(func(data: Dictionary) -> Error:
		data.stones = kept_stones
		return OK)
	# The shop covers the toolbar, so go back to the workshop the way its close button would.
	menu.open("forge")
	await _frames(2)
	menu.workshop._switch(menu.workshop.MODE_GLASS)
	await _mouse_click(menu.workshop.action_button.get_global_rect().get_center())
	_check(Profile.is_active(Profile.item_record(Profile.load_profile(), Economy.CRAFT_ITEM)),
		"The workshop crafts Kính Lam through the gold wallet")
	await _mouse_click(menu.toolbar.bag.get_global_rect().get_center())
	browser.show_owned("outfit_male_pilot")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(Profile.loadout(Profile.load_profile()).get("outfit") == "outfit_male_pilot",
		"The bag saves the active outfit slot")
	var before_hair := Profile.loadout(Profile.load_profile())
	browser.show_owned("hair_bob")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.rig.loadout.get("hair") == "hair_bob"
		and browser.rig._profile_look().get("hair") == ProfileArt.HAIR_IDS.hair_short,
		"A worn Set covers the Bob picked in the bag")
	_check(Profile.loadout(Profile.load_profile()).get("hair") == "hair_bob",
		"Bob persists after saving from the bag")
	browser.show_owned("hair_tousled")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	var under_set: Dictionary = browser.rig.loadout.duplicate()
	under_set.erase("outfit")
	_check(Catalog.fitting_look(under_set).get("hair") == "hair_tousled",
		"The registered Tousled hair waits under the Set")
	_check(Profile.loadout(Profile.load_profile()).get("hair") == "hair_tousled",
		"Tousled persists after saving from the bag")
	_check(Profile.save_loadout(Profile.load_profile(), before_hair) == OK, "Restore hair after checking the bag")
	browser.show_page(Profile.load_profile())
	await _check_wardrobe_tabs(browser)
	await _check_bag_keyboard_and_empty(browser)
	await _mouse_click(browser.close_button.get_global_rect().get_center())
	await _mouse_click(menu.toolbar.settings.get_global_rect().get_center())
	var motion_before: bool = menu.profile.get("reduced_motion", false)
	await _mouse_click(menu.reduce_motion.get_global_rect().get_center())
	_check(Profile.load_profile().get("reduced_motion") != motion_before, "Reduced motion persists in the profile")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _frames(2)
	_check(menu.current_page == "person" and menu.page_stack == ["person"],
		"Escape closes Settings and shows the Person card that was open under it")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _frames(2)
	var focused := get_root().gui_get_focus_owner()
	_check(menu.current_page == "home" and menu.page_stack.is_empty() and focused != null and focused.is_visible_in_tree(),
		"A second Escape returns to the lobby with focus on a visible control")
	menu.open_from_dock("bag")
	await _frames(2)
	menu.open("forge")
	await _frames(2)
	menu.close_page()
	await _frames(2)
	_check(menu.current_page == "bag" and menu.browser.visible and menu.page_stack == ["bag"],
		"Closing the Workshop opened from the bag shows the bag again")
	await _mouse_click(Vector2(6, 536))
	await _frames(2)
	_check(menu.current_page == "home" and not menu.browser.visible and lobby.area_buttons.duel.visible
		and not lobby.area_buttons.duel.disabled and lobby.quick_duel.visible,
		"A click outside the bag window closes it and the lobby can open a room again")
	lobby.area_buttons.duel.grab_focus()

	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await _wait_for_scene("Hub")
	_check(current_scene.name == "Hub" and current_scene.mode == 0, "Enter opens the focused duel tab")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _wait_for_scene("Lobby")

	await _mouse_click(current_scene.area_buttons["practice"].get_global_rect().get_center())
	await _wait_for_scene("Hub")
	_check(current_scene.name == "Hub" and current_scene.mode == 1, "The practice button opens the practice tab")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _wait_for_scene("Lobby")

	var map = current_scene
	_check(map.area_buttons.size() == 9, "The island lobby has nine buildings")
	var locked := ["airship_dock", "hall_of_fame", "wind_academy", "team_arena", "wind_cave"]
	_check(locked.all(func(key: String) -> bool: return not map._info[key].data.open and map._info[key].layer.visible),
		"Five buildings are locked and drawn greyed")
	map.area_buttons.duel.grab_focus()
	_key(KEY_LEFT, true)
	_key(KEY_LEFT, false)
	await _frames(2)
	var left_of: Button = map.get_viewport().gui_get_focus_owner()
	_check(map.area_buttons.values().has(left_of) and left_of != map.area_buttons.duel
		and left_of.get_global_rect().get_center().x < map.area_buttons.duel.get_global_rect().get_center().x,
		"Left moves focus to a building west of the arena")
	map.area_buttons.airship_dock.grab_focus()
	await _frames(2)
	_check(map.hint.visible and map.hint.get_node("Text").text == "Sắp có · Đấu mạng", "A focused locked building shows its Sắp có card")
	_check(not Rect2(864, 81, 96, 351).intersects(map.hint.get_global_rect()) and not Rect2(0, 0, 960, 49).intersects(map.hint.get_global_rect()),
		"The hover card stays clear of the HUD zones")
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await _frames(3)
	_check(current_scene == map and map.player_menu.current_page == "home", "A locked building does not open anything")
	var arena_tag: Rect2 = map._info.duel.tag
	_check(map.area_buttons.duel._has_point(arena_tag.get_center() - map.area_buttons.duel.position)
		and not map.area_buttons.duel._has_point(Vector2.ZERO), "The arena hit area follows its label and outline")
	map.area_buttons.forge.grab_focus()
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await _frames(3)
	_check(map.player_menu.current_page == "forge", "The forge building opens the workshop")
	map.player_menu.open("home")
	await _mouse_click(map.area_buttons.market.get_global_rect().position + map._info.market.tag.get_center() - map.area_buttons.market.position)
	_check(map.player_menu.current_page == "shop", "The cloud market opens the shop")
	map.player_menu.open("home")
	await _frames(2)
	_check(map.player_menu.side_buttons.size() == 2, "The right column keeps Sự kiện and Xếp hạng as coming soon")
	for key in map.player_menu.side_buttons:
		var side: Button = map.player_menu.side_buttons[key]
		_check(side.disabled and side.mouse_default_cursor_shape == Control.CURSOR_FORBIDDEN,
			"The locked %s side button is disabled like the locked dock tiles" % key)
	var gate_matches := true
	for key in map._info:
		var building_id: String = map._info[key].data.id
		gate_matches = gate_matches and map.Gate.BUILDINGS.has(building_id) \
			and map._info[key].data.open == map.Gate.building_open(building_id)
	_check(gate_matches, "Every lobby building takes its open state from the feature gate")
	await _mouse_click(map.player_menu.toolbar.quest.get_global_rect().get_center())
	_check(map.player_menu.current_page == "home" and map.player_menu.hint.visible, "The locked Nhiệm vụ dock tile only shows its Sắp có card")
	await _mouse_click(map.player_menu.side_buttons.event.get_global_rect().get_center())
	_check(map.player_menu.current_page == "home" and map.player_menu.hint.visible, "A locked side button only shows its Sắp có card")
	map.area_buttons.duel.grab_focus()
	_key(KEY_TAB, true)
	_key(KEY_TAB, false)
	await _frames(2)
	_check(current_scene.area_buttons["practice"].has_focus(), "Tab moves focus from the arena to the practice range")
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await _wait_for_scene("Hub")
	_check(current_scene.name == "Hub" and current_scene.mode == 1, "Enter opens the focused practice tab")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _wait_for_scene("Lobby")

	await _mouse_click(current_scene.quick_duel.get_global_rect().get_center())
	await _wait_for_scene("Hub")
	_check(current_scene.name == "Hub" and current_scene.mode == 0, "Đấu ngay opens the duel tab")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _wait_for_scene("Lobby")

	var arena: Button = current_scene.area_buttons["duel"]
	await _mouse_click(arena.get_global_rect().position + current_scene._info.duel.bounds.get_center() - arena.position)
	await _wait_for_scene("Hub")


func _bag_sizes(browser: Control) -> Array:
	var small := []
	var nodes: Array[Node] = [browser.panel]
	while not nodes.is_empty():
		var node: Node = nodes.pop_back()
		nodes.append_array(node.get_children())
		if not node is Control or not node.is_visible_in_tree():
			continue
		var points := 99
		if node is RichTextLabel:
			points = node.get_theme_font_size("normal_font_size")
		elif node is Label and not node.text.is_empty():
			points = node.get_theme_font_size("font_size")
		elif node is Button:
			# SD-15 Pha F follows concept 02: compact 17–23 px buttons on desktop, 10 px text floor.
			if node.get_parent() != browser.grid and not node.text.is_empty() and node.size.y < 17:
				small.append("%s %dpx tall" % [node.text, node.size.y])
			if not node.text.is_empty():
				points = node.get_theme_font_size("font_size")
		if points < 10:
			small.append("%s %dpx" % [node.get("text"), points])
	return small


func _check_wardrobe_tabs(browser: Control) -> void:
	var base := Profile.loadout(Profile.load_profile())
	# New profiles start in the NV0e base clothes (SD-11 MB-22 Q6): nothing sits under the Set.
	_check(base.outfit == "outfit_male_pilot" and not base.has("shirt"),
		"A saved Set keeps the underlying clothing")
	browser.show_owned("shirt_utility")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.draft.shirt == "shirt_utility"
		and browser.draft.pants == "piece_outfit_male_scout_pants"
		and browser.draft.boots == "piece_outfit_male_scout_boots" and browser.draft.outfit == base.outfit,
		"An approved Kit changes all three garments under the worn Set")
	browser.show_owned("outfit_male_wind_ninja")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.rig.loadout.outfit == "outfit_male_wind_ninja" and browser.draft.get("hair", "") == base.get("hair", ""),
		"The preview displays the selected Set, and base hair stays equipped")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(not browser.draft.has("outfit") and browser.draft.boots == "piece_outfit_male_scout_boots",
		"Removing the Set reveals all three kit pieces")
	await _mouse_click(browser.bag_tabs.gear.get_global_rect().get_center())
	browser.show_owned("weapon_cannon")
	var owned_demo: Array = Catalog.DEMO_WEAPONS.filter(func(id: String) -> bool:
		return not Profile.item_record(Profile.load_profile(), id).is_empty())
	_check(Array(browser.visible_ids).slice(0, owned_demo.size()) == owned_demo and "weapon_boomerang" not in browser.visible_ids,
		"Trang bị opens with the owned demo weapons, then gear with stats")
	browser.show_owned(Catalog.DEMO_DEFAULT_WEAPON)
	await _frames(2)
	var weapon_column: Array[Control] = [browser.detail_note, browser.detail_status,
		browser.detail_action, browser.secondary_action]
	var column_clear: bool = browser.selected_id == Catalog.DEMO_DEFAULT_WEAPON
	for i in weapon_column.size():
		column_clear = column_clear and browser.detail_panel.get_global_rect().encloses(weapon_column[i].get_global_rect())
		for j in range(i + 1, weapon_column.size()):
			column_clear = column_clear and not weapon_column[i].get_global_rect().intersects(weapon_column[j].get_global_rect())
	_check(column_clear and browser.secondary_action.size.y >= 30,
		"The default weapon opens its detail controls apart from each other")
	_check(_bag_sizes(browser).is_empty(), "Weapon menu text is at least 10 px and its buttons at least 17 px: %s" % [_bag_sizes(browser)])
	browser.show_owned("weapon_cannon")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	await _mouse_click(browser.bag_tabs.props.get_global_rect().get_center())
	_check(browser.visible_ids.has(Stones.key("enhance", 1)) and not browser.visible_ids.has("prop_0")
		and browser.draft.weapon == "weapon_cannon", "The Props tab contains owned stones and retains the draft")
	browser.show_owned(Stones.key("enhance", 1))
	_check(browser.detail_name.text == "Đá cường hóa cấp 1" and browser.detail_action.text == "Mở Xưởng",
		"Stone details open the correct service")
	var saved := Profile.loadout(Profile.load_profile())
	_check(saved.weapon == "weapon_cannon" and saved.shirt == "shirt_utility"
		and saved.boots == "piece_outfit_male_scout_boots", "Kit and weapon persist after saving from Props")
	_check(Profile.save_loadout(Profile.load_profile(), base) == OK, "The smoke profile restores the previous loadout")
	browser.show_page(Profile.load_profile())


## SD-15 final checklist: Tab order follows what the eye reads, the bag works without a mouse,
## reduced motion freezes the slot glow and every empty state explains itself.
func _check_bag_keyboard_and_empty(browser: Control) -> void:
	await _mouse_click(browser.bag_tabs.fashion.get_global_rect().get_center())
	await _frames(2)
	var ring: Array[Control] = []
	var focus: Control = browser.bag_tabs.props
	for step in 80:
		focus = focus.find_next_valid_focus()
		if focus == null or ring.has(focus):
			break
		ring.append(focus)
	# Pha E: the item menu (and its action button) is open once a cell is chosen.
	browser._choose(0)
	await _frames(2)
	focus = browser.bag_tabs.props
	ring.clear()
	for step in 80:
		focus = focus.find_next_valid_focus()
		if focus == null or ring.has(focus):
			break
		ring.append(focus)
	var first_card: Control = browser.cards[0]
	var marks := [ring.find(browser.detail_action), ring.find(browser.sort_button), ring.find(browser.close_button),
		ring.find(browser.page_tabs[0]), ring.find(browser.fit_tiles[0]), ring.find(browser.fit_tiles[5]),
		ring.find(browser.hide_checks.hat), ring.find(first_card)]
	var ordered := not marks.has(-1)
	for i in range(1, marks.size()):
		ordered = ordered and marks[i] > marks[i - 1]
	_check(ordered, "Bag Tab order runs item menu, Sort, ×, pages, slots, Ẩn, grid: %s" % [marks])
	var pages_wip: bool = not browser.page_tabs[0].disabled
	for index in range(1, browser.page_tabs.size()):
		var page: Button = browser.page_tabs[index]
		pages_wip = pages_wip and page.disabled and page.focus_mode == Control.FOCUS_NONE \
			and page.tooltip_text.ends_with("Tính năng đang được phát triển") and not ring.has(page)
	_check(pages_wip, "Unbuilt bag pages are disabled, out of the Tab ring, and say they are in development")
	var titles: Array = browser.panel.find_children("*", "Button", true, false).filter(func(node: Node) -> bool: return node.text == "Danh hiệu")
	_check(titles.size() == 1 and titles[0].disabled and not ring.has(titles[0]), "The Danh hiệu button is locked like the unbuilt bag pages")
	var dash_fields: Array = browser.panel.find_children("*", "Label", true, false).filter(func(node: Node) -> bool: return node.text.ends_with("—"))
	_check(dash_fields.is_empty(), "The bag name band hides rank, guild, post and merit until they exist")
	var name_band := browser.panel.find_child("NameBand", false, false) as Control
	_check(name_band != null and name_band.size.y < 30.0, "The bag name band keeps one row while its other fields are hidden")

	var saved := Profile.loadout(Profile.load_profile())
	var target := ""
	for id in browser.visible_ids:
		if browser.draft.get(Catalog.item(id).get("slot_type", "")) != id and Catalog.item(id).get("slot_type") in ["hat", "glasses"]:
			target = id
			break
	var target_card: Button = browser.cards[browser.visible_ids.find(target)]
	target_card.grab_focus()
	for press in 2:
		_key(KEY_ENTER, true)
		_key(KEY_ENTER, false)
		await _frames(2)
	var worn: bool = browser.draft.get(Catalog.item(target).slot_type) == target
	_check(worn and Profile.loadout(Profile.load_profile()).get(Catalog.item(target).slot_type) == target,
		"Keyboard alone wears a %s and saves it at once" % target)
	_check(Profile.save_loadout(Profile.load_profile(), saved) == OK, "The smoke profile restores the loadout after the keyboard save")
	browser.show_page(Profile.load_profile())
	await _frames(2)

	var reduced: bool = Rig.reduced_motion
	Rig.reduced_motion = true
	browser.show_owned(target)
	var before: float = browser.fit_pulse
	await _frames(12)
	var frozen: bool = browser.fit_pulse == before and browser._fit_target() != ""
	Rig.reduced_motion = false
	await _frames(12)
	_check(frozen and browser.fit_pulse != before, "Reduced motion stops the lit-slot pulse; normal motion runs it")
	Rig.reduced_motion = reduced

	var empty_slots := 0
	for index in browser.fit_tiles.size():
		if browser.fit_tiles[index].tooltip_text.contains("Trống"):
			empty_slots += 1
	var demo: Dictionary = Catalog.demo_loadout(browser.draft)
	var expect_empty := 0
	for slot in browser.FIT_SLOTS:
		if demo.get("shirt" if slot == "kit" else slot, "").is_empty():
			expect_empty += 1
	_check(empty_slots == expect_empty and browser.fit_tiles[0].tooltip_text.contains("Bấm để xem"),
		"Slot tooltips name what is worn or say Trống, and tell what a click does")
	_check(browser._empty_text().contains("Cửa hàng") and browser.empty_label.text.is_empty()
		and not browser.empty_label.visible, "An empty tab would say where to get items; a full one shows no note")

	var lapsed := ""
	for record in browser.profile.items:
		if record is Dictionary and Catalog.can_equip(record.get("item_id", "")) \
				and Catalog.item(record.item_id).get("slot_type") != "weapon":
			lapsed = record.item_id
			record.expires_at = int(Time.get_unix_time_from_system()) - 60
			break
	browser.show_owned(lapsed)
	await _frames(2)
	var lapsed_card: Button = browser.cards[browser.visible_ids.find(lapsed)]
	_check(browser.detail_compare.get_parsed_text().begins_with("Hết hạn")
		and lapsed_card.tooltip_text.contains("Hết hạn") and not browser._wears_hint(),
		"An expired item says why it cannot be worn, on the tile and in the detail strip")
	_check(not browser.draft.values().has(lapsed) and not browser.committed.values().has(lapsed)
		and browser.draft == browser.committed, "Gear that expires while the bag is open leaves its slot without a false unsaved change")
	browser.show_page(Profile.load_profile())
	await _frames(2)

	browser.draft.weapon = "weapon_dart"
	browser.committed.weapon = "weapon_dart"
	await _mouse_click(browser.bag_tabs.gear.get_global_rect().get_center())
	browser.show_owned(Catalog.DEMO_DEFAULT_WEAPON)
	await _frames(2)
	var fallback_tile: Button = browser.cards[browser.visible_ids.find(Catalog.DEMO_DEFAULT_WEAPON)]
	_check(browser.detail_status.text == "Đang dùng · vũ khí mặc định" and fallback_tile.is_visible_in_tree(),
		"A hidden saved weapon shows the default weapon as the weapon in use, as the match does")
	browser.show_page(Profile.load_profile())
	await _mouse_click(browser.bag_tabs.fashion.get_global_rect().get_center())
	await _frames(2)


func _check_practice_flow() -> void:
	current_scene._return_to_hub()
	await _wait_for_scene("Hub")
	var room = await _scene()
	_check(room.mode == 2 and room.selected_map == Maps.Id.SKYTRAIN, "Leaving a duel returns to the same tab and map")
	_check(room.duel_items_enabled, "Returning to the room keeps standard combat items available")
	await _mouse_click(room.mode_buttons[1].get_global_rect().get_center())
	_check(room.mode == 1 and room.play_button.text.begins_with("Vào phòng tập"), "The practice tab updates the room")
	_check(not room.setup.is_visible_in_tree(), "Purchased items are hidden in practice")
	await _mouse_click(room.map_buttons[Maps.Id.WIND_TEMPLE].get_global_rect().get_center())
	_check(room.map_title.text == "Đền Đỉnh Gió", "The practice briefing follows the map")
	await _mouse_click(current_scene.play_button.get_global_rect().get_center())
	await _wait_for_scene("Arena")
	var arena = await _scene()
	var hud = arena.hud
	_check(arena.practice and arena.match_state.practice, "The practice tab opens the practice range")
	_check(hud.player_titles[1].text == "Bia" and "Hồi bia" in hud.restart_button.tooltip_text,
		"The practice HUD shows the target and the reset button")
	_check(not hud.support_panel.visible and hud.damage_buttons[1].visible and hud.damage_buttons[4].visible
		and hud.skills_toggle.text == "Kỹ năng: Tắt",
		"Practice shows the damage ladder, hides duel support, and starts with skills off")
	_check(not hud.bag_buttons[0].is_visible_in_tree() and not hud.rage_button.visible,
		"Practice hides purchased items and Nộ")
	_check(hud.status_label.text.begins_with("Phòng tập  ·  Phát 1"), "The status counts the next shot")

	arena.match_state.wind = 0.0
	arena.match_state.weapons[0].crit = 0.0
	_key(KEY_SPACE, true)
	await _frames(roundi(arena.CHARGE_SECONDS / Rules.STEP) * 2 + 2)
	_key(KEY_SPACE, false)
	_check(arena.match_state.turn == 1 and arena.match_state.shots == 0 and arena.match_state.phase == Rules.Phase.AIM,
		"An expired practice charge neither fires nor changes the turn")
	var practice_weapon: Dictionary = arena.match_state.weapons[0]
	var practice_damage := roundi(float(practice_weapon.damage) * float(practice_weapon.attack_multiplier))
	await _practice_shot(arena, 45.0, 0.48)
	_check(arena.match_state.health[1] == Rules.MAX_HP - practice_damage and arena.match_state.active == 0, "A practice hit damages the target without passing the turn")
	_check(arena.ghost_path.size() > 10 and arena.ghost_label == "45° · Lực 48", "The previous trajectory is kept with its angle and power")
	_check("Trúng 1 / 1 phát" in hud.stamina_labels[1].text, "The target card counts hits")
	_check(("Bia mất %d HP" % practice_damage) in hud.feedback_label.text, "Feedback summarises the previous shot")
	# Review R2/R3: target numbers sit left of the HUD target card, and a critical practice line drops the aim to fit.
	# The card lives on the HUD layer; move it into field coordinates to compare with the number (GM-11 camera).
	var target_card: Rect2 = hud.player_cards[1].get_rect()
	target_card.position += arena.view_rect().position
	_check(arena.damage_popups.size() == 1 and arena.damage_popups[0].anchor.x + 50.0 < target_card.position.x,
		"Practice target numbers stay clear of the target card")
	arena.volley_notes.append("Bạo kích")
	arena._report_damage(Vector2i(0, practice_damage))
	_check(arena.last_shot == "Bia mất %d HP  ·  Bạo kích" % practice_damage and arena.volley_notes.is_empty(),
		"A critical practice hit keeps the feedback line short")
	var first_end: Vector2 = arena.ghost_path[arena.ghost_path.size() - 1]
	await _practice_shot(arena, 20.0, 0.40)
	var second_end: Vector2 = arena.ghost_path[arena.ghost_path.size() - 1]
	_check(second_end.distance_to(first_end) > 50.0 and second_end.x > 640.0 and second_end.x < 800.0,
		"The ghost switches to the latest resolved shot")
	_check("Chạm đá" in hud.feedback_label.text and hud.status_label.text.contains("Phát 3"), "A gate hit is identified and counted")

	var practice_controls: Array[Button] = [hud.skills_toggle, hud.damage_buttons[0], hud.wind_button]
	for index in range(practice_controls.size() - 1):
		_check(not practice_controls[index].get_global_rect().intersects(practice_controls[index + 1].get_global_rect()),
			"Practice tools have separate click areas")
	await _mouse_click(hud.skills_toggle.get_global_rect().get_center())
	_check(arena.match_state.skills_enabled and hud.skills_toggle.text == "Kỹ năng: Bật"
		and not hud.damage_buttons[0].disabled, "The skill switch turns the +30% item on")
	await _mouse_click(hud.wind_button.get_global_rect().get_center())
	_check(hud.feedback_label.text.begins_with("Đã đổi gió"), "The wind button rolls a new wind")
	_key(KEY_R, true)
	await _frames(2)
	_check(arena.match_state.health[1] == Rules.MAX_HP and arena.match_state.shots == 0 and arena.ghost_path.is_empty(),
		"Reset restores the target, counters and ghost")
	_key(KEY_ESCAPE, true)
	await _wait_for_scene("Hub")
	room = await _scene()
	_check(room.mode == 1 and room.selected_map == Maps.Id.WIND_TEMPLE and room.mode_buttons[1].button_pressed,
		"Leaving practice returns to the practice tab and map")
	_key(KEY_ESCAPE, true)
	await _wait_for_scene("Lobby")
	_check(is_instance_valid(current_scene) and current_scene.name == "Lobby", "Escape in the room returns to the lobby")


func _check_default_demo_map() -> void:
	var direct = load("res://battle/arena.tscn").instantiate()
	_check(direct.map_id == Maps.Id.WIND_TEMPLE, "Running the default arena scene opens Wind Temple")
	direct.free()
	var single_room = current_scene
	await _mouse_click(single_room.mode_buttons[2].get_global_rect().get_center())
	await _mouse_click(single_room.purchase_seat_buttons[1].get_global_rect().get_center())
	await _mouse_click(single_room.purchase_shop_buttons[0].get_global_rect().get_center())
	_check(single_room.purchased_loadouts[1][0] == Rules.Item.FREEZE and single_room.battle_item_count() == 1
		and single_room.wallet_label.text.ends_with("Trừ khi vào: %d" % Economy.BATTLE_ITEM_PRICE),
		"Khiêu chiến prices P2's Freeze before entering")
	await _mouse_click(single_room.mode_buttons[1].get_global_rect().get_center())
	_check(single_room.battle_loadouts().is_empty() and single_room.battle_item_count() == 0,
		"Phòng tập carries neither bag")
	await _mouse_click(single_room.mode_buttons[2].get_global_rect().get_center())
	_check(single_room.purchased_loadouts[1][0] == Rules.Item.FREEZE and single_room.battle_item_count() == 1,
		"Returning to Khiêu chiến brings P2's pick back")
	await _mouse_click(single_room.mode_buttons[0].get_global_rect().get_center())
	_check(single_room.battle_loadouts()[1].is_empty() and single_room.wallet_label.text.ends_with("Trừ khi vào: 0"),
		"Trận đơn drops P2's bag from the preview")
	var single_gold: int = Economy.balance(Profile.load_profile(), "gold")
	var duel = await _play_from_room()
	_check(Economy.balance(Profile.load_profile(), "gold") == single_gold
		and duel.match_state.item_charges[1].get(Rules.Item.FREEZE, 0) == 0
		and duel.purchased_loadouts[1].is_empty(),
		"Trận đơn charges nothing for P2's Khiêu chiến bag and gives P2 no bought Freeze (SD-02 1.4)")
	_check(duel.match_state.map_id == last_found_map and duel.get_node(duel.MAP_NODES[last_found_map]).visible,
		"Trận đơn plays the map the search found")
	duel._restart()
	_check(duel.match_state.map_id == last_found_map, "Restart keeps the found map")
	duel._return_to_hub()
	await _wait_for_scene("Hub")
	var room = await _scene()
	await _mouse_click(room.mode_buttons[1].get_global_rect().get_center())
	_check(room.map_buttons[Maps.Id.WIND_TEMPLE].button_pressed, "The practice room defaults to Wind Temple")
	await _mouse_click(room.play_button.get_global_rect().get_center())
	await _wait_for_scene("Arena")
	var drill = await _scene()
	_check(drill.practice and drill.match_state.map_id == Maps.Id.WIND_TEMPLE
		and drill.get_node("WindTemple").visible, "Starting practice without a map change plays Wind Temple")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _wait_for_scene("Hub")
	room = await _scene()
	await _mouse_click(room.mode_buttons[0].get_global_rect().get_center())


func _practice_shot(arena, angle: float, shot_power: float) -> void:
	arena.angle = angle
	arena.power = shot_power
	arena.charge_source = arena.ChargeSource.KEYBOARD
	var shots: int = arena.match_state.shots
	_key(KEY_SPACE, false)
	await _frames(2)
	_check(arena.match_state.shots == shots + 1, "Releasing fires a practice shot")
	for frame in range(240):
		if arena.match_state.phase == Rules.Phase.AIM:
			break
		await physics_frame
	await _frames(2)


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


func _check_consecutive_turn_intro() -> void:
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fair_mode = true
	root.add_child(arena)
	arena.set_physics_process(false)
	var state = arena.match_state
	var seat: int = state.active
	var before: int = state.turn
	state.delay[seat] = 0
	state.delay[1 - seat] = 100000
	_check(state.pass_turn() and state.active == seat and state.turn == before + 1,
		"Delay can give the same player another playable turn")
	arena._physics_process(Rules.STEP)
	_check(arena.hud.turn_intro.visible and arena.hud.turn_intro_label.text == "Đến lượt P%d!" % (seat + 1)
		and state.aim_ticks == Rules.AIM_TICKS and arena.intro_remaining > 0.0,
		"The same player sees the turn announcement before the clock starts")
	for tick in range(ceili(arena.TURN_INTRO_DURATION / Rules.STEP) + 1):
		arena._physics_process(Rules.STEP)
	_check(not arena.hud.turn_intro.visible and state.aim_ticks < Rules.AIM_TICKS,
		"The clock starts after the announcement")
	before = state.turn
	state.delay[seat] = 100000
	state.delay[1 - seat] = 0
	state.frozen[1 - seat] = 1
	_check(state.pass_turn() and state.active == seat and state.turn == before + 2,
		"A frozen opponent is skipped before the same player acts again")
	arena._physics_process(Rules.STEP)
	_check(arena.hud.turn_intro.visible and state.aim_ticks == Rules.AIM_TICKS,
		"A playable turn after a frozen skip gets an announcement and a full clock")
	arena.queue_free()


func _wait_for_turn_controls(arena: Node) -> void:
	await _frames(ceili(arena.intro_remaining / Rules.STEP) + 2)


func _wait_for_scene(scene_name: String) -> void:
	for frame in range(10):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.name == scene_name:
			return


func _check_skill_rules() -> void:
	var baseline := Rules.new(P1_OPENING_SEED)
	var powered := Rules.new(P1_OPENING_SEED)
	var shielded := Rules.new(P1_OPENING_SEED)
	shielded.active = 1
	_check(shielded.use_skill(Rules.Skill.GUARD), "P2 can arm a shield")
	_resolve_shot(shielded, 55.0, 0.0)
	_check(shielded.active == 0 and shielded.guarding[1], "Shield stays armed on the opponent's turn")
	_check(powered.use_item(Rules.Item.DAMAGE_30), "P1 can boost their shot")
	_check(powered.use_skill(Rules.Skill.GUARD) and not powered.use_skill(Rules.Skill.GUARD),
		"A skill cannot spend its cost twice in one turn")
	for state: Rules in [baseline, powered, shielded]:
		state.wind = 2.1
		_resolve_shot(state, 45.0, 0.46)
	_check(powered.health[1] < baseline.health[1], "Boost raises actual damage")
	_check(shielded.health[1] > baseline.health[1], "Shield reduces actual damage")
	# The shield cost raised P2's delay, so P1 may play again before P2 returns.
	while shielded.active == 0 and shielded.phase == Rules.Phase.AIM:
		_resolve_shot(shielded, 80.0, 0.0)
	_check(not shielded.guarding[1] and shielded.stamina[1] == Rules.MAX_STAMINA,
		"Shield expires and stamina refills at the owner's next turn")
	_check(powered.damage_items.is_empty(), "Boost expires when the shot resolves")
	powered.stamina[powered.active] = Rules.SKILL_COSTS[Rules.Skill.GUARD] - 1
	_check(not powered.use_skill(Rules.Skill.GUARD), "A skill requires enough stamina")


func _check_temple_rules() -> void:
	for shooter in range(2):
		var low := Rules.new(1, Maps.DEFAULT_MAP)
		low.active = shooter
		low.wind = 0.0
		_resolve_shot(low, 20.0, 0.40)
		_check(low.has_impact and low.impact.x > 640.0 and low.impact.x < 800.0,
			"The gate stops shallow shots from both sides")
		_check(low.health[1 - shooter] == Rules.MAX_HP, "The gate keeps the opponent out of blast range")

		var high := Rules.new(1, Maps.DEFAULT_MAP)
		high.active = shooter
		high.wind = 0.0
		_resolve_shot(high, 45.0, 0.48)
		_check(high.has_impact and high.health[1 - shooter] < Rules.MAX_HP,
			"Both spawns damage the opponent with the same angle and power")
		var finish := Rules.new(1, Maps.DEFAULT_MAP)
		finish.active = shooter
		for shot in range(12):
			if finish.phase == Rules.Phase.FINISHED:
				break
			finish.wind = 0.0
			_resolve_shot(finish, 45.0, 0.48)
		_check(finish.phase == Rules.Phase.FINISHED and finish.winner != -1,
			"A full HP match can finish from either spawn")


func _check_rage_rules() -> void:
	var duel := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	_no_crit(duel)
	_check(not duel.use_rage(), "Rage starts empty")
	duel.wind = 0.0
	_resolve_shot(duel, 45.0, 0.48)
	_check(duel.active == 1 and duel.rage[1] == DIRECT_HIT / Rules.RAGE_HP_PER_POINT and duel.rage[0] == Rules.SHOT_RAGE,
		"Taking opponent damage builds the receiver's rage")
	duel.rage[1] = Rules.MAX_RAGE
	_check(duel.use_rage() and duel.can_use_item(Rules.Item.DAMAGE_30), "Rage stacks with damage items")
	_check(not duel.use_rage() and duel.rage_armed and duel.rage[1] == 0, "Pow cannot be cancelled and spends the bar (SD-07)")
	_check(duel.use_skill(Rules.Skill.GUARD), "Rage can be combined with a shield")
	duel.wind = 0.0
	_resolve_shot(duel, 45.0, 0.48)
	_check(duel.health[0] == Rules.MAX_HP - roundi(Rules.BASE_DAMAGE * Rules.RAGE_DAMAGE_MULTIPLIER)
		and duel.rage[1] == Rules.SHOT_RAGE and not duel.rage_armed,
		"A rage shot consumes the charge and applies 20% bonus damage")
	duel.rage[0] = Rules.MAX_RAGE
	_check(duel.use_rage(), "A full bar arms rage")
	duel.wind = 0.0
	_resolve_shot(duel, 45.0, 1.0)
	_check(duel.rage[0] == Rules.SHOT_RAGE and not duel.rage_armed, "A rage shot also consumes charge when it misses")


func _check_fixed_terrain_movement() -> void:
	for shooter in range(2):
		var duel := Rules.new(1, Maps.DEFAULT_MAP)
		duel.active = shooter
		var inward := 1 if shooter == 0 else -1
		var spawn := Maps.spawn(Maps.DEFAULT_MAP, shooter)
		var shapes := duel.terrain.duplicate()
		# Spend stamina down to a 250-unit walk: it ends on the bridge before the gate (1440 field, GM-11).
		const WALK := 250
		duel.stamina[shooter] = WALK
		for step in range(ceili(WALK / Rules.MOVE_PER_STEP) + 30):
			duel.move_active(inward)
		var position := duel.feet[shooter]
		_check(position.y > spawn.y, "Walking down the stairs lowers the fighter")
		_check(absf(position.x - spawn.x) == WALK and duel.walk_left() == 0.0 and duel.stamina[shooter] == 0
			and not duel.can_move(), "Walking spends one stamina per unit and stops when stamina runs out")
		_check(duel.fighter(shooter).end.y == position.y and duel.muzzle() == position + duel.muzzle_offset(shooter) * Vector2(inward, 1),
			"Fighter collision and muzzle follow the new position")
		duel.wind = 0.0
		duel.fire(20.0, 0.40)
		duel.move_active(inward)
		_check(duel.feet[shooter] == position, "A fighter cannot move during flight")
		for step in range(240):
			if duel.phase != Rules.Phase.FLIGHT:
				break
			duel.advance_shot()
		_check(duel.terrain == shapes and duel.active != shooter
			and duel.walk_left() == duel.stamina_cap(duel.active) and duel.walk_spent == 0,
			"A shot leaves the geometry intact and refreshes movement for the next player")
		duel.active = shooter
		duel.stamina[shooter] = duel.stamina_cap(shooter)
		for step in range(200):
			duel.move_active(inward)
		var gate_side := 650.0 if shooter == 0 else 790.0
		_check(absf(duel.feet[shooter].x - gate_side) >= Rules.FIGHTER_SIZE.x / 2.0 and duel.walk_left() > 0.0,
			"The gate blocks walking without consuming unused movement")

	var edge := Rules.new(P1_OPENING_SEED)
	for step in range(240):
		edge.move_active(-1)
	_check(edge.fighter(0).position.x >= 0.0 and edge.feet[0].y == Maps.spawn(Maps.DEFAULT_MAP, 0).y,
		"The plateau edge stops a fighter")
	# Playtest 2026-12-14: fighters walk through each other like DDTank41.
	var crossing := Rules.new(P1_OPENING_SEED)
	crossing.feet[1] = crossing.feet[0] + Vector2(Rules.FIGHTER_SIZE.x + Rules.MOVE_PER_STEP, 0)
	crossing.move_active(1)
	crossing.move_active(1)
	_check(crossing.fighter(0).intersects(crossing.fighter(1))
		and crossing.stamina[0] == crossing.stamina_cap(0) - roundi(2.0 * Rules.MOVE_PER_STEP),
		"The fighter walks into the opponent's body instead of stopping at it")
	crossing.move_active(-1)
	_check(crossing.feet[0] == Maps.spawn(Maps.DEFAULT_MAP, 0) + Vector2(Rules.MOVE_PER_STEP, 0)
		and crossing.stamina[0] == crossing.stamina_cap(0) - roundi(3.0 * Rules.MOVE_PER_STEP),
		"Backtracking counts toward the same movement budget")
	var practice := Rules.new(1, Maps.DEFAULT_MAP, true)
	practice.move_active(1)
	_check(practice.feet[0] == Maps.spawn(Maps.DEFAULT_MAP, 0), "Practice stays on its original firing spot")


func _check_practice_rules() -> void:
	var drill := Rules.new(1, Maps.DEFAULT_MAP, true)
	_no_crit(drill)
	_check(not drill.skills_enabled and not drill.can_use_item(Rules.Item.DAMAGE_30),
		"Practice starts with skills off")
	drill.wind = 0.0
	_resolve_shot(drill, 45.0, 0.48)
	_check(drill.active == 0 and drill.phase == Rules.Phase.AIM and drill.turn == 1,
		"A practice shot keeps the same shooter without passing the turn")
	_check(drill.shots == 1 and drill.hits == 1 and drill.health[1] == Rules.MAX_HP - DIRECT_HIT,
		"A direct practice hit counts the shot, the hit and damages the target")
	_check(drill.rage[1] == 0 and not drill.use_rage(), "Practice has no rage mechanic")
	_check(drill.health[0] == Rules.MAX_HP and drill.wind == 0.0,
		"The shooter takes no damage and the wind holds between practice shots")
	_resolve_shot(drill, 20.0, 0.40)
	_check(drill.shots == 2 and drill.hits == 1 and drill.health[1] == Rules.MAX_HP - DIRECT_HIT,
		"A gate hit counts as a miss on the target")
	var hits_to_break := ceili(float(Rules.MAX_HP) / DIRECT_HIT)
	for shot in range(hits_to_break - 1):
		_resolve_shot(drill, 45.0, 0.48)
	_check(drill.health[1] == 0 and drill.shots_to_break == hits_to_break + 1 and drill.phase == Rules.Phase.AIM,
		"Breaking the target records the shot count and practice keeps going")
	_resolve_shot(drill, 80.0, 0.10)
	_check(drill.shots_to_break == hits_to_break + 1 and drill.shots == hits_to_break + 2, "Later shots keep the break record")
	drill.set_skills_enabled(true)
	_check(drill.use_item(Rules.Item.DAMAGE_30) and not drill.can_use_skill(Rules.Skill.GUARD),
		"Practice skills allow boost and leave out the shield")
	_resolve_shot(drill, 45.0, 0.48)
	_check(drill.damage_items.is_empty() and drill.stamina[0] == Rules.MAX_STAMINA,
		"Boost expires after the practice shot and stamina refills per shot")
	drill.reset_target()
	_check(drill.health[1] == Rules.MAX_HP and drill.shots == 0 and drill.hits == 0
		and drill.shots_to_break == 0 and drill.stamina[0] == Rules.MAX_STAMINA,
		"Reset restores the target and clears the counters")
	var duel := Rules.new(1)
	duel.reroll_wind()
	duel.reset_target()
	_check(duel.skills_enabled and duel.shots == 0, "Duel matches ignore practice commands")


func _resolve_shot(state: Rules, angle: float, power: float) -> void:
	state.fire(angle, power)
	for step in range(240):
		if state.phase != Rules.Phase.FLIGHT:
			return
		state.advance_shot()
	_check(false, "Shot should resolve within 240 simulation steps")


## Current scene after a change_scene_to_file; physics frames can tick before the swap lands.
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


## Critical hits can land in every mode (GM-9.5); exact damage checks turn them off.
func _no_crit(state: Rules) -> void:
	for config in state.weapons:
		config.crit = 0.0


## SD-15 D9: wearing saves at once, so a check that wore something puts the earlier set back.
func _restore_bag(browser: Control, loadout: Dictionary) -> void:
	Profile.save_loadout(Profile.load_profile(), loadout)
	browser.show_page(Profile.load_profile())
	await _frames(2)
