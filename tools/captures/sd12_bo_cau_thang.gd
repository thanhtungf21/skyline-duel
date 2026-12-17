extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): SD-12 GM-17, how the body sits while crawling on the
## Đền Đỉnh Gió stairs (steps 8 wide, 7 tall). P1 crawls down the stairs and back up, once per option:
##   1  current rule: least-squares tilt over ±16 units, like DDTank41 calcObjectAngle(16);
##   2  level on the steps: tilt 0, the body rests on the highest step under it, the rise eased;
##   3  narrow probe: the same fit over ±6 units.
## Options 2 and 3 only replace the cached ground contact (MatchRules._contacts) before each frame is
## drawn; walking, stamina and the terrain stay the real ones. Frames go to <out>/<option>/NNN.png.
## Run with tools/capture-script.sh res://tools/captures/sd12_bo_cau_thang.gd <output-dir>.

const Rules = preload("res://battle/match_rules.gd")
const TOP_X := 300.0
const BOTTOM_X := 462.0
const NARROW_REACH := 6
## Option 2 eases a step's 7-unit rise over about 70 ms.
const LEVEL_EASE := 100.0
const HALF_BODY := 13
## World rectangle around the stairs that each frame keeps.
const VIEW := Rect2(270, 420, 220, 220)
const FRAME_EVERY := 2
var out_dir := ""
var level_y := INF


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(960, 540)
	for option in [1, 2, 3]:
		await _pass(option)
	quit()


func _pass(option: int) -> void:
	DirAccess.make_dir_recursive_absolute("%s/%d" % [out_dir, option])
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	for i in 200:
		await physics_frame
	var state = arena.match_state
	while state.active != 0:
		arena._pass_turn()
		for i in 200:
			await physics_frame
	state.feet[1] = Vector2(1300, -200)
	state._settle(1)
	state.feet[0] = Vector2(TOP_X, -200)
	state._settle(0)
	arena.camera_hold = 0.0
	arena.camera_manual = true
	arena.camera_manual_center = VIEW.get_center()
	level_y = INF
	# Hide the HUD layer so the "looking elsewhere" banner does not cover the stairs.
	arena.hud.visible = false
	for i in 60:
		await process_frame
	var frame := 0
	var tick := 0
	for leg in [1, -1]:
		while (state.feet[0].x < BOTTOM_X) if leg == 1 else (state.feet[0].x > TOP_X):
			await physics_frame
			state.walked = 0.0
			state.aim_ticks = 600
			arena._walk(leg)
			arena.camera_hold = 0.0
			arena.camera_manual = true
			arena.camera_manual_center = VIEW.get_center()
			await process_frame
			_override(state, option)
			tick += 1
			if tick % FRAME_EVERY == 0:
				await RenderingServer.frame_post_draw
				var image := root.get_texture().get_image()
				var canvas: Transform2D = arena.get_global_transform_with_canvas()
				var box := Rect2i(Rect2(canvas * VIEW.position, VIEW.size * canvas.get_scale()))
				image.get_region(box).save_png("%s/%d/%03d.png" % [out_dir, option, frame])
				if frame % 40 == 0:
					print("option %d frame %d feet %s tilt %.1f" % [option, frame, state.feet[0],
						rad_to_deg(state.ground_contact(0).get_rotation())])
				frame += 1
	print("option %d: %d frames" % [option, frame])
	arena.queue_free()
	for i in 5:
		await process_frame


func _override(state, option: int) -> void:
	var feet: Vector2 = state.feet[0]
	var contact: Transform2D
	match option:
		1:
			return
		2:
			contact = _level(state, feet)
		3:
			contact = _fit(state, feet, NARROW_REACH)
	state._contact_feet[0] = feet
	state._contacts[0] = contact


func _level(state, feet: Vector2) -> Transform2D:
	var top := feet.y
	var shapes: Array[Rect2] = []
	shapes.assign(state.terrain)
	for dx in range(-HALF_BODY, HALF_BODY + 1):
		var surface: float = state._contact_surface(feet.x + dx, feet.y - 20.0, feet.y + 20.0, shapes)
		if is_finite(surface):
			top = minf(top, surface)
	level_y = top if is_inf(level_y) else move_toward(level_y, top, LEVEL_EASE * Rules.STEP)
	return Transform2D(0.0, Vector2(feet.x, level_y))


## MatchRules._sample_contact with a chosen reach.
func _fit(state, position: Vector2, reach: int) -> Transform2D:
	var flat := Transform2D(0.0, position)
	var nearby: Array[Rect2] = []
	var width: float = maxf(reach, Rules.FIGHTER_SIZE.x)
	for shape: Rect2 in state.terrain:
		if (shape.end.x > position.x - width and shape.position.x <= position.x + width
				and shape.position.y <= position.y + Rules.FIGHTER_SIZE.y
				and shape.end.y > position.y - Rules.FIGHTER_SIZE.y):
			nearby.append(shape)
	var reference: float = state._contact_surface(position.x, position.y, position.y + Rules.FIGHTER_SIZE.y, nearby)
	if not is_finite(reference):
		reference = position.y
	var points: Array[Vector2] = []
	for offset in range(-reach + 1, reach, Rules.CONTACT_PROBE_STEP):
		var x := position.x + offset
		var surface: float = state._contact_surface(x, reference - Rules.CONTACT_SEARCH,
			reference + Rules.CONTACT_SEARCH, nearby)
		if is_finite(surface):
			points.append(Vector2(x, surface))
	if points.size() < 2:
		return flat
	var mean := Vector2.ZERO
	for point in points:
		mean += point
	mean /= points.size()
	var spread := 0.0
	var covariance := 0.0
	for point in points:
		spread += (point.x - mean.x) * (point.x - mean.x)
		covariance += (point.x - mean.x) * (point.y - mean.y)
	if is_zero_approx(spread) or is_zero_approx(covariance):
		return flat
	var slope := covariance / spread
	var rotation := atan(slope)
	var half_width: float = Rules.FIGHTER_SIZE.x * 0.5 * cos(rotation)
	var ceiling := position.y - half_width * absf(slope) - 1.0
	var y := INF
	for shape in nearby:
		if shape.position.y < ceiling:
			continue
		var low := maxf(-half_width, shape.position.x - position.x)
		var high := minf(half_width, shape.end.x - position.x)
		if low < high:
			y = minf(y, shape.position.y - maxf(low * slope, high * slope))
	if not is_finite(y):
		return flat
	return Transform2D(rotation, Vector2(position.x, y))
