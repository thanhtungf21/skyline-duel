extends SceneTree

## SD-02 2026-12-18 (MB-23 Q4): HP bar and "P1 Lv12" tag under the feet, like DDTank41. On the Wind
## Temple the other seat walks to a few gaps on both sides for both facings (stacking), then the shooter
## stands alone on the steepest slope both ways (aim gauge against its own badge) and on the lowest floor
## (badge against the dock). On the Skytrain both
## seats stand at the start spots. Saves 960×540 and 640×360 frames plus a 2× crop around the shooter.
## Run with tools/capture-script.sh res://tools/captures/sd02_mau_duoi_chan.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
var out_dir := ""
var arena: Node


func _save(name: String) -> void:
	for size in SIZES:
		root.size = size
		for frame in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		image.save_png(path)
		if size.x == 960:
			var seat: int = arena.match_state.active
			var at: Vector2 = arena._feet(seat) - arena.view_rect().position
			var crop := image.get_region(Rect2i(Rect2(at + Vector2(-160, -110), Vector2(320, 190))).intersection(
				Rect2i(Vector2i.ZERO, image.get_size())))
			crop.resize(crop.get_width() * 2, crop.get_height() * 2, Image.INTERPOLATE_NEAREST)
			crop.save_png("%s/%s-zoom.png" % [out_dir, name])
		print("Saved ", path)


func _place(x: float, other_x: float, facing: float) -> void:
	var state: Rules = arena.match_state
	var seat := state.active
	state.feet[seat] = Vector2(x, state._ground_below(x, -INF))
	state.facing[seat] = facing
	state.feet[1 - seat] = Vector2(other_x, state._ground_below(other_x, -INF))
	arena.angle = 45.0


func _shot(x: float, other_x: float, facing: float, name: String) -> void:
	arena.process_mode = Node.PROCESS_MODE_INHERIT
	_place(x, other_x, facing)
	arena._release_camera()
	for frame in 60:
		await physics_frame
	arena._refresh_hud()
	arena.queue_redraw()
	arena.process_mode = Node.PROCESS_MODE_DISABLED
	await _save(name)


func _open(scene: String) -> void:
	if arena != null:
		arena.queue_free()
		await process_frame
	arena = load(scene).instantiate()
	root.add_child(arena)
	await _wait_aim()
	arena.match_state.wind = 0.0
	arena.seat_levels = PackedInt32Array([12, 12])


func _steepest_x() -> float:
	var state: Rules = arena.match_state
	var best := Rules.WIDTH * 0.5
	var steepest := 0.0
	var x := 80.0
	while x < Rules.WIDTH - 80.0:
		var y := state._ground_below(x, -INF)
		if is_finite(y):
			state.feet[state.active] = Vector2(x, y)
			var tilt := absf(state.ground_contact(state.active).get_rotation())
			if tilt > steepest:
				steepest = tilt
				best = x
		x += 6.0
	print("steepest slope %.1f° at x %d" % [rad_to_deg(steepest), best])
	return best


## Floor spot nearest the bottom of the map, where the badge comes closest to the dock.
func _lowest_x() -> float:
	var state: Rules = arena.match_state
	var best := Rules.WIDTH * 0.5
	var lowest := -INF
	var x := 40.0
	while x < Rules.WIDTH - 40.0:
		var y := state._ground_below(x, -INF)
		if is_finite(y) and y > lowest:
			lowest = y
			best = x
		x += 6.0
	print("lowest floor y %d at x %d" % [lowest, best])
	return best


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	await _open("res://battle/wind_temple.tscn")
	var base_x := Rules.WIDTH * 0.5
	var index := 1
	for facing in [1.0, -1.0]:
		for gap in [-48, -20, 0, 20, 48]:
			await _shot(base_x, base_x + gap, facing, "%02d-den-%s-cach%d" % [index, "phai" if facing > 0 else "trai", gap])
			index += 1
	var slope_x := _steepest_x()
	var far_x := slope_x + 400.0 if slope_x < Rules.WIDTH * 0.5 else slope_x - 400.0
	for facing in [1.0, -1.0]:
		await _shot(slope_x, far_x, facing, "%02d-den-doc-%s" % [index, "phai" if facing > 0 else "trai"])
		index += 1
	var low_x := _lowest_x()
	await _shot(low_x, 362.0, -1.0, "%02d-den-san-thap-nhat" % index)
	index += 1
	await _open("res://battle/skytrain.tscn")
	var state: Rules = arena.match_state
	var seat := state.active
	await _shot(state.feet[seat].x, state.feet[1 - seat].x, state.facing[seat], "%02d-tau-mo-man" % index)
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
