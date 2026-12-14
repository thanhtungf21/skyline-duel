extends SceneTree

## Gate B draft: real Sấm Sét shots on Bến Mây with the concept v2 art (arena_draft.gd), rules unchanged.
## Frames: in flight, impact, blast mid-way, blast end, crater, crater one turn later; at 960×540 and 640×360,
## each with a 3× crop around the shell or impact.
## Run: tools/capture-script.sh res://captures/2026-12-14/sam-set-pow-b/ingame_b.gd captures/2026-12-14/sam-set-pow-b/ingame
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Draft = preload("res://captures/2026-12-14/sam-set-pow-b/arena_draft.gd")

const CROP := Vector2i(200, 120)
const ZOOM := 3

var out_dir := ""
var arena


func _initialize() -> void:
	call_deferred("_run")


func _save(name: String, focus: Vector2) -> void:
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		arena.queue_redraw()
		for frame in range(3):
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		image.save_png("%s/%s-%d.png" % [out_dir, name, size.x])
		if size.x != 960:
			continue
		var base := Vector2(root.content_scale_size) if root.content_scale_size != Vector2i.ZERO else Vector2(image.get_size())
		var screen: Vector2 = arena.get_global_transform_with_canvas() * focus * (float(image.get_width()) / base.x)
		var origin := Vector2i(clampi(int(screen.x) - CROP.x / 2, 0, image.get_width() - CROP.x),
			clampi(int(screen.y) - CROP.y / 2, 0, image.get_height() - CROP.y))
		var crop := image.get_region(Rect2i(origin, CROP))
		crop.resize(CROP.x * ZOOM, CROP.y * ZOOM, Image.INTERPOLATE_NEAREST)
		crop.save_png("%s/%s-zoom.png" % [out_dir, name])
	print("Saved ", name)


func _open() -> void:
	arena = load("res://battle/skyport.tscn").instantiate()
	arena.set_script(Draft)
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
		if until_impact and arena.blasts.any(func(b: Dictionary) -> bool: return b.get("id", "") == "lightning"):
			break
	arena.set_physics_process(false)


func _shell() -> Vector2:
	var flights: Array = arena.match_state.flights
	return flights[flights.size() >> 1].position if not flights.is_empty() else Vector2.ZERO


func _case(tag: String, use_pow: bool, power: float) -> void:
	await _open()
	if use_pow:
		arena.match_state.rage[0] = Rules.MAX_RAGE
		arena.match_state.rage_armed = true
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.BUTTON)
	arena.power = power
	arena._release_charge(arena.ChargeSource.BUTTON)
	await _steps(30)
	await _save(tag + "-1-bay", _shell())
	await _steps(400, true)
	var point: Vector2 = arena.blasts[-1].point if not arena.blasts.is_empty() else _shell()
	await _save(tag + "-2-cham", point)
	await _steps(4)
	await _save(tag + "-3-no-giua", point)
	await _steps(8)
	await _save(tag + "-4-no-cuoi", point)
	await _steps(90)
	await _save(tag + "-5-ho", point)
	arena.draft_next_turn()
	await _save(tag + "-6-sau-1-luot", point)
	arena.queue_free()
	await process_frame


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	DirAccess.make_dir_recursive_absolute(out_dir)
	Rig.reduced_motion = false
	var ground := float(OS.get_environment("HO_POWER")) if OS.get_environment("HO_POWER") != "" else 0.36
	await _case("a-thuong", false, ground)
	await _case("b-pow", true, ground)
	quit()
