extends SceneTree

## SD-12 playtest 2026-12-15: the P1/P2 badges (with the "Lv" text) of two fighters standing close.
## Walks the other seat to a few gaps on both sides for both facings and saves 960×540 and 640×360
## frames plus a 2× crop around the shooter.
## Run with tools/capture-script.sh res://tools/captures/sd12_huy_hieu_sat.gd [output-dir].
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
	arena.seat_levels = PackedInt32Array([12, 12])
	base_x = Rules.WIDTH * 0.5
	print("seat ", arena.match_state.active, " base ", base_x, " tilt ",
		arena.match_state.ground_contact(arena.match_state.active).get_rotation())
	var index := 1
	for facing in [1.0, -1.0]:
		for gap in [-48, -32, -20, -8, 0, 8, 20, 32, 48]:
			await _shot(gap, facing, "%02d-%s-cach%d" % [index, "phai" if facing > 0 else "trai", gap])
			index += 1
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
