extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): current Sấm Sét look on Bến Mây, normal shot and Pow.
## Real flight and impact: in flight, at impact, blast mid-way, blast end and the crater left behind.
## Each frame also saves a 3x crop around the shell or the impact so the tail and blast read clearly.
## Run with tools/capture-script.sh res://tools/captures/sd11_sam_set_hien_trang.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")

const CROP := Vector2i(200, 120)
const ZOOM := 3

var out_dir := ""
var arena


func _initialize() -> void:
	call_deferred("_run")


func _save(name: String, focus: Vector2) -> void:
	root.size = Vector2i(960, 540)
	arena.queue_redraw()
	for frame in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png("%s/%s-960.png" % [out_dir, name])
	var base := Vector2(root.content_scale_size) if root.content_scale_size != Vector2i.ZERO else Vector2(image.get_size())
	var screen: Vector2 = arena.get_global_transform_with_canvas() * focus * (float(image.get_width()) / base.x)
	var origin := Vector2i(clampi(int(screen.x) - CROP.x / 2, 0, image.get_width() - CROP.x),
		clampi(int(screen.y) - CROP.y / 2, 0, image.get_height() - CROP.y))
	var crop := image.get_region(Rect2i(origin, CROP))
	crop.resize(CROP.x * ZOOM, CROP.y * ZOOM, Image.INTERPOLATE_NEAREST)
	crop.save_png("%s/%s-zoom.png" % [out_dir, name])
	print("Saved ", name)


func _open() -> void:
	arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.map_id = 1
	arena.fair_mode = false
	var first := Catalog.starter()
	first.weapon = "weapon_lightning"
	arena.fighter_loadouts.append(first)
	arena.fighter_loadouts.append(Catalog.starter(1))
	root.add_child(arena)
	await process_frame
	arena.match_state.wind = 0.0
	arena.match_state.active = 0
	arena._snap_camera()


func _steps(count: int, until_impact := false) -> void:
	arena.set_physics_process(true)
	for step in range(count):
		await physics_frame
		if until_impact and not arena.blasts.is_empty():
			break
	arena.set_physics_process(false)


func _shell() -> Vector2:
	for flight in arena.match_state.flights:
		return flight.position
	return Vector2.ZERO


func _case(tag: String, use_pow: bool, power := 0.45) -> void:
	await _open()
	if use_pow:
		arena.match_state.rage[0] = Rules.MAX_RAGE
		arena.match_state.rage_armed = true
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = power
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	await _steps(30)
	await _save(tag + "-1-bay", _shell())
	await _steps(400, true)
	var point: Vector2 = arena.blasts[0].point if not arena.blasts.is_empty() else _shell()
	await _save(tag + "-2-cham", point)
	await _steps(4)
	await _save(tag + "-3-no-giua", point)
	await _steps(5)
	await _save(tag + "-4-no-cuoi", point)
	await _steps(90)
	await _save(tag + "-5-ho", point)
	arena.queue_free()
	await process_frame


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	Rig.reduced_motion = false
	await _case("a-thuong", false)
	await _case("b-pow", true)
	await _case("c-ho-thuong", false, float(OS.get_environment("HO_POWER") if OS.get_environment("HO_POWER") != "" else "0.36"))
	await _case("d-ho-pow", true, float(OS.get_environment("HO_POWER") if OS.get_environment("HO_POWER") != "" else "0.36"))
	quit()
