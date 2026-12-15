extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): sharpness of map art against fighters, weapons and shells.
## Each image map (Đoàn Tàu Mây, Đền Đỉnh Gió) opens a real match at 1080p (the 960×540 canvas stretched to a
## 1920×1080 window), P1 fires a shot, and the frame is saved while the shell flies: the whole screen, then
## 1:1 and 3× crops around P1 with the ground under the feet, and the shell (P2 stands off-screen). Map layers are 1 texel per field
## unit (0.5 per screen pixel here), fighters and weapons 4–5.5 (MB-20), so the crops show the gap side by side.
## Run with tools/capture-script.sh res://tools/captures/sd09_do_net_map.gd [output-dir].
const Maps = preload("res://battle/duel_map.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")

const CROP := Vector2i(320, 220)
const ZOOM := 3

var out_dir := ""
var arena


func _initialize() -> void:
	call_deferred("_run")


func _crop(image: Image, focus: Vector2, name: String) -> void:
	var screen: Vector2 = arena.get_global_transform_with_canvas() * focus * (float(image.get_width()) / 960.0)
	var origin := Vector2i(clampi(int(screen.x) - CROP.x / 2, 0, image.get_width() - CROP.x),
		clampi(int(screen.y) - CROP.y / 2, 0, image.get_height() - CROP.y))
	var crop := image.get_region(Rect2i(origin, CROP))
	crop.save_png("%s/%s-1x.png" % [out_dir, name])
	crop.resize(CROP.x * ZOOM, CROP.y * ZOOM, Image.INTERPOLATE_NEAREST)
	crop.save_png("%s/%s-3x.png" % [out_dir, name])


func _map(tag: String, map_id: int) -> void:
	arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.map_id = map_id
	arena.fair_mode = false
	var first := Catalog.starter()
	first.weapon = "weapon_cannon"
	arena.fighter_loadouts.append(first)
	arena.fighter_loadouts.append(Catalog.starter(1))
	root.add_child(arena)
	await process_frame
	arena.match_state.wind = 0.0
	arena.match_state.active = 0
	arena._snap_camera()
	arena.angle = 50.0
	arena._start_charge(arena.ChargeSource.BUTTON)
	arena.power = 0.30
	arena._release_charge(arena.ChargeSource.BUTTON)
	arena.set_physics_process(true)
	for step in range(22):
		await physics_frame
	arena.set_physics_process(false)
	arena.queue_redraw()
	for frame in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png("%s/%s-1080p.png" % [out_dir, tag])
	var state = arena.match_state
	_crop(image, state.feet[0] + Vector2(0, -30), tag + "-p1")
	var flights: Array = state.flights
	if not flights.is_empty():
		_crop(image, flights[0].position, tag + "-dan")
	print("Saved ", tag)
	arena.queue_free()
	await process_frame


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	DirAccess.make_dir_recursive_absolute(out_dir)
	Rig.reduced_motion = false
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(960, 540)
	root.size = Vector2i(1920, 1080)
	await process_frame
	for entry in [["a-doan-tau", Maps.Id.SKYTRAIN], ["b-den-gio", Maps.Id.WIND_TEMPLE]]:
		await _map(entry[0], entry[1])
	quit()
