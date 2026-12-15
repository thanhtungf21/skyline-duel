extends SceneTree

## Capture scenario, gate B (docs/workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau):
## the Rage (Nộ, Pow) aura of SD-11 HK-2 as battle/arena.gd draws it, on Cầu Vồng. The aura shows while
## a seat's Rage bar is full and eases out once the Pow shot spends it; the arena advances it on its own
## physics steps, so this script only fills the bars and fires.
## Writes, at 960×540 and 640×360: pow-01..05 (states below) and pow-zoom (seat 0 cut out at 3×,
## eight moments 80 ms apart, to read the random flashes).
## Run with tools/capture-script.sh res://tools/captures/sd11_hao_quang_pow.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const Catalog = preload("res://equipment/catalog.gd")

const ZOOM := 3
const ZOOM_BOX := Vector2(90, 80)

var out_dir := ""
var arena


func _initialize() -> void:
	call_deferred("_run")


func _open() -> void:
	arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.map_id = 2
	arena.fair_mode = false
	for seat in 2:
		arena.fighter_loadouts.append(Catalog.starter(seat))
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.match_state.wind = 0.0
	arena.match_state.active = 0
	arena.intro_remaining = 0.0
	arena._snap_camera()


func _close() -> void:
	arena.queue_free()
	await process_frame


func _steps(count: int) -> void:
	arena.set_physics_process(true)
	for step in range(count):
		await physics_frame
	arena.set_physics_process(false)


func _frame() -> Image:
	arena.queue_redraw()
	for frame in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _save(name: String) -> void:
	var image: Image = await _frame()
	image.save_png("%s/pow-%s-%d.png" % [out_dir, name, root.size.x])


## Fill seat 0's bar (seat 1 at 60) and let the arena react.
func _fill(steps: int) -> void:
	await _open()
	arena.match_state.rage[0] = Rules.MAX_RAGE
	arena.match_state.rage[1] = 60
	await _steps(steps)


func _zoom() -> void:
	await _fill(12)
	var k: float = root.size.x / 960.0
	var feet: Vector2 = arena.rigs[0].visual_feet(arena._feet(0)) + arena.position
	var box := Vector2i(roundi(ZOOM_BOX.x * k), roundi(ZOOM_BOX.y * k))
	var corner := Vector2i(roundi(feet.x * k) - box.x / 2, roundi((feet.y + 12.0) * k) - box.y)
	var sheet := Image.create(box.x * ZOOM * 4, box.y * ZOOM * 2, false, Image.FORMAT_RGBA8)
	for index in 8:
		await _steps(2)
		var image: Image = await _frame()
		image.convert(Image.FORMAT_RGBA8)
		var cut := image.get_region(Rect2i(corner, box))
		cut.resize(box.x * ZOOM, box.y * ZOOM, Image.INTERPOLATE_NEAREST)
		sheet.blit_rect(cut, Rect2i(Vector2i.ZERO, cut.get_size()),
			Vector2i(index % 4 * box.x * ZOOM, index / 4 * box.y * ZOOM))
	sheet.save_png("%s/pow-zoom-%d.png" % [out_dir, root.size.x])
	await _close()


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		await _fill(12)
		await _save("01-p1-day-no")
		await _close()
		await _fill(2)
		await _save("02-p1-vua-day-no")
		await _close()
		# P2 full while P1 aims: the aura is on the other seat, seen by both.
		await _open()
		arena.match_state.rage[1] = Rules.MAX_RAGE
		arena.match_state.active = 1
		arena._snap_camera()
		await _steps(12)
		await _save("03-p2-day-no-doi-thu-thay")
		await _close()
		# A real Pow shot: arm Nộ, fire, the bar drops to 0 and the aura eases out.
		await _fill(12)
		arena._toggle_rage()
		arena.angle = 45.0
		arena._start_charge(arena.ChargeSource.KEYBOARD)
		arena.power = 0.4
		await _steps(10)
		arena._release_charge(arena.ChargeSource.KEYBOARD)
		await _steps(2)
		arena._snap_camera()
		await _save("04-p1-vua-ban-pow-tat-dan")
		await _steps(10)
		arena._snap_camera()
		await _save("05-p1-sau-pow")
		print("rage after Pow: ", arena.match_state.rage[0], " strength: ", arena.pow_strength[0])
		await _close()
		await _zoom()
		print("Saved ", size)
	quit()
