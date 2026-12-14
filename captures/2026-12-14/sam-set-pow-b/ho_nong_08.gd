extends SceneTree

## Draft: shallower crater (depth = radius × 0.8) against a fighter, Sấm Sét normal and Pow, on Bến Mây.
## Game code is untouched: after the shot the script restores the terrain and re-cuts every hole as a half
## ellipse with the same 4 px columns as MatchRules._cut_platform, then redraws the map.
## Run: tools/capture-script.sh res://captures/2026-12-14/sam-set-pow-b/ho_nong_08.gd captures/2026-12-14/sam-set-pow-b/ho-nong-08
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Maps = preload("res://battle/duel_map.gd")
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


## Same column cut as MatchRules._cut_platform for a circle, with the height scaled by ratio.
func _cut_ellipse(state, point: Vector2, radius: float, ratio: float) -> void:
	var updated: Array = []
	var floor_shape := Maps.floor_bounds(state.map_id)
	for shape: Rect2 in state.terrain:
		if shape in state._indestructible or (shape == floor_shape and not state._floor_breakable()) \
				or point.distance_to(point.clamp(shape.position, shape.end)) >= radius:
			updated.append(shape)
			continue
		var left := maxf(shape.position.x, floorf((point.x - radius) / 4.0) * 4.0)
		var right := minf(shape.end.x, ceilf((point.x + radius) / 4.0) * 4.0)
		if left > shape.position.x:
			updated.append(Rect2(shape.position, Vector2(left - shape.position.x, shape.size.y)))
		if right < shape.end.x:
			updated.append(Rect2(Vector2(right, shape.position.y), Vector2(shape.end.x - right, shape.size.y)))
		while left < right:
			var width := minf(4.0, right - left)
			var dx := left + width / 2.0 - point.x
			var height := sqrt(maxf(0.0, radius * radius - dx * dx)) * ratio
			var top := clampf(point.y - height, shape.position.y, shape.end.y)
			var base := clampf(point.y + height, shape.position.y, shape.end.y)
			if height <= 0.0:
				updated.append(Rect2(Vector2(left, shape.position.y), Vector2(width, shape.size.y)))
			else:
				if top > shape.position.y:
					updated.append(Rect2(Vector2(left, shape.position.y), Vector2(width, top - shape.position.y)))
				if base < shape.end.y:
					updated.append(Rect2(Vector2(left, base), Vector2(width, shape.end.y - base)))
			left += width
	state.terrain = updated


func _case(tag: String, draft: bool, use_pow: bool, ratio: float) -> void:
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
	if draft:
		arena.draft_depth_ratio = ratio
	var before: Array = state.terrain.duplicate()
	if use_pow:
		state.rage[0] = Rules.MAX_RAGE
		state.rage_armed = true
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.BUTTON)
	arena.power = 0.36
	arena._release_charge(arena.ChargeSource.BUTTON)
	arena.set_physics_process(true)
	for step in range(500):
		await physics_frame
		if state.phase != Rules.Phase.FLIGHT and step > 10:
			break
	if ratio < 1.0:
		state.terrain = before
		for crater: Vector4 in state.craters:
			_cut_ellipse(state, Vector2(crater.x, crater.y), crater.z, ratio)
		arena._redraw_map()
	for step in range(90):
		await physics_frame
	arena.set_physics_process(false)
	var last: Vector4 = state.craters[-1]
	var focus := Vector2(last.x, last.y)
	state.feet[1] = Vector2(focus.x + last.z + 20.0, focus.y - 60.0)
	state._settle(1)
	await _save(tag, focus)
	notes[tag]["radius"] = last.z
	notes[tag]["depth"] = last.z * ratio
	notes[tag]["feet"] = [state.feet[1].x - focus.x, state.feet[1].y - focus.y]
	notes[tag]["hitbox"] = [state.fighter(1).size.x, state.fighter(1).size.y]
	arena.queue_free()
	await process_frame


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	Rig.reduced_motion = false
	for kind in [["thuong", false], ["pow", true]]:
		await _case("v2-tron-" + kind[0], true, kind[1], 1.0)
		await _case("v2-nong-" + kind[0], true, kind[1], 0.8)
		await _case("v1-nong-" + kind[0], false, kind[1], 0.8)
	var file := FileAccess.open(out_dir + "/notes.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(notes, "  "))
	file.close()
	quit()
