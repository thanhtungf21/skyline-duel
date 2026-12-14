extends SceneTree

## SD-02 phase 3.1: turn count and "Dự kiến tiếp" row under the "Đến lượt" plate. Shoots the opening
## turn, the seat on turn playing twice more, a frozen opponent, one turn left, the last turn and the
## shell in flight (row hidden), at 960×540 and 640×360.
## Run with tools/capture-script.sh res://tools/captures/sd02_hud_luot_du_bao.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
var out_dir := ""
var arena: Node


func _save(name: String, sizes := SIZES) -> void:
	for size in sizes:
		root.size = size
		for frame in 6:
			await physics_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		var state: Rules = arena.match_state
		print("Saved %s · turn %d · P%d aiming · forecast(2) %s" % [path, state.turn, state.active + 1, state.forecast(2)])


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	for frame in 4:
		await process_frame
	var state: Rules = arena.match_state
	await _wait_aim()
	state.aim_ticks = 20 * 60 - 1
	await _save("01-mo-tran")

	var other := 1 - state.active
	state.delay[other] = 9000
	await _save("02-lap-ghe")
	state.delay[other] = 0

	state.frozen[other] = 1
	await _save("03-doi-thu-bang")
	state.frozen[other] = 0

	state.turn = Rules.MAX_TURNS - 1
	await _save("04-con-mot-luot")
	state.turn = Rules.MAX_TURNS
	await _save("05-luot-cuoi")
	state.turn = 1

	state.fire(45.0, 0.6)
	for frame in 8:
		await physics_frame
	await _save("06-dan-bay", [SIZES[0]])
	quit()


func _wait_aim() -> void:
	for frame in 240:
		if arena.match_state.phase == Rules.Phase.AIM and arena.hud.power_enabled and arena.intro_remaining <= 0.0:
			return
		await physics_frame


func _initialize() -> void:
	call_deferred("_run")
