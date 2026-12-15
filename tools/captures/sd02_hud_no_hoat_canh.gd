extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): Rage dial motion like DDTank41 DanderBar on Đền Đỉnh Gió:
## rising mid-run, landed, the fill flash, the full beat high and low, Pow spent with the pale arc.
## Run with tools/capture-script.sh res://tools/captures/sd02_hud_no_hoat_canh.gd <output-dir>.

const Hud = preload("res://ui/match_hud.gd")
const Rules = preload("res://battle/match_rules.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
var out_dir := ""


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var arena: Node = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	for frame in 4:
		await physics_frame
	arena.intro_remaining = 0.0
	var hud: Hud = arena.hud
	var state: Rules = arena.match_state
	hud.set_process(false)
	var seat := state.active
	state.rage[seat] = 20
	hud._set_rage_target(20.0, true)
	arena._refresh_hud()
	state.rage[seat] = 60
	arena._refresh_hud()
	hud._advance_rage(Hud.RAGE_TWEEN * 0.35)
	await _save("01-dang-tang")
	hud._advance_rage(Hud.RAGE_TWEEN)
	await _save("02-tang-xong")
	state.rage[seat] = Rules.MAX_RAGE
	arena._refresh_hud()
	hud._advance_rage(Hud.RAGE_TWEEN + Hud.RAGE_FLASH_SECONDS * 0.25)
	await _save("03-vua-day-loe")
	hud._advance_rage(Hud.RAGE_FLASH_SECONDS)
	hud._advance_rage(Hud.RAGE_BEAT_SECONDS * 0.5 - fmod(hud._rage_beat, Hud.RAGE_BEAT_SECONDS))
	await _save("04-day-nhip-sang")
	hud._advance_rage(Hud.RAGE_BEAT_SECONDS * 0.5)
	await _save("05-day-nhip-diu")
	state.use_rage()
	arena._refresh_hud()
	hud._advance_rage(Hud.RAGE_TWEEN * 0.35)
	await _save("06-ban-pow-rut")
	quit(0)


func _save(name: String) -> void:
	for size in SIZES:
		root.size = size
		for frame in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)
