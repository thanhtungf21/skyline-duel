extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): SD-12 GM-9 critical hits and GM-10 floating damage numbers,
## from real shots. Run with tools/capture-script.sh res://tools/captures/sd12_crit_numbers.gd [output-dir];
## images land in the output dir (captures/<date>/ by default), never straight in screenshots/.
const Rules = preload("res://battle/match_rules.gd")

var out_dir := ""
var arena


func _initialize() -> void:
	call_deferred("_run")


func _save(name: String, sizes := [Vector2i(960, 540)]) -> void:
	for size in sizes:
		root.size = size
		arena.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)
	root.size = Vector2i(960, 540)


func _prepare(crit: float, p2_hp := 3000) -> Rules:
	arena._restart()
	var state: Rules = arena.match_state
	state.wind = 0.0
	state.active = 0
	state.max_hp[1] = p2_hp
	state.health[1] = p2_hp
	state.weapons[0].crit = crit
	state.weapons[1].crit = 0.0
	return state


## Fire a real volley and stop shortly after the first number appears, while popups are still on screen.
func _shoot(angle: float, power: float, hold_frames: int) -> void:
	arena.angle = angle
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = power
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	for step in 400:
		await physics_frame
		if not arena.damage_popups.is_empty():
			break
	for step in hold_frames:
		await physics_frame
	arena.set_physics_process(false)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	DirAccess.make_dir_recursive_absolute(out_dir)
	root.size = Vector2i(960, 540)
	arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fighter_loadouts.assign([{"weapon": "weapon_fruit"}, {"weapon": "weapon_grenade"}])
	root.add_child(arena)
	await process_frame

	# 1. Plain hit: number rises over P2, feedback line shows the HP lost.
	_prepare(0.0)
	await _shoot(45.0, 0.45, 14)
	await _save("01-trung-thuong", [Vector2i(960, 540), Vector2i(640, 360)])

	# 2. Critical hit: red number pops with BẠO KÍCH, feedback line notes Bạo kích.
	arena.set_physics_process(true)
	_prepare(1.0)
	await _shoot(45.0, 0.45, 6)
	await _save("02-chi-mang-dang-bung")
	arena.set_physics_process(true)
	for step in 30:
		await physics_frame
	arena.set_physics_process(false)
	await _save("03-chi-mang-on-dinh", [Vector2i(960, 540), Vector2i(640, 360)])

	# 3. Giỏ Đồ Pow: three bullets, all critical, stack without overlapping.
	arena.set_physics_process(true)
	var state := _prepare(1.0)
	state.rage[0] = Rules.MAX_RAGE
	state.toggle_rage()
	await _shoot(45.0, 0.45, 0)
	arena.set_physics_process(true)
	while arena.match_state.phase == Rules.Phase.FLIGHT:
		await physics_frame
	for step in 4:
		await physics_frame
	arena.set_physics_process(false)
	await _save("04-ba-tia-chi-mang", [Vector2i(960, 540), Vector2i(640, 360)])

	# 4. Self-hit critical: the shooter's own luck applies (GM-9.5).
	arena.set_physics_process(true)
	state = _prepare(1.0)
	arena.set_physics_process(false)
	arena.volley_shooter = 0
	arena.volley_health = Vector2i(state.health[0], state.health[1])
	state._apply_blast(state.fighter(0).get_center() + Vector2(24, 0), 1.0, Rules.Ammo.NORMAL)
	arena._consume_events()
	arena.blasts.clear()
	arena._report_damage(arena.volley_health - Vector2i(state.health[0], state.health[1]))
	arena._append_notes(true)
	for popup in arena.damage_popups:
		popup.age = 0.5
	arena._refresh_hud()
	await _save("05-tu-trung-chi-mang")
	arena.set_physics_process(true)
	arena.queue_free()
	await process_frame

	# 5. Practice target critical hit.
	arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.practice = true
	arena.fighter_loadouts.assign([{"weapon": "weapon_fruit"}, {"weapon": "weapon_grenade"}])
	root.add_child(arena)
	await process_frame
	arena.match_state.wind = 0.0
	arena.match_state.weapons[0].crit = 1.0
	await _shoot(45.0, 0.45, 10)
	await _save("06-phong-tap-chi-mang", [Vector2i(960, 540), Vector2i(640, 360)])
	quit()
