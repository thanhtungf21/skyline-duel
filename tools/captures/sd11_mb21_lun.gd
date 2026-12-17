extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): SD-11 MB-21, how deep the grounded body sinks
## (AvatarRig.GROUND_SINK) on both current maps. P1 holds Lu Gạch, so the Pilot kneels in the throw wind-up; P2 holds
## Pháo and lies.
## P1 kneels only while charging, so each frame is taken mid-charge. Both stand side by side on the flattest
## and on the steepest walkable spot of each map.
## Saves the frame at 640 and 960 plus a 4× close-up of each fighter's feet at 960.
## Run with tools/capture-script.sh res://tools/captures/sd11_mb21_lun.gd <output-dir>.

const AvatarRig = preload("res://equipment/avatar_rig.gd")
const Catalog = preload("res://equipment/catalog.gd")
const MAPS := {"den-dinh-gio": "res://battle/wind_temple.tscn", "tau-may": "res://battle/skytrain.tscn"}
const GAP := 70.0
const CROP := Vector2i(100, 70)
const ZOOM := 4
var out_dir := ""


func _init() -> void:
	_run.call_deferred()


func _steps(count: int) -> void:
	for i in count:
		await physics_frame


func _frame(size: Vector2i) -> Image:
	root.size = size
	for i in 2:
		await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _place(state, seat: int, x: float) -> float:
	state.feet[seat] = Vector2(x, -200.0)
	state.fallen[seat] = false
	state._settle(seat)
	if state.fallen[seat]:
		return INF
	return rad_to_deg(state.ground_contact(seat).get_rotation())


## The flattest and the steepest x (of steady slope) where both fighters stand GAP apart on ground of the same tilt sign.
func _spots(state) -> Dictionary:
	var flat := {"x": 0.0, "tilt": INF}
	var steep := {"x": 0.0, "tilt": 0.0}
	for x in range(60, int(state.WIDTH - GAP - 60), 6):
		var a := _place(state, 0, x)
		var b := _place(state, 1, x + GAP)
		if is_inf(a) or is_inf(b) or absf(state.feet[0].y - state.feet[1].y) > 60.0:
			continue
		var worst := maxf(absf(a), absf(b))
		if worst < absf(flat.tilt):
			flat = {"x": float(x), "tilt": worst}
		# A steep spot must stay steep 16 units either side, so neither fighter hangs over an edge.
		var around := [_place(state, 0, x - 16), _place(state, 0, x + 16), _place(state, 1, x + GAP - 16),
			_place(state, 1, x + GAP + 16)]
		var steady := around.all(func(t): return not is_inf(t) and signf(t) == signf(a) and absf(t) > 8.0)
		_place(state, 0, x)
		_place(state, 1, x + GAP)
		if steady and signf(a) == signf(b) and minf(absf(a), absf(b)) > absf(steep.tilt) and worst < 40.0:
			steep = {"x": float(x), "tilt": minf(absf(a), absf(b))}
	return {"bang": flat, "doc": steep}


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	print("GROUND_SINK = ", AvatarRig.GROUND_SINK)
	for map_name in MAPS:
		var p1: Dictionary = Catalog.starter()
		p1.weapon = "weapon_brick"
		var arena = load(MAPS[map_name]).instantiate()
		arena.fighter_loadouts.assign([p1, Catalog.starter(1)])
		root.add_child(arena)
		await _steps(240)
		var state = arena.match_state
		while state.active != 0:
			arena._pass_turn()
			await _steps(200)
		var spots := _spots(state)
		for spot_name in spots:
			if spots[spot_name].tilt == 0.0 and spot_name == "doc":
				continue
			var x: float = spots[spot_name].x
			var tilts := [_place(state, 0, x), _place(state, 1, x + GAP)]
			arena.camera_hold = 0.0
			arena.camera_manual = true
			arena.camera_manual_center = (state.feet[0] + state.feet[1]) / 2.0 + Vector2(0, -40)
			arena._refresh_hud()
			await _steps(90)
			var tag := "%s-%s" % [map_name, spot_name]
			for size in [Vector2i(640, 360), Vector2i(960, 540)]:
				root.size = size
				await _steps(30)
				# P1 kneels only in the throw's wind-up, which runs while the power is charging. A short charge
				# per frame, cancelled after, keeps the power from running back to 0 and ending the turn.
				arena._start_charge(arena.ChargeSource.KEYBOARD)
				await _steps(24)
				var image: Image = await _frame(size)
				arena.charge_source = arena.ChargeSource.NONE
				arena.power = 0.0
				image.save_png("%s/%s-%d.png" % [out_dir, tag, size.x])
				if size.x != 960:
					continue
				for seat in 2:
					var feet: Vector2 = arena.rigs[seat].visual_feet(arena._feet(seat))
					var at := Vector2i(arena.get_global_transform_with_canvas() * feet)
					var box := Rect2i(at - Vector2i(CROP.x / 2, CROP.y - 18), CROP).intersection(
						Rect2i(Vector2i.ZERO, image.get_size()))
					if box.size.x < 8 or box.size.y < 8:
						print("%s P%d off screen at %s" % [tag, seat + 1, at])
						continue
					var close := image.get_region(box)
					close.resize(box.size.x * ZOOM, box.size.y * ZOOM, Image.INTERPOLATE_NEAREST)
					close.save_png("%s/%s-p%d-x4.png" % [out_dir, tag, seat + 1])
			print("%s x=%.0f P1 tilt %.1f° P2 tilt %.1f°" % [tag, x, tilts[0], tilts[1]])
		arena.queue_free()
		await _steps(5)
	quit()
