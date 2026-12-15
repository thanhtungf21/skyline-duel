extends SceneTree

## SD-02: the match dock in DDTank41 silver steel and grey-blue glass, bright HP and stamina strips with
## their numbers inside, at 1600×900 (default window), 960×540 and 640×360, plus a crop of the dock.
## Run with tools/capture-script.sh res://tools/captures/sd02_hud_sang.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const SIZES := [Vector2i(1600, 900), Vector2i(960, 540), Vector2i(640, 360)]
const DOCK_CROP := Rect2i(0, 430, 960, 110)
var out_dir := ""
var arena: Node


func _save(name: String) -> void:
	for size in SIZES:
		root.size = size
		for frame in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		image.save_png("%s/%s-%d.png" % [out_dir, name, size.x])
		var factor: float = size.x / 960.0
		var crop := Rect2i(Vector2i(Vector2(DOCK_CROP.position) * factor), Vector2i(Vector2(DOCK_CROP.size) * factor))
		image.get_region(crop).save_png("%s/%s-dock-%d.png" % [out_dir, name, size.x])
		print("Saved ", name, " ", size.x)


## Sets the seat on turn's HP, stamina and Rage and freezes the arena charging at `power`.
func _pose(health: int, stamina: int, power: float, previous: float) -> void:
	arena.process_mode = Node.PROCESS_MODE_INHERIT
	var state: Rules = arena.match_state
	state.health[state.active] = health
	state.stamina[state.active] = stamina
	arena.charge_source = arena.ChargeSource.KEYBOARD if power > 0.0 else arena.ChargeSource.NONE
	arena.power = power
	arena.hud.last_power = previous
	arena._refresh_hud()
	for bar: ProgressBar in arena.hud.dock_bars:
		bar.set_meta("trail", bar.ratio)
		bar.queue_redraw()
	arena.process_mode = Node.PROCESS_MODE_DISABLED


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await physics_frame
	for frame in 240:
		if arena.match_state.phase == Rules.Phase.AIM and arena.hud.power_enabled and arena.intro_remaining <= 0.0:
			break
		await physics_frame
	var state: Rules = arena.match_state
	_pose(state.max_hp[state.active], state.stamina_cap(state.active), 0.0, -1.0)
	await _save("01-dau-tran-day")
	_pose(roundi(state.max_hp[state.active] * 0.42), roundi(state.stamina_cap(state.active) * 0.55), 0.62, 0.48)
	await _save("02-dang-tich-mat-mau")
	_pose(roundi(state.max_hp[state.active] * 0.12), roundi(state.stamina_cap(state.active) * 0.1), 0.0, 0.7)
	await _save("03-sap-het-mau")
	quit()


func _initialize() -> void:
	call_deferred("_run")
