extends SceneTree
## Real Bến Mây match, both seats on Sấm Sét: charge, normal shot (launch, flight, impact),
## then Pow (rage armed) the same way. Frozen with time_scale 0 to save both sizes of one moment.
const Rules = preload("res://battle/match_rules.gd")
const OUT := "/home/f1/Documents/dev/skyline-duel/captures/2026-12-04/vu-khi-gunny41/out/ba-mon/tran/"
var arena
var seen := {}


func _save(name: String, both := true) -> void:
	Engine.time_scale = 0.0
	for size in ([Vector2i(960, 540), Vector2i(640, 360)] if both else [Vector2i(960, 540)]):
		root.size = size
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT + OS.get_environment("WEAPON") + "-%s-%d.png" % [name, size.x])
	root.size = Vector2i(960, 540)
	Engine.time_scale = 1.0


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _shot(tag: String) -> void:
	var state: Rules = arena.match_state
	arena.angle = 50.0
	arena._start_charge(arena.ChargeSource.BUTTON)
	await _frames(20)
	await _save("%s-1-tu-dien-som" % tag)
	await _frames(30)
	await _save("%s-2-tu-dien-day" % tag)
	arena.power = 0.32
	arena._release_charge(arena.ChargeSource.BUTTON)
	await _frames(2)
	await _save("%s-3-phong" % tag)
	await _frames(8)
	await _save("%s-4-bay" % tag)
	# Impact: step until the phase leaves FLIGHT, saving a few flight samples on the way.
	var n := 0
	while state.phase != Rules.Phase.AIM and n < 400:
		await _frames(1)
		n += 1
		if n % 8 == 0 and n <= 48:
			await _save("%s-5-bay-%02d" % [tag, n], false)
		if arena.get("blasts") != null and not arena.blasts.is_empty() and not seen.has(tag):
			seen[tag] = true
			await _save("%s-6-cham" % tag)
	await _frames(10)
	await _save("%s-7-sau" % tag)


func _run() -> void:
	arena = load("res://battle/arena.tscn").instantiate()
	arena.fair_mode = false
	arena.map_id = 1  # SKYPORT = Bến Mây
	arena.fighter_loadouts.assign([{"weapon": "weapon_" + OS.get_environment("WEAPON")}, {"weapon": "weapon_" + OS.get_environment("WEAPON")}])
	root.add_child(arena)
	await _frames(10)
	await _save("0-mo-man")
	await _shot("a-thuong")
	await _frames(30)
	var state: Rules = arena.match_state
	state.rage[state.active] = Rules.MAX_RAGE
	arena._toggle_rage()
	print("rage armed: ", state.rage_armed, " active: ", state.active)
	await _frames(4)
	await _shot("b-pow")
	quit()


func _initialize() -> void:
	call_deferred("_run")
