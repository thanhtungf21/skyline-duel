extends SceneTree

## Layer and pose checks for the SD-11 rig: every cut yields pieces, every hair survives every
## hat's cut, and each pose draws on a live canvas without script errors. Run with:
## godot --headless --path . --script res://tests/avatar_layers.gd

const Catalog = preload("res://equipment/catalog.gd")
const Rig = preload("res://equipment/avatar_rig.gd")

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check_layers()
	_check_hair_under_hats()
	await _check_poses()
	if not failed:
		print("PASS: layer cuts, hair under every hat, joint colours, every pose draws, hide switches")
	quit(int(failed))


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)


func _area(pieces: Array) -> float:
	var total := 0.0
	for piece: Dictionary in pieces:
		var points: PackedVector2Array = piece.points
		for index in range(points.size()):
			total += points[index].cross(points[(index + 1) % points.size()]) * 0.5
	return absf(total)


func _check_layers() -> void:
	var parts := ["base_body", "base_head"]
	for slot in Catalog.SLOTS:
		for option: Dictionary in Catalog.options(slot):
			parts.append(option.appearance_id)
	for part: String in parts:
		var layers := Catalog.layers(part)
		var full := Catalog.bounds(part).get_area()
		var total := 0.0
		for key: String in layers:
			total += _area(layers[key])
		_check(not layers.get("main", []).is_empty(), "%s keeps a main layer" % part)
		# Cuts only split the image: no hole is dropped and nothing is drawn twice.
		_check(absf(total - full) < full * 0.01, "%s layers cover its image once (%.1f of %.1f)" % [part, total, full])
		if layers.has("arm"):
			_check(Catalog.color(part, "joint_color").a > 0.0, "%s declares a joint colour" % part)
	for slot in ["hat"]:
		for option: Dictionary in Catalog.options(slot):
			_check(not Catalog.local_points(option.appearance_id, "hair_cover").is_empty(),
				"%s declares where it cuts the hair" % option.appearance_id)
	_check(Catalog.layers("hair_ponytail").has("back"), "The ponytail hangs behind the head")
	_check(Catalog.layers("base_body").has("arm"), "The weapon arm is cut from the body")


func _check_hair_under_hats() -> void:
	for hair: Dictionary in Catalog.options("hair"):
		var polygons: Array[PackedVector2Array] = []
		for piece: Dictionary in Catalog.layers(hair.appearance_id).main:
			polygons.append(piece.points)
		for hat: Dictionary in Catalog.options("hat"):
			var cut := Catalog.subtract(polygons, Catalog.local_points(hat.appearance_id, "hair_cover"))
			var kept := 0.0
			for polygon in cut:
				kept += absf(_area([{"points": polygon}]))
				_check(not Geometry2D.triangulate_polygon(polygon).is_empty(),
					"%s under %s triangulates" % [hair.appearance_id, hat.appearance_id])
			_check(kept > 0.0, "%s still shows under %s" % [hair.appearance_id, hat.appearance_id])


func _check_poses() -> void:
	var canvas := Node2D.new()
	root.add_child(canvas)
	var loadouts := [Catalog.starter(), Catalog.starter(1), {"hair": "hair_ponytail", "hat": "hat_aviator"}, {}]
	var poses := [
		[{}, "", true], [{"aiming": true, "charge": 1.0}, "fire", true], [{}, "hit", true],
		[{}, "heavy", true], [{"frozen": true}, "", true], [{"low_health": true}, "item", true],
		[{"winner": true}, "", true], [{}, "fly", true], [{}, "", false],
	]
	for loadout: Dictionary in loadouts:
		for pose: Array in poses:
			var rig := Rig.new(loadout, Color.WHITE)
			match pose[1]:
				"fire": rig.play_fire()
				"hit": rig.play_hit(false, 1.0, -1.0)
				"heavy": rig.play_hit(true, -1.0, 1.0)
				"item": rig.play_item(Color.GOLD)
				"fly": rig.start_fly(Vector2(100, 300), Vector2(400, 300))
			for step in range(12):
				rig.advance(0.03, pose[2], step % 2 == 0)
			canvas.draw.connect(func() -> void: rig.draw(canvas, Vector2(200, 300), -1.0, 60.0, 1.0, pose[0]),
				CONNECT_ONE_SHOT)
			canvas.queue_redraw()
			await process_frame
			_check(rig.alive == pose[2], "Rig tracks life for pose %s" % str(pose))
	var dressed := Rig.new(Catalog.starter())
	dressed.hidden = PackedStringArray(["hat", "glasses", "weapon"])
	_check(dressed.visible_art("hat").is_empty() and dressed.visible_art("glasses").is_empty(),
		"Hidden hat and glasses are not drawn")
	_check(not dressed.visible_art("weapon").is_empty(), "Only decoration slots can be hidden")
	_check(Catalog.stats(dressed.loadout) == Catalog.stats(Catalog.starter()), "Hiding gear keeps its stats")
	var flyer := Rig.new(Catalog.starter())
	flyer.start_fly(Vector2(100, 300), Vector2(400, 300))
	flyer.advance(0.3)
	_check(flyer.visual_feet(Vector2(400, 300)).y < 300.0, "Flight lifts the fighter off the floor")
	for step in range(100):
		flyer.advance(0.02)
	_check(not flyer.is_flying() and flyer.visual_feet(Vector2(400, 300)) == Vector2(400, 300),
		"Flight lands on the rules' feet")
	canvas.queue_free()
