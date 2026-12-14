extends SceneTree

## SD-02 phase 2.2: seat identity and HP on the top HUD. Shoots the opening seat at full HP, a hit on
## the opponent while the camera only shows the seat on turn, the turn passing to the hurt seat, a
## Real-stats match whose seats have different max HP, and the finished match, at 960×540 and 640×360.
## Run with tools/capture-script.sh res://tools/captures/sd02_hud_ghe_hp.gd [output-dir].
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
		print("Saved ", path)


## A rules blast on the seat that is not on turn, as a landed shot would deal it.
func _hit_opponent() -> void:
	var state: Rules = arena.match_state
	state._volley_shooter = state.active
	state._apply_blast(state.fighter(1 - state.active).get_center(), 1.0, Rules.Ammo.NORMAL)
	state.take_events()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await _wait_aim()
	var state: Rules = arena.match_state
	state.wind = 0.6
	await _save("01-dau-tran-du-mau")

	_hit_opponent()
	await _save("02-doi-thu-trung-ngoai-camera")

	state.pass_turn()
	await _wait_aim()
	await _save("03-sang-ghe-bi-trung")

	# Real stats: the seats' max HP come from level and gear, so they can differ.
	arena.fair_mode = false
	arena._restart()
	await _wait_aim()
	state = arena.match_state
	state.max_hp[1] = state.max_hp[0] - 180
	state.health[1] = state.max_hp[1]
	_hit_opponent()
	await _save("04-chi-so-that-hai-mau-toi-da")

	state.health[1 - state.active] = 0
	state.winner = state.active
	state.phase = Rules.Phase.FINISHED
	await _save("05-ket-thuc", [SIZES[0]])
	quit()


func _wait_aim() -> void:
	await physics_frame
	await physics_frame
	for frame in 240:
		if arena.match_state.phase == Rules.Phase.AIM and arena.hud.power_enabled and arena.intro_remaining <= 0.0:
			return
		await physics_frame


func _initialize() -> void:
	call_deferred("_run")
