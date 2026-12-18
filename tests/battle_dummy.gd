extends SceneTree
## SD-11 MB-23 D3 frame: the chibi v2 battle dummy (equipment/battle_dummy.gd).
## - Loads skeleton v2 data; a missing file leaves it unavailable and Arena keeps the Model B rig.
## - Pose choice follows Q10: rest in nam_cho, crawl in bo_a/bo_b, every weapon kneels while charging
##   (shot in quy_ban, throw in quy_nem, then quy_nha on release); frozen and KO never kneel.
## - Every pose stands on the tì line: the lowest knee, shin or shoe point is at y = 0.
## - The approved skeleton v2 (equipment/battle_dummy_skeleton.json) loads with the C0a heads; quy_nem
##   lifts the near arm over the head, and kneels sink along the normal only on a slope.
## - It draws with the weapon in hand without errors; the arena keeps Model B rigs with the gate closed
##   and builds dummies when it is open.
## Run: godot --headless --path . --script res://tests/battle_dummy.gd

const Catalog = preload("res://equipment/catalog.gd")
const Dummy = preload("res://equipment/battle_dummy.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Profile = preload("res://equipment/profile.gd")
const POSES := ["nam_cho", "bo_a", "bo_b", "quy_ban", "quy_nem", "quy_nha"]

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Battle Dummy/%s" % Profile.new_id())
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir())
	_check(Dummy.available(), "approved skeleton loads")
	_check(not Dummy.available("res://tests/support/missing_skeleton.json"), "missing skeleton is unavailable")
	_poses()
	_floor()
	_data()
	await _draw()
	await _arena_default()
	print("battle_dummy: %s" % ("FAIL" if failed else "ok"))
	quit(1 if failed else 0)


func _dummy(weapon: String, seat := 0) -> Dummy:
	var look := Catalog.starter(seat)
	look.weapon = weapon
	return Dummy.new(Catalog.battle_look(look), Color("#3fd6c4"))


func _poses() -> void:
	var dummy := _dummy("weapon_lightning")
	_check(dummy.pose_name() == "nam_cho", "rest is nam_cho")
	_check(dummy.pose_name({"aiming": true}) == "nam_cho", "aim without charge stays at rest")
	dummy._walk = 1.0
	dummy._walk_phase = 0.5
	_check(dummy.pose_name() == "bo_a", "first half stride is bo_a")
	dummy._walk_phase = PI + 0.5
	_check(dummy.pose_name() == "bo_b", "second half stride is bo_b")
	dummy._walk = 0.0
	for case: Array in [["weapon_lightning", "quy_ban"], ["weapon_brick", "quy_nem"],
			["weapon_cannon", "quy_nem"], ["weapon_boomerang", "quy_nem"]]:
		var charged := _dummy(case[0])
		_check(charged.pose_name({"charging": true}) == case[1], "%s kneels in %s" % case)
		_check(charged.pose_name({"charging": true, "frozen": true}) == "nam_cho", "%s frozen does not kneel" % case[0])
	var thrower := _dummy("weapon_brick")
	thrower.play_fire()
	_check(thrower.pose_name() == "quy_nha", "throw release is quy_nha")
	var shooter := _dummy("weapon_lightning")
	shooter.play_fire()
	_check(shooter.pose_name() == "quy_ban", "shot keeps quy_ban while firing")
	var fallen := _dummy("weapon_brick")
	fallen.advance(0.1, false)
	_check(fallen.pose_name({"charging": true}) == "nam_cho", "KO does not kneel")


func _floor() -> void:
	var dummy := _dummy("weapon_brick")
	for pose: String in POSES:
		var shape := dummy.figure(pose)
		var bottom := -INF
		for part: Dictionary in shape.parts:
			if part.label.begins_with("giay_") or part.label.begins_with("goi_") or part.label.begins_with("co_chan_"):
				for point: Vector2 in part.points:
					bottom = maxf(bottom, point.y)
		_check(is_equal_approx(bottom, 0.0), "%s stands on the tì line (%.3f)" % [pose, bottom])
		_check(shape.joints.goc_co.y < 0.0, "%s neck is above the floor" % pose)


func _data() -> void:
	var dummy := _dummy("weapon_brick")
	_check(not dummy._head.is_empty(), "male C0a head loads")
	_check(not _dummy("weapon_brick", 1)._head.is_empty(), "female C0a head loads")
	for pose: String in POSES:
		_check(dummy.draws_above(pose, "near_arm", "head") == (pose == "quy_nem"),
			"%s near arm over head only in quy_nem" % pose)
	var flat := Transform2D(0.0, Vector2(100, 100))
	var slope := Transform2D(deg_to_rad(38.07), Vector2(100, 100))
	_check(is_zero_approx(dummy.normal_shift("quy_ban", flat, 1.0)), "no normal shift on flat ground")
	_check(is_equal_approx(dummy.normal_shift("quy_ban", slope, 1.0), 1.5), "quy_ban right sinks 1.5 on 38°")
	_check(is_zero_approx(dummy.normal_shift("quy_ban", slope, -1.0)), "quy_ban left keeps 0 on 38°")
	_check(is_zero_approx(dummy.normal_shift("nam_cho", slope, 1.0)), "rest pose never shifts")
	# Q12 low hip: the kneel stays under about 58 units, as D2 round 3 measured.
	for pose: String in ["quy_ban", "quy_nem", "quy_nha"]:
		var neck: Vector2 = dummy.figure(pose).joints.goc_co
		_check(neck.y > -30.0 and neck.y < -20.0, "%s low hip neck height %.2f" % [pose, neck.y])


func _draw() -> void:
	var canvas := Node2D.new()
	root.add_child(canvas)
	var dummies: Array[Dummy] = [_dummy("weapon_lightning"), _dummy("weapon_brick", 1)]
	var drawn := [0]
	canvas.draw.connect(func() -> void:
		for index in dummies.size():
			dummies[index].draw(canvas, Vector2(120 + 120 * index, 200), 1.0 - 2.0 * index, Rig.REST_ANGLE,
				1.0, {"charging": true, "ground_contact": Transform2D(0.2, Vector2(120 + 120 * index, 200))})
			drawn[0] += 1)
	canvas.queue_redraw()
	await process_frame
	await process_frame
	_check(drawn[0] >= 2, "both dummies drew (%d)" % drawn[0])
	canvas.queue_free()


func _arena_default() -> void:
	for open in [false, true]:
		var arena: Node = load("res://battle/wind_temple.tscn").instantiate()
		if not open:
			_check(not arena.dummy_rig, "battle_dummy gate is closed by default")
		arena.dummy_rig = open
		root.add_child(arena)
		await process_frame
		_check(arena.rigs.size() == 2, "arena built two rigs")
		for rig in arena.rigs:
			_check((rig is Dummy) == open, "gate %s builds %s" % ["open" if open else "closed",
				"dummies" if open else "Model B rigs"])
		arena.queue_free()
		await process_frame


func _check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error("battle_dummy: " + message)
