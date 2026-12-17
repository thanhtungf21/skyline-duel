extends SceneTree

## SD-12 playtest 2026-12-15 and 2026-12-17: the aim gauge stays on the shooter. Puts the seat on turn on
## the roof, walks the other seat past it in 4 px steps for both facings, prints where the arc pivot and
## the label land (relative to the feet) and saves frames at a few gaps, then on the steepest slopes of
## the map (960×540 and 640×360, plus a 2× crop around the shooter).
## Run with tools/capture-script.sh res://tools/captures/sd12_goc_sat_nhau.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
var out_dir := ""
var arena: Node
var base_x := 0.0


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
			var crop := image.get_region(Rect2i(Rect2(at + Vector2(-160, -150), Vector2(320, 190))).intersection(
				Rect2i(Vector2i.ZERO, image.get_size())))
			crop.resize(crop.get_width() * 2, crop.get_height() * 2, Image.INTERPOLATE_NEAREST)
			crop.save_png("%s/%s-zoom.png" % [out_dir, name])
		print("Saved ", path)


func _place(gap: float, facing: float) -> void:
	var state: Rules = arena.match_state
	var seat := state.active
	var other := 1 - seat
	state.feet[seat] = Vector2(base_x, state._ground_below(base_x, -INF))
	state.facing[seat] = facing
	var ox := base_x + gap
	state.feet[other] = Vector2(ox, state._ground_below(ox, -INF))
	arena.angle = 45.0


func _scan(facing: float) -> void:
	var state: Rules = arena.match_state
	var seat := state.active
	var line := ""
	for gap in range(-80, 84, 4):
		_place(gap, facing)
		arena.camera_center = arena._clamp_center(arena._camera_target())
		var feet: Vector2 = arena.rigs[seat].visual_feet(arena._feet(seat))
		var layout: Dictionary = arena._aim_gauge_layout(seat, feet, facing, arena.view_rect())
		var pivot: Vector2 = layout.pivot - feet
		var label: Vector2 = layout.label - feet
		line += "%d:%d,%d/%d,%d  " % [gap, pivot.x, pivot.y, label.x, label.y]
	print("facing %d  gap:pivot/label  %s" % [facing, line])


## Seat on turn on the steepest uphill and downhill spots of the map, the other seat far away.
func _slopes() -> void:
	var state: Rules = arena.match_state
	var seat := state.active
	var steepest := {}
	var x := 80.0
	while x < Rules.WIDTH - 80.0:
		var feet := Vector2(x, state._ground_below(x, -INF))
		x += 4.0
		if not is_finite(feet.y):
			continue
		state.feet[seat] = feet
		var tilt: float = state.ground_contact(seat).get_rotation()
		var key := "len" if tilt < 0.0 else "xuong"
		if absf(tilt) > absf(steepest.get(key, Vector2.ZERO).y):
			steepest[key] = Vector2(feet.x, tilt)
	var index := 20
	for key in steepest:
		var spot: Vector2 = steepest[key]
		for facing in [1.0, -1.0]:
			arena.process_mode = Node.PROCESS_MODE_INHERIT
			state.feet[seat] = Vector2(spot.x, state._ground_below(spot.x, -INF))
			state.facing[seat] = facing
			var far := spot.x + 500.0 if spot.x < Rules.WIDTH * 0.5 else spot.x - 500.0
			state.feet[1 - seat] = Vector2(far, state._ground_below(far, -INF))
			arena.angle = 45.0
			arena._release_camera()
			for frame in 60:
				await physics_frame
			state.feet[seat] = Vector2(spot.x, state._ground_below(spot.x, -INF))
			arena._refresh_hud()
			arena.queue_redraw()
			arena.process_mode = Node.PROCESS_MODE_DISABLED
			print("slope %s x %d tilt %.2f facing %d" % [key, spot.x, spot.y, facing])
			await _save("%02d-doc-%s-%s" % [index, key, "phai" if facing > 0 else "trai"])
			index += 1


func _shot(gap: float, facing: float, name: String) -> void:
	arena.process_mode = Node.PROCESS_MODE_INHERIT
	_place(gap, facing)
	arena._release_camera()
	for frame in 60:
		await physics_frame
	arena._refresh_hud()
	arena.queue_redraw()
	arena.process_mode = Node.PROCESS_MODE_DISABLED
	await _save(name)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await _wait_aim()
	arena.match_state.wind = 0.0
	# Level text beside the HP badge, which the arc must clear on steep uphill spots (playtest 2026-12-17).
	arena.seat_levels = PackedInt32Array([12, 12])
	base_x = Rules.WIDTH * 0.5
	print("seat ", arena.match_state.active, " base ", base_x, " tilt ",
		arena.match_state.ground_contact(arena.match_state.active).get_rotation())
	_scan(1.0)
	_scan(-1.0)
	var index := 1
	for facing in [1.0, -1.0]:
		for gap in [-30, -12, 0, 12, 30]:
			await _shot(gap, facing, "%02d-%s-cach%d" % [index, "phai" if facing > 0 else "trai", gap])
			index += 1
	await _slopes()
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
