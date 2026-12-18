extends SceneTree
## SD-11 MB-23 D3: the chibi v2 battle dummy in the real arena, FeatureGate "battle_dummy" open.
## Every scene starts a fresh arena, drives it through its own charge, release and item calls, then
## stops processing to save 960 and 640 frames: rest, crawl, kneel charge with Sấm Sét and Lu Gạch
## (both facings), shot and throw release, Bay, an item glow, a heavy hit, a fall off the edge and KO,
## all on P1 so the camera keeps it in frame.
## Đền Đỉnh Gió moves P1 to the 38° slope D2 measured (x = 362), Tàu Mây keeps it on a flat car roof.
## tools/capture-script.sh res://tools/captures/sd11_mb23_d3.gd captures/<ngày>/mb23-d3

const Rules = preload("res://battle/match_rules.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Dummy = preload("res://equipment/battle_dummy.gd")
const Profile = preload("res://equipment/profile.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
const MAPS := {"den": "res://battle/wind_temple.tscn", "tau": "res://battle/skytrain.tscn"}
const SLOPE_X := {"den": 362.0}

var output: String
var arena: Node2D
var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline MB-23 D3/%s" % Profile.new_id())
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir())
	for map: String in MAPS:
		await _rest_and_crawl(map)
		await _charge_and_release(map, "weapon_lightning", "sam-set")
		await _charge_and_release(map, "weapon_brick", "lu-gach")
		await _fly(map)
		await _item(map)
		await _hit_fall_ko(map)
	print("sd11_mb23_d3: %s" % ("FAIL" if failed else "ok"))
	quit(1 if failed else 0)


func _open(map: String, weapon := "weapon_lightning") -> void:
	arena = load(MAPS[map]).instantiate()
	arena.dummy_rig = true
	arena.fair_mode = false
	var first := Catalog.starter()
	first.weapon = weapon
	arena.fighter_loadouts.append(first)
	arena.fighter_loadouts.append(Catalog.starter(1))
	root.size = SIZES[0]
	root.add_child(arena)
	for frame in 4:
		await process_frame
	arena.intro_remaining = 0.0
	var rules: Rules = arena.match_state
	rules.wind = 0.0
	rules.active = 0
	if SLOPE_X.has(map):
		rules.feet[0] = Vector2(SLOPE_X[map], rules._ground_below(SLOPE_X[map], -INF))
	arena.angle = 45.0
	arena._snap_camera()
	await _step(6)
	_check(arena.rigs.all(func(rig) -> bool: return rig is Dummy), "%s builds dummy rigs" % map)


func _close() -> void:
	arena.queue_free()
	await process_frame


## Let the arena run for `frames` physics frames, then hold it still for the capture.
func _step(frames: int) -> void:
	arena.process_mode = Node.PROCESS_MODE_INHERIT
	for frame in frames:
		await physics_frame
	arena.process_mode = Node.PROCESS_MODE_DISABLED


func _save(name: String) -> void:
	for size: Vector2i in SIZES:
		root.size = size
		arena.queue_redraw()
		for frame in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		_check(image.save_png(output.path_join("%s-%d.png" % [name, size.x])) == OK, "save " + name)
	root.size = SIZES[0]


func _rest_and_crawl(map: String) -> void:
	await _open(map)
	await _save("%s-01-nghi" % map)
	var rig = arena.rigs[0]
	rig._walk = 1.0
	rig._walk_phase = 0.5
	await _save("%s-02-bo-a" % map)
	rig._walk_phase = PI + 0.5
	await _save("%s-03-bo-b" % map)
	await _close()


func _charge_and_release(map: String, weapon: String, tag: String) -> void:
	await _open(map, weapon)
	var rules: Rules = arena.match_state
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	await _step(25)
	var rig = arena.rigs[0]
	_check(rig.pose_name({"charging": true}).begins_with("quy_"), "%s %s kneels" % [map, tag])
	await _save("%s-04-niem-luc-%s" % [map, tag])
	rules.facing[0] = -1.0
	await _save("%s-05-niem-luc-%s-quay-trai" % [map, tag])
	rules.facing[0] = 1.0
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	await _step(3)
	await _save("%s-06-nha-%s" % [map, tag])
	await _close()


func _fly(map: String) -> void:
	await _open(map)
	arena._use_item(Rules.Item.TELEPORT)
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	await _step(20)
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	for tries in 600:
		await _step(1)
		if not arena.teleport_visual.is_empty():
			break
	_check(not arena.teleport_visual.is_empty(), "%s Bay reached the landing" % map)
	await _step(2)
	await _save("%s-07-bay" % map)
	await _step(8)
	await _save("%s-08-bay-sau" % map)
	await _close()


func _item(map: String) -> void:
	await _open(map)
	arena._use_item(Rules.Item.PLUS_TWO)
	await _step(8)
	await _save("%s-09-dao-cu" % map)
	await _close()


func _hit_fall_ko(map: String) -> void:
	await _open(map)
	var rules: Rules = arena.match_state
	arena.rigs[0].play_hit(true, -1.0, rules.facing[0])
	await _step(4)
	await _save("%s-10-trung-don" % map)
	var feet: Vector2 = rules.feet[0]
	arena.rigs[0].start_fall(feet, feet + Vector2(0, 160))
	await _step(12)
	await _save("%s-11-roi-mep" % map)
	await _close()
	await _open(map)
	rules = arena.match_state
	rules.health[0] = 0
	await _step(45)
	await _save("%s-12-ko" % map)
	await _close()


func _check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error("sd11_mb23_d3: " + message)
