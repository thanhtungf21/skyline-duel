extends SceneTree

## SD-02 phase 2.4: HUD readability at 960×540 and 640×360. Shoots P1 aiming on a light sky, P2 aiming,
## the camera over a dark part of the field, a shot in flight, and the guide, plus a crop of the top cluster
## and of the dock at each size.
## Run with tools/capture-script.sh res://tools/captures/sd02_hud_co_anh.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
## Top cluster (wind, clock, seat tokens) and dock band at 960×540.
const TOP_CROP := Rect2i(160, 0, 640, 150)
const DOCK_CROP := Rect2i(0, 430, 960, 110)
var out_dir := ""
## Field point that put the dark teal tower behind the wind and the clock on Bến Mây (archived); not yet re-aimed for Đền Đỉnh Gió.
const DARK_POINT := Vector2(720, 700)
var arena: Node


func _save(name: String, sizes := SIZES) -> void:
	for size in sizes:
		root.size = size
		for frame in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		image.save_png(path)
		var factor: float = size.x / 960.0
		for crop_name in ["tren", "dock"]:
			var crop: Rect2i = TOP_CROP if crop_name == "tren" else DOCK_CROP
			var scaled := Rect2i(Vector2i(Vector2(crop.position) * factor), Vector2i(Vector2(crop.size) * factor))
			image.get_region(scaled).save_png("%s/%s-%s-%d.png" % [out_dir, name, crop_name, size.x])
		print("Saved ", path)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await _wait_aim()
	arena.match_state.wind = 1.4
	arena.angle = 48.0
	arena.hud.power_mark = 0.55
	arena._refresh_hud()
	await _save("01-p1-nham-nen-sang")

	# One real shot, frozen half-way, so the clock pauses and the camera leads the bullet.
	arena.charge_source = arena.ChargeSource.KEYBOARD
	arena.power = 0.6
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	for frame in 30:
		await physics_frame
	arena.process_mode = Node.PROCESS_MODE_DISABLED
	await _save("02-dan-bay")
	arena.process_mode = Node.PROCESS_MODE_INHERIT
	await _wait_aim()
	arena.match_state.wind = -0.8
	arena._refresh_hud()
	await _save("03-p2-nham")

	arena._look_at_point(DARK_POINT)
	for frame in 90:
		await physics_frame
	arena.process_mode = Node.PROCESS_MODE_DISABLED
	await _save("04-p2-nen-toi")
	arena.process_mode = Node.PROCESS_MODE_INHERIT

	arena.hud.set_help_open(true)
	arena._refresh_hud()
	await _save("05-huong-dan")
	quit()


func _wait_aim() -> void:
	await physics_frame
	await physics_frame
	for frame in 600:
		if arena.match_state.phase == Rules.Phase.AIM and arena.hud.power_enabled and arena.intro_remaining <= 0.0:
			return
		await physics_frame


func _initialize() -> void:
	call_deferred("_run")
