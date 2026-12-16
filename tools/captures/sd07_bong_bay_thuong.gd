extends SceneTree
## SD-07 reward balloon in the real arena (gate B approved 2026-12-14). Same shots and pickup points as the
## approved gate B sheets: Cầu Vồng cannon 45° at 50%, Bến Mây Thunder 45° at 36%, no wind.
## Saves per map and size: bloom keys (0, 55, 118, 169, 280 ms), hover, and the pickup at 0, 55, 120, 265,
## 420 ms after the bullet enters the box, then the gold slot once the icon has landed.
## tools/capture-script.sh res://tools/captures/sd07_bong_bay_thuong.gd captures/<ngày>/sd07-bong-bay

const Rules = preload("res://battle/match_rules.gd")
const Catalog = preload("res://equipment/catalog.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
const SPAWN_MS := [0, 55, 118, 169, 280]
const PICKUP_MS := [0, 55, 120, 265, 420, 1000]

var arena: Node2D
var output: String


func _initialize() -> void:
	call_deferred("_run")


func _save(name: String) -> void:
	for size: Vector2i in SIZES:
		root.size = size
		arena.queue_redraw()
		for frame in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		assert(image.save_png("%s/%s-%d.png" % [output, name, size.x]) == OK)


func _capture(is_primary: bool) -> void:
	var tag := "den-gio" if is_primary else "tau-may"
	arena = load("res://battle/wind_temple.tscn" if is_primary else "res://battle/skytrain.tscn").instantiate()
	arena.fair_mode = false
	var first := Catalog.starter()
	first.weapon = "weapon_cannon" if is_primary else "weapon_lightning"
	arena.fighter_loadouts.append(first)
	arena.fighter_loadouts.append(Catalog.starter(1))
	root.add_child(arena)
	await process_frame
	var rules: Rules = arena.match_state
	rules.wind = 0.0
	rules.active = 0
	arena._snap_camera()
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.50 if is_primary else 0.36
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	for frame in (20 if is_primary else 30):
		await physics_frame
	arena.set_physics_process(false)
	var camera_offset: Vector2 = arena.position
	var camera_center: Vector2 = arena.camera_center
	var anchor: Vector2 = (Vector2(421, 226) if is_primary else Vector2(480, 275)) - camera_offset
	var fx = arena._balloon_fx
	var hud = arena.hud
	fx.set_process(false)
	hud.set_process(false)
	rules.balloon = anchor
	print("%s balloon at %s, spot ok: %s" % [tag, anchor, rules.balloon_spot_ok(anchor)])

	fx.bloom()
	for ms: int in SPAWN_MS:
		fx._spawn_ms = float(ms) if ms < 280 else -1.0
		fx._clock_ms = 0.0
		await _save("%s-no-%03d" % [tag, ms])
	fx._clock_ms = 400.0
	hud.refresh(rules, arena.angle, arena.power, false, arena.last_shot)
	await _save("%s-lo-lung" % tag)

	var picked := false
	for step in 60:
		if not rules.has_balloon():
			picked = true
			break
		if not _lands_next(rules):
			arena._physics_process(Rules.STEP)
		arena.camera_center = camera_center
		arena.position = camera_offset
	assert(picked, "The shot must fly through the balloon box")
	var elapsed := 0
	for ms: int in PICKUP_MS:
		while elapsed < ms:
			# Freeze the bullet just before it lands so the turn stays with P1 for the pickup frames.
			if not rules.flights.is_empty() and not _lands_next(rules):
				arena._physics_process(Rules.STEP)
			var delta := Rules.STEP
			fx._process(delta)
			hud._advance_balloon_rewards(delta)
			elapsed += roundi(delta * 1000.0)
		assert(rules.active == 0, "The pickup capture stays on P1's turn")
		arena.camera_center = camera_center
		arena.position = camera_offset
		hud.refresh(rules, arena.angle, arena.power, false, arena.last_shot)
		await _save("%s-nhat-%04d" % [tag, ms])
	print("%s free item for P1: %d" % [tag, rules.free_item[0]])
	arena.queue_free()
	await process_frame


## True when the next flight step would land or leave the field, which ends the volley and the turn.
func _lands_next(rules: Rules) -> bool:
	var acceleration := Vector2(rules.wind * Rules.WIND_ACCELERATION, Rules.GRAVITY)
	for flight: Dictionary in rules.flights:
		var next: Vector2 = flight.position + Rules._flight_velocity(flight.velocity, acceleration) * Rules.FLIGHT_STEP
		var from := Vector2(Vector2i(flight.position))
		var to := Vector2(Vector2i(next))
		if minf(rules._terrain_hit_distance(from, to, rules.terrain),
				rules._fighter_hit_distance(from, to, rules._fighter_inverses())) <= 1.0 or rules._outside_field(to):
			return true
	return false


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	await _capture(true)
	await _capture(false)
	quit()
