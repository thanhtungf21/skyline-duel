extends SceneTree

const Maps = preload("res://battle/duel_map.gd")
const Rules = preload("res://battle/match_rules.gd")

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check_skill_rules()
	_check_skyport_rules()
	_check_practice_rules()
	root.size = Vector2i(960, 540)
	var result := change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene")))
	if result != OK:
		push_error("Could not load the game's main scene")
		quit(1)
		return
	await scene_changed
	_check(current_scene.name == "Hub", "Game opens in the hub")
	_check(current_scene.map_buttons[Maps.Id.SKYPORT].button_pressed, "Skyport is the featured map")
	await _mouse_click(Vector2(221, 307))
	_check(current_scene.map_title.text == "Mái nhà hoàng hôn", "Pointer selection updates the map briefing")
	_check(not current_scene.map_buttons[Maps.Id.SKYPORT].button_pressed, "Only one map is selected")
	current_scene.map_buttons[Maps.Id.SKYPORT].grab_focus()
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await _frames(2)
	_check(current_scene.map_title.text == "Bến Mây", "Keyboard selection updates the map briefing")
	await _mouse_click(Vector2(214, 400))
	var arena = current_scene
	_check(arena.name == "Arena", "Play opens the arena")
	_check(arena.match_state.map_id == Maps.Id.SKYPORT and arena.get_node("Skyport").visible,
		"Skyport selection loads matching rules and art")
	_check(arena.hud.status_label.text.begins_with("Lượt 1  ·  P1"), "HUD announces the first turn")
	_check(arena.hud.hp_labels[1].text == "100 / 100 HP", "HUD shows full HP")
	arena.match_state.wind = 30.0

	var angle_before: float = arena.angle
	await _mouse_click(Vector2(126, 493))
	_check(arena.angle > angle_before, "Clicking + adjusts the angle")
	_check("sang phải" in arena.hud.wind_label.text, "HUD describes positive wind direction")
	await _mouse_click(Vector2(190, 462))
	_check(arena.angle > 65.0, "The angle slider adjusts the aim")
	_key(KEY_1, true)
	await _frames(2)
	_check(arena.hud.stamina_bars[0].value == 60, "The damage shortcut spends stamina")
	await _mouse_click(Vector2(825, 497))
	_check(arena.hud.stamina_bars[0].value == 25, "The shield button spends stamina")
	_check("Khiên" in arena.hud.stamina_labels[0].text, "The HUD shows a shield when armed")

	_key(KEY_SPACE, true)
	await _frames(6)
	_check(arena.power > 0.0, "Holding Space charges power")
	_check("Đang tích lực" in arena.hud.status_label.text, "HUD shows charging state")
	_key(KEY_SPACE, false)
	await _frames(2)
	_check(arena.match_state.phase == Rules.Phase.FLIGHT, "Releasing Space launches the shot")
	_check(arena.hud.fire.disabled and arena.hud.angle_up.disabled, "Aim controls are disabled during flight")
	_check(not arena.hud.angle_slider.editable and arena.hud.skill_buttons[0].disabled,
		"The slider and skills are disabled during flight")
	_check(arena.hud.last_power > 0.0, "HUD remembers the released power")

	for frame in range(180):
		if arena.match_state.turn == 2:
			break
		await physics_frame
	_check(arena.match_state.turn == 2, "The shot resolves and passes the turn")
	await _frames(2)
	_check("Lượt 2  ·  P2" in arena.hud.status_label.text, "HUD announces the new shooter")
	_check(not arena.hud.fire.disabled, "Aim controls are enabled for the next turn")

	_mouse(Vector2(390, 470), true)
	await _frames(6)
	_check(arena.power > 0.0, "Holding the on-screen button charges power")
	_mouse(Vector2(390, 470), false)
	await _frames(2)
	_check(arena.match_state.phase == Rules.Phase.FLIGHT, "Releasing the on-screen button fires")

	_key(KEY_R, true)
	await _frames(2)
	_check(arena.match_state.turn == 1 and arena.hud.hp_bars[1].value == 100, "Restart resets the match and HUD")
	_check(arena.hud.stamina_bars[0].value == 100 and arena.hud.last_power < 0.0,
		"Restart restores stamina and clears the previous power mark")
	_check(arena.match_state.map_id == Maps.Id.SKYPORT, "Restart keeps the selected map")
	_key(KEY_ESCAPE, true)
	for frame in range(4):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.name == "Hub":
			break
	_check(is_instance_valid(current_scene) and current_scene.name == "Hub", "Escape returns to the hub")
	await _mouse_click(Vector2(221, 307))
	await _mouse_click(Vector2(214, 400))
	arena = current_scene
	_check(arena.match_state.map_id == Maps.Id.ROOFTOP and arena.get_node("Rooftop").visible,
		"Rooftop selection still opens the original arena")
	if not failed:
		print("PASS: hub and both maps, angle controls, keyboard and pointer fire, skills, damage, HUD, restart, return to hub")
	quit(int(failed))


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)


func _check_skill_rules() -> void:
	var baseline := Rules.new(1)
	var powered := Rules.new(1)
	var shielded := Rules.new(1)
	shielded.active = 1
	_check(shielded.use_skill(Rules.Skill.GUARD), "P2 can arm a shield")
	_resolve_shot(shielded, 55.0, 0.0)
	_check(shielded.active == 0 and shielded.guarding[1], "Shield stays armed on the opponent's turn")
	_check(powered.use_skill(Rules.Skill.BOOST), "P1 can boost their shot")
	_check(not powered.use_skill(Rules.Skill.BOOST), "A skill cannot spend its cost twice in one turn")
	for state: Rules in [baseline, powered, shielded]:
		state.wind = 30.0
		_resolve_shot(state, 42.0, 0.67)
	_check(powered.health[1] < baseline.health[1], "Boost raises actual damage")
	_check(shielded.health[1] > baseline.health[1], "Shield reduces actual damage")
	_check(not shielded.guarding[1] and shielded.stamina[1] == 90,
		"Shield expires and stamina recovers at the owner's next turn")
	_check(not powered.boosted, "Boost expires when the shot resolves")
	powered.stamina[powered.active] = 34
	_check(not powered.use_skill(Rules.Skill.GUARD), "A skill requires enough stamina")


func _check_skyport_rules() -> void:
	for shooter in range(2):
		var low := Rules.new(1, Maps.Id.SKYPORT)
		low.active = shooter
		low.wind = 0.0
		_resolve_shot(low, 20.0, 0.75)
		var tower_face := Maps.SKYPORT_TOWER.position.x if shooter == 0 else Maps.SKYPORT_TOWER.end.x
		_check(low.has_impact and is_equal_approx(low.impact.x, tower_face),
			"The tower stops shallow shots from both sides")
		_check(low.health[1 - shooter] == Rules.MAX_HP, "The tower keeps the opponent out of blast range")

		for wind in [-45.0, 0.0, 45.0]:
			var high := Rules.new(1, Maps.Id.SKYPORT)
			high.active = shooter
			high.wind = wind if shooter == 0 else -wind
			var shot_power := 0.65 if wind > 0.0 else 0.70
			if wind == 0.0:
				var finish := Rules.new(1, Maps.Id.SKYPORT)
				finish.active = shooter
				finish.wind = 0.0
				finish.health[1 - shooter] = 60
				_resolve_shot(finish, 45.0, shot_power)
				_check(finish.phase == Rules.Phase.FINISHED and finish.winner == shooter,
					"A direct hit can finish the match from either spawn")
			_resolve_shot(high, 45.0, shot_power)
			_check(high.has_impact and high.health[1 - shooter] < Rules.MAX_HP,
				"Both spawns can clear the tower and damage the opponent across the wind range")


func _check_practice_rules() -> void:
	var drill := Rules.new(1, Maps.Id.SKYPORT, true)
	_check(not drill.skills_enabled and not drill.can_use_skill(Rules.Skill.BOOST),
		"Practice starts with skills off")
	drill.wind = 0.0
	_resolve_shot(drill, 45.0, 0.70)
	_check(drill.active == 0 and drill.phase == Rules.Phase.AIM and drill.turn == 1,
		"A practice shot keeps the same shooter without passing the turn")
	_check(drill.shots == 1 and drill.hits == 1 and drill.health[1] == 40,
		"A direct practice hit counts the shot, the hit and damages the target")
	_check(drill.health[0] == Rules.MAX_HP and drill.wind == 0.0,
		"The shooter takes no damage and the wind holds between practice shots")
	_resolve_shot(drill, 20.0, 0.75)
	_check(drill.shots == 2 and drill.hits == 1 and drill.health[1] == 40,
		"A tower hit counts as a miss on the target")
	_resolve_shot(drill, 45.0, 0.70)
	_check(drill.health[1] == 0 and drill.shots_to_break == 3 and drill.phase == Rules.Phase.AIM,
		"Breaking the target records the shot count and practice keeps going")
	_resolve_shot(drill, 80.0, 0.10)
	_check(drill.shots_to_break == 3 and drill.shots == 4, "Later shots keep the break record")
	drill.set_skills_enabled(true)
	_check(drill.use_skill(Rules.Skill.BOOST) and not drill.can_use_skill(Rules.Skill.GUARD),
		"Practice skills allow boost and leave out the shield")
	_resolve_shot(drill, 45.0, 0.70)
	_check(not drill.boosted and drill.stamina[0] == 85,
		"Boost expires after the practice shot and stamina recovers per shot")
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


func _frames(count: int) -> void:
	for frame in count:
		await physics_frame


func _mouse_click(position: Vector2) -> void:
	_mouse(position, true)
	await _frames(2)
	_mouse(position, false)
	await _frames(2)


func _mouse(position: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = position
	event.global_position = position
	event.pressed = pressed
	root.push_input(event, true)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()
