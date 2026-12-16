extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): SD-12 GM-8b Đổi gió and GM-8d Kích nộ as bag slots on Đền Đỉnh Gió.
## P1 carries Đổi gió + 2 Kích nộ, P2 carries nothing. Shows the slots, Đổi gió flipping the wind, two Kích nộ
## filling the Nộ bar so the Nộ button lights up in the same turn.
## Run with tools/capture-script.sh res://tools/captures/sd12_kich_no.gd <output-dir>.

const Rules = preload("res://battle/match_rules.gd")
var out_dir := ""


func _init() -> void:
	_run.call_deferred()


func _save(name: String, size := Vector2i(640, 360)) -> void:
	root.size = size
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s-%d.png" % [out_dir, name, size.x])
	print("Saved ", name)


func _both(name: String) -> void:
	await _save(name)
	await _save(name, Vector2i(960, 540))


func _steps(count: int) -> void:
	for i in count:
		await physics_frame


func _dump(arena, tag: String) -> void:
	var state = arena.match_state
	print("%s | active=%d wind=%.1f rage=%s stamina=%s spent=%s | %s" % [tag, state.active, state.wind,
		state.rage, state.stamina, state.bag_spent[state.active], arena.last_shot])


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fighter_loadouts.assign([{"weapon": "weapon_fruit"}, {"weapon": "weapon_grenade"}])
	arena.purchased_loadouts = [[Rules.Item.WIND, Rules.Item.RAGE_UP, Rules.Item.RAGE_UP], []]
	root.add_child(arena)
	await _steps(200)
	while arena.match_state.active != 0:
		arena._pass_turn()
		await _steps(200)
	arena.match_state.wind = 2.4
	arena._refresh_hud()
	_dump(arena, "01 P1 ngắm, túi Đổi gió + 2 Kích nộ")
	await _both("01-p1-tui")
	arena._use_bag(0)
	await _steps(10)
	_dump(arena, "02 P1 dùng Đổi gió")
	await _both("02-p1-doi-gio")
	arena.match_state.stamina[0] = Rules.MAX_STAMINA
	arena._use_bag(1)
	await _steps(10)
	_dump(arena, "03 P1 dùng Kích nộ")
	await _both("03-p1-kich-no")
	arena.match_state.stamina[0] = Rules.MAX_STAMINA
	arena._use_bag(2)
	await _steps(10)
	_dump(arena, "04 P1 Kích nộ lần hai, Nộ đầy")
	await _both("04-p1-no-day")
	quit()
