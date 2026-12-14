extends SceneTree

## Crater size against a fighter: Sấm Sét v1 (shipped art) and v2 (gate B draft), normal and Pow, on Bến Mây.
## After the blast, P2 is placed on the ground just right of the hole. Saves a 3× crop and the crop centre.
## Run: tools/capture-script.sh res://captures/2026-12-14/sam-set-pow-b/ho_vs_nhan_vat.gd captures/2026-12-14/sam-set-pow-b/ho-nhan-vat
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Draft = preload("res://captures/2026-12-14/sam-set-pow-b/arena_draft.gd")

const CROP := Vector2i(220, 130)
const ZOOM := 3

var out_dir := ""
var arena
var notes := {}


func _initialize() -> void:
	call_deferred("_run")


func _save(name: String, focus: Vector2) -> void:
	root.size = Vector2i(960, 540)
	arena.queue_redraw()
	for frame in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var base := Vector2(root.content_scale_size) if root.content_scale_size != Vector2i.ZERO else Vector2(image.get_size())
	var factor := float(image.get_width()) / base.x
	var screen: Vector2 = arena.get_global_transform_with_canvas() * focus * factor
	var origin := Vector2i(clampi(int(screen.x) - CROP.x / 2, 0, image.get_width() - CROP.x),
		clampi(int(screen.y) - CROP.y / 2, 0, image.get_height() - CROP.y))
	var crop := image.get_region(Rect2i(origin, CROP))
	crop.resize(CROP.x * ZOOM, CROP.y * ZOOM, Image.INTERPOLATE_NEAREST)
	crop.save_png("%s/%s.png" % [out_dir, name])
	notes[name] = {"center": [(screen.x - origin.x) * ZOOM, (screen.y - origin.y) * ZOOM], "px": factor * ZOOM}


func _case(tag: String, draft: bool, use_pow: bool) -> void:
	arena = load("res://battle/skyport.tscn").instantiate()
	if draft:
		arena.set_script(Draft)
	arena.map_id = 1
	arena.fair_mode = false
	var first := Catalog.starter()
	first.weapon = "weapon_lightning"
	arena.fighter_loadouts.append(first)
	arena.fighter_loadouts.append(Catalog.starter(1))
	root.add_child(arena)
	await process_frame
	var state = arena.match_state
	state.wind = 0.0
	state.active = 0
	arena._snap_camera()
	if use_pow:
		state.rage[0] = Rules.MAX_RAGE
		state.rage_armed = true
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.BUTTON)
	arena.power = 0.36
	arena._release_charge(arena.ChargeSource.BUTTON)
	arena.set_physics_process(true)
	var points: Array[Vector2] = []
	for step in range(500):
		await physics_frame
		if state.phase != Rules.Phase.FLIGHT and step > 10:
			break
	for crater in state.craters:
		points.append(Vector2(crater.x, crater.y))
	# Let blasts and soot settle like the "crater" frame.
	for step in range(90):
		await physics_frame
	arena.set_physics_process(false)
	var focus: Vector2 = points[0] if points.size() == 1 else points[points.size() - 1]
	var radius: float = state.craters[-1].z
	# Stand P2 on the surface right of the last hole.
	var feet := Vector2(focus.x + radius + 20.0, focus.y - 60.0)
	state.feet[1] = feet
	state._settle(1)
	await _save(tag, focus)
	notes[tag]["radius"] = radius
	notes[tag]["craters"] = points.map(func(p: Vector2) -> Array: return [p.x - focus.x, p.y - focus.y])
	notes[tag]["feet"] = [state.feet[1].x - focus.x, state.feet[1].y - focus.y]
	notes[tag]["hitbox"] = [state.fighter(1).size.x, state.fighter(1).size.y]
	arena.queue_free()
	await process_frame


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	Rig.reduced_motion = false
	await _case("v1-thuong", false, false)
	await _case("v2-thuong", true, false)
	await _case("v1-pow", false, true)
	await _case("v2-pow", true, true)
	var file := FileAccess.open(out_dir + "/notes.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(notes, "  "))
	file.close()
	quit()
