extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): Sấm Sét v2 acceptance (SD-11) and the 0.8 deep holes (SD-12 GM-16).
## 1. Real shots on Bến Mây, normal and Pow: in flight, impact, blast mid-way, blast end, crater, crater after
##    the next volley, at 960×540 and 640×360, each with a 3× crop around the shell or the impact.
## 2. One Sấm Sét blast on the ground of every other map, P2 standing beside the hole, 3× crop: checks the
##    hole shape of each art layer (Rainbow shader, image maps, Rect2 maps) against the burnt rim.
## Run with tools/capture-script.sh res://tools/captures/sd11_sam_set_v2.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")

const CROP := Vector2i(220, 130)
const ZOOM := 3

var out_dir := ""
var arena


func _initialize() -> void:
	call_deferred("_run")


func _save(name: String, focus: Vector2, sizes := [Vector2i(960, 540), Vector2i(640, 360)]) -> void:
	for size: Vector2i in sizes:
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


func _open(map_id: int) -> void:
	arena = load("res://battle/skyport.tscn").instantiate()
	arena.map_id = map_id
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


func _close() -> void:
	arena.queue_free()
	await process_frame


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


func _shot(tag: String, use_pow: bool) -> void:
	await _open(Maps.Id.SKYPORT)
	if use_pow:
		arena.match_state.rage[0] = Rules.MAX_RAGE
		arena.match_state.rage_armed = true
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.BUTTON)
	arena.power = 0.36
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
	# Staging only: stands in for the next player's volley, which fades the soot and the embers.
	arena.lightning_volley += 1
	await _save(tag + "-6-sau-1-luot", point)
	await _close()


func _surface(state, x: float, from_y: float) -> float:
	for y in range(int(from_y), int(from_y) + 400):
		for shape in state.terrain:
			if shape is Rect2 and shape.has_point(Vector2(x, y)):
				return float(y)
	return from_y


## One Sấm Sét blast on the ground beside P2 of `map_id`, then P2 moved next to the hole.
func _map_hole(tag: String, map_id: int) -> void:
	await _open(map_id)
	var state = arena.match_state
	var feet: Vector2 = state.feet[1]
	var x := feet.x - 60.0
	var point := Vector2(x, _surface(state, x, feet.y - 80.0))
	state._volley_shooter = 0
	state._apply_blast(point, 1.0, Rules.Ammo.NORMAL)
	arena._consume_events()
	state.feet[1] = Vector2(point.x + 24.0 + 20.0, point.y - 60.0)
	state._settle(1)
	state.active = 1
	arena._snap_camera()
	await _steps(60)
	await _save(tag, point, [Vector2i(960, 540)])
	await _close()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	DirAccess.make_dir_recursive_absolute(out_dir)
	Rig.reduced_motion = false
	await _shot("a-thuong", false)
	await _shot("b-pow", true)
	for entry in [["c-ho-ben-may", Maps.Id.SKYPORT], ["d-ho-cau-vong", Maps.Id.RAINBOW],
			["e-ho-doan-tau", Maps.Id.SKYTRAIN], ["f-ho-den-gio", Maps.Id.WIND_TEMPLE], ["g-ho-mai-nha", Maps.Id.ROOFTOP]]:
		await _map_hole(entry[0], entry[1])
	quit()
