extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): SD-02 phase 4.2, the "looking away" badge, minimap hint and gold
## frame on Đền Đỉnh Gió: aim, V mid-move, V settled, minimap look, flight, next turn; with and without Reduced Motion.
## Run with tools/capture-script.sh res://tools/captures/sd02_hud_camera_look.gd <output-dir>.

const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
var out_dir := ""


func _save(name: String, size: Vector2i) -> void:
	root.size = size
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s-%d.png" % [out_dir, name, size.x])
	print("Saved ", name)


func _steps(count: int) -> void:
	for i in count:
		await physics_frame


func _scenario(tag: String) -> void:
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fighter_loadouts.assign([{"weapon": "weapon_fruit"}, {"weapon": "weapon_grenade"}])
	root.add_child(arena)
	arena.match_state.wind = 0.0
	await _steps(200)
	await _save(tag + "-01-ngam", Vector2i(640, 360))
	arena._toggle_peek()
	await _steps(8)
	await _save(tag + "-02-v-dang-chay", Vector2i(640, 360))
	await _steps(90)
	await _save(tag + "-03-v-xem-doi-thu", Vector2i(640, 360))
	await _save(tag + "-03-v-xem-doi-thu", Vector2i(960, 540))
	arena._toggle_peek()
	await _steps(90)
	arena._look_at_point(Vector2(1200, 300))
	await _steps(90)
	await _save(tag + "-04-bam-minimap", Vector2i(640, 360))
	await _save(tag + "-04-bam-minimap", Vector2i(960, 540))
	arena._toggle_peek()
	await _steps(90)
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.47
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	await _steps(55)
	await _save(tag + "-05-dan-bay", Vector2i(640, 360))
	for i in 400:
		if arena.match_state.phase != Rules.Phase.FLIGHT:
			break
		await physics_frame
	await _steps(50)
	await _save(tag + "-06-doi-luot", Vector2i(640, 360))
	arena.queue_free()
	await process_frame


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0]
	Rig.reduced_motion = false
	await _scenario("thuong")
	Rig.reduced_motion = true
	await _scenario("giam")
	quit()


func _initialize() -> void:
	call_deferred("_run")
