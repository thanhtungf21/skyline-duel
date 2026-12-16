extends SceneTree

## SD-07 playtest 2026-12-15: times each phase of a Bay shot on the default arena (headless, no images).
## Fires Bay at 60° with 55% power and prints, in seconds from the release: plane landing, shooter hidden and
## shown again, Bay animation end, turn change, camera settled on the new seat and controls ready.
## Run with godot --headless --path . --script res://tools/captures/sd07_toc_do_bay.gd [-- normal]
## (normal fires a plain shell instead, for the baseline). With tools/capture-script.sh and an output dir it also
## saves the field at 960×540 on landing and 0.15 s and 0.30 s later.
const SHOTS := [0.0, 0.15, 0.30]
const Rules = preload("res://battle/match_rules.gd")
var arena: Node


func _run() -> void:
	arena = load("res://battle/arena.tscn").instantiate()
	root.add_child(arena)
	await _wait_aim()
	var state: Rules = arena.match_state
	state.wind = 0.0
	var shooter := state.active
	var args := OS.get_cmdline_user_args()
	var normal := "normal" in args
	var out_dir := "" if args.is_empty() or args[0] == "normal" or DisplayServer.get_name() == "headless" else args[0]
	root.size = Vector2i(960, 540)
	if not normal:
		arena._use_item(Rules.Item.TELEPORT)
	arena.angle = 60.0
	arena.power = 0.55
	arena.charge_source = arena.ChargeSource.KEYBOARD
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	var marks := {}
	var time := 0.0
	var from: Vector2 = state.feet[shooter]
	for frame in 60 * 12:
		await physics_frame
		time += Rules.STEP
		if not marks.has("landing") and (state.feet[shooter] != from or normal and state.flights.is_empty()):
			marks.landing = time
		if out_dir != "" and marks.has("landing"):
			for shot: float in SHOTS:
				if absf(time - marks.landing - shot) < Rules.STEP * 0.5:
					await RenderingServer.frame_post_draw
					var path := "%s/bay-dap-%03d.png" % [out_dir, roundi(shot * 100.0)]
					root.get_texture().get_image().save_png(path)
					print("Saved ", path)
		if marks.has("landing") and not normal and not marks.has("anim_end") and arena.teleport_visual.is_empty():
			marks.anim_end = time
		if not marks.has("turn") and state.active != shooter:
			marks.turn = time
		if marks.has("turn") and not marks.has("camera"):
			var target: Vector2 = arena._clamp_center(arena._camera_target())
			if arena.camera_hold <= 0.0 and arena.camera_center.distance_to(target) < 4.0:
				marks.camera = time
		if marks.has("turn") and not marks.has("controls") and state.phase == Rules.Phase.AIM \
				and arena.hud.power_enabled and arena.intro_remaining <= 0.0:
			marks.controls = time
			break
	print("%s %s -> %s" % ["Normal" if normal else "Bay", from, state.feet[shooter]])
	for key in ["landing", "anim_end", "turn", "camera", "controls"]:
		print("%-9s %.2f s" % [key, marks.get(key, -1.0)])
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
