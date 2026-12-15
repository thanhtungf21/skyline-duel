extends SceneTree

## Capture scenario, gate B (docs/workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau):
## the shot-buff strip of SD-11 HK-2 (docs/design/pow-buff-strip-prompt.md) and the turn clock (seconds
## and Bỏ lượt) as ui/match_hud.gd draws them, in a real match on Cầu Vồng. Buffs are picked through
## the rules, shots are real.
## Writes, at 960×540 and 640×360: buff-01..07 (states below) and dong-ho-01..03 (turn clock: calm,
## last seconds, paused while charging); at 960 also buff-chi-tiet (the strip and the clock cut out at 3×).
## Run with tools/capture-script.sh res://tools/captures/sd11_dai_buff_luot_ban.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Item = Rules.Item

const ZOOM := 3
## Boxes to cut out, in the 960×540 canvas.
const STRIP_BOX := Rect2(150, 425, 220, 60)
const CLOCK_BOX := Rect2(380, 0, 200, 190)

var out_dir := ""
var arena
var cuts := []


func _initialize() -> void:
	call_deferred("_run")


func _open(seat: int) -> void:
	arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.map_id = 2
	arena.fair_mode = false
	for index in 2:
		arena.fighter_loadouts.append(Catalog.starter(index))
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.match_state.wind = 0.0
	arena.match_state.active = seat
	arena.intro_remaining = 0.0
	arena._snap_camera()
	await _steps(2)


func _close() -> void:
	arena.queue_free()
	await process_frame


func _steps(count: int) -> void:
	arena.set_physics_process(true)
	for step in range(count):
		await physics_frame
	arena.set_physics_process(false)


func _pick(buffs: Array) -> void:
	var state = arena.match_state
	for buff in buffs:
		match buff:
			"guard":
				state.use_skill(Rules.Skill.GUARD)
			"rage":
				state.rage[state.active] = Rules.MAX_RAGE
				state.toggle_rage()
			_:
				state.toggle_item(buff)
	await _steps(1)


func _fire(steps: int) -> void:
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.45
	await _steps(6)
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	await _steps(steps)


func _save(name: String, boxes: Array) -> void:
	arena.queue_redraw()
	for frame in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png("%s/%s-%d.png" % [out_dir, name, root.size.x])
	if root.size.x != 960:
		return
	image.convert(Image.FORMAT_RGBA8)
	for box: Rect2 in boxes:
		var cut := image.get_region(Rect2i(box))
		cut.resize(cut.get_width() * ZOOM, cut.get_height() * ZOOM, Image.INTERPOLATE_NEAREST)
		cuts.append(cut)


func _sheet() -> void:
	var width := 0
	var height := 0
	for cut: Image in cuts:
		width = maxi(width, cut.get_width())
		height += cut.get_height() + 6
	var sheet := Image.create(width, height, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("#0d1520"))
	var y := 0
	for cut: Image in cuts:
		sheet.blit_rect(cut, Rect2i(Vector2i.ZERO, cut.get_size()), Vector2i(0, y))
		y += cut.get_height() + 6
	sheet.save_png("%s/buff-chi-tiet.png" % out_dir)


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		cuts.clear()
		# Strip.
		await _open(0)
		await _pick([Item.PLUS_TWO, "guard", "rage"])
		await _save("buff-01-p1-dang-chon", [STRIP_BOX])
		await _fire(2)
		Engine.time_scale = 0.05
		await _save("buff-02-p1-vua-ban-khoa", [STRIP_BOX])
		Engine.time_scale = 1.0
		await _steps(12)
		arena._snap_camera()
		await _save("buff-03-p1-dan-bay-no", [STRIP_BOX])
		await _close()
		await _open(1)
		await _pick([Item.PLUS_TWO, Item.DAMAGE_50, "guard"])
		await _fire(14)
		arena._snap_camera()
		await _save("buff-04-p2-dan-bay-ba-buff", [STRIP_BOX])
		await _close()
		await _open(0)
		await _pick([Item.DAMAGE_50])
		await _fire(14)
		await _save("buff-05-p1-dan-bay-mot-buff", [STRIP_BOX])
		# Run the volley out: the strip leaves once the turn passes.
		var turn: int = arena.match_state.turn
		arena.set_physics_process(true)
		for step in 400:
			await physics_frame
			if arena.match_state.turn != turn:
				break
		arena.set_physics_process(false)
		# Slow the HUD tweens so the 0.18 s leave is caught half way, whatever the frame time here.
		Engine.time_scale = 0.05
		await _save("buff-06-het-luot-dang-roi", [STRIP_BOX])
		Engine.time_scale = 1.0
		await _steps(10)
		await _save("buff-07-luot-moi-trong", [STRIP_BOX])
		await _close()
		# Turn clock.
		await _open(0)
		await _save("dong-ho-01-binh-thuong", [CLOCK_BOX])
		arena.match_state.aim_ticks = 4 * 60
		await _steps(2)
		await _save("dong-ho-02-giay-cuoi", [CLOCK_BOX])
		arena._start_charge(arena.ChargeSource.KEYBOARD)
		arena.power = 0.3
		await _steps(3)
		await _save("dong-ho-03-tam-dung", [CLOCK_BOX])
		await _close()
		if size.x == 960:
			_sheet()
		print("Saved ", size)
	quit()
