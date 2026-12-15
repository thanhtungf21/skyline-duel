extends SceneTree

## SD-02 phase 3: turn count under the "Đến lượt" plate, turn order kept hidden, and the turn banner
## naming an extra turn after it happens. Shoots the opening turn, the last turn, the banner when the same
## seat aims twice, the banner after a frozen opponent and the shell in flight, at 960×540 and 640×360.
## Run with tools/capture-script.sh res://tools/captures/sd02_hud_so_luot.gd [output-dir].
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
		print("Saved %s · turn %d · P%d aiming · extra turn %s" % [path, state.turn, state.active + 1, arena.intro_extra])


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

	# Jumping the turn number by hand must not start a turn banner.
	state.turn = Rules.MAX_TURNS
	arena.intro_turn = state.turn
	await _save("02-luot-cuoi")
	state.turn = 1
	arena.intro_turn = state.turn

	var seat := state.active
	state.delay[1 - seat] += 9000
	state.fire(45.0, 0.6)
	await _wait_banner()
	await _save("03-them-luot")
	state.delay[1 - seat] -= 9000

	await _wait_aim()
	state.frozen[1 - state.active] = 1
	state.fire(45.0, 0.6)
	await _wait_banner()
	await _save("04-doi-thu-bang")

	await _wait_aim()
	state.fire(45.0, 0.6)
	for frame in 8:
		await physics_frame
	await _save("05-dan-bay", [SIZES[0]])
	quit()


## Waits until the banner of the next aim turn has faded in.
func _wait_banner() -> void:
	for frame in 900:
		if arena.match_state.phase == Rules.Phase.AIM and arena.hud.turn_intro.visible:
			for wait in 15:
				await physics_frame
			return
		await physics_frame


func _wait_aim() -> void:
	for frame in 900:
		if arena.match_state.phase == Rules.Phase.AIM and arena.hud.power_enabled and arena.intro_remaining <= 0.0:
			return
		await physics_frame


func _initialize() -> void:
	call_deferred("_run")
