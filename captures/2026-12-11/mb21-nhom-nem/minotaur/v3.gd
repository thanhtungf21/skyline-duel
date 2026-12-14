extends SceneTree
## MB-21 B3 · isolated preview using RainbowArt, MatchRules and the current avatar painters.
const MAP = preload("res://battle/duel_map.gd")
const RULES = preload("res://battle/match_rules.gd")
const RAINBOW = preload("res://battle/rainbow_art.gd")
const RIG = preload("res://equipment/battle_avatar.gd")
const HAND = preload("res://equipment/hand_layer.gd")
const CATALOG = preload("res://equipment/catalog.gd")
const PROFILE = preload("res://equipment/profile_avatar_art.gd")
const STYLE = preload("res://equipment/style_b_art.gd")
const HEAD_LAYERS = preload("res://equipment/head_layers.gd")
const WEAPON_ART = preload("res://equipment/battle_weapon_art.gd")
const LOOK := {"outfit": "outfit_male_pilot", "frame": "male", "weapon": "weapon_minotaur"}
const WEAPON := "minotaur"
const CLOSE_SIZE := Vector2i(720, 396)
const CLOSE_ORIGIN := Vector2(360, 320)
const HP_BAR_OFFSET := Rect2(-25, -51, 50, 4)
# Actor rectangle used as an exclusion zone by Arena._fit_aim_gauge.
const ACTOR_RECT := Rect2(-31, -51, 62, 54)
const PREVIEW_BODY := -21
const PREVIEW_HAND_PATH := "mb21-b3"
const FPS := 50
const POWER := 0.5
const PARTS := ["figure", "body", "arms", "head", "hat", "back", "held"]
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

var output: String
var slim := OS.get_environment("MB21_SLIM") == "1"
var draft: Dictionary
var stage: SubViewport
var world: Node2D
var rainbow
var painter: Preview
var gauge: Gauge
var manifest := {"version": "MB-21-B3", "fps": FPS, "power": POWER, "shots": [], "captures": []}


# Keep the arc and its placement on the arena's actual drawing path.
class Gauge extends "res://battle/arena.gd":
	var drawing := false
	var field_view := Rect2()

	func _ready() -> void:
		set_process(false)
		set_physics_process(false)
		set_process_input(false)
		set_process_unhandled_input(false)

	func view_rect() -> Rect2:
		return field_view

	func _draw() -> void:
		if drawing:
			_draw_aim_gauge()


class Preview extends Node2D:
	var data: Dictionary
	var textures := {}
	var rig := RIG.new(LOOK, Color.WHITE)
	var opponent := RIG.new(LOOK, Color.WHITE)
	var look := PROFILE.look(LOOK)
	var hand := HAND.weapon(CATALOG.item("weapon_minotaur"))
	var contact := Transform2D.IDENTITY
	var target_contact := Transform2D.IDENTITY
	var feet := Vector2.ZERO
	var target_feet := Vector2.ZERO
	var facing := 1.0
	var aim := 45.0
	var pow_shot := false
	var row := {}
	var snapshot := {}
	var mode := "scene"

	func _draw() -> void:
		if row.is_empty():
			return
		if mode == "projectile":
			var velocity := _vec(snapshot.v)
			WEAPON_ART.minotaur_shot(self, _vec(snapshot.p), velocity, pow_shot, false,
				float(snapshot.age) * 12.0, false)
			return
		if mode == "hp":
			draw_rect(Rect2(feet + HP_BAR_OFFSET.position, HP_BAR_OFFSET.size), Color.WHITE)
			return
		if mode == "badge":
			_badge(feet)
			return
		if mode == "scene":
			_badge(feet)
			draw_rect(Rect2(feet + HP_BAR_OFFSET.position, HP_BAR_OFFSET.size), Color("#ffc87c"))
			opponent.draw(self, target_feet, -facing, aim, 1.0,
				{"ground_contact": target_contact, "hide_shadow": true})
			if snapshot.get("flying", false):
				WEAPON_ART.shot(self, WEAPON, _vec(snapshot.p), _vec(snapshot.v), 0, 1.0,
					pow_shot, false, false, float(snapshot.age) * 12.0, false)
			elif snapshot.get("impact", false):
				var age: float = snapshot.blast_age
				WEAPON_ART.blast(self, WEAPON, _vec(snapshot.p), clampf(age / .6, 0, .999),
					28.0, true, age, false, pow_shot)
		var pose: Dictionary = data.poses[row.body]
		var actor := contact.scaled_local(Vector2(facing, 1))
		var held: bool = row.show_held and row.travel >= 0.0
		var packed: bool = not pow_shot or row.get("idle", false)
		var unposed: bool = row.get("idle", false)
		var draw_back: bool = packed
		if row.body == "nam" and not row.get("charging", false) and row.get("end", false):
			draw_back = true  # BattleAvatar returns the jar for the next throw.
		if mode in ["scene", "figure"] and row.body == "nam":
			_draw_original()
			return
		if draw_back and mode in ["scene", "figure", "back"]:
			var mount := Transform2D(deg_to_rad(pose.back_angle), _vec(pose.back))
			rig._draw_carried(self, WEAPON, actor, mount, "kit", Color.WHITE)
		if mode == "back":
			return
		if mode in ["scene", "figure", "arms"]:
			_arm(actor, "xa")
		if mode in ["scene", "figure", "body"]:
			if row.body != "nam":
				_sprite(actor, data.torso[row.body])
			elif unposed:
				STYLE.draw_body(self, PROFILE.battle_space(actor), 0, false, Color.WHITE, 0)
			else:
				HAND.draw_torso(self, actor, 0, Color.WHITE)
		var late: bool = hand.get("over_head", false) and str(row.id).begins_with("nem_lay_da")
		if held and not late and mode in ["scene", "figure", "held"]:
			HAND.draw_held(self, actor, HAND.held_art(WEAPON, hand, pow_shot), hand, row,
				float(row.travel), Color.WHITE)
		if mode in ["scene", "figure", "arms"]:
			_arm(actor, "gan")
			if held and row.travel >= .92:
				_arm(actor, "ngon")
			if mode == "scene" and row.effect.begins_with("swing"):
				HAND.draw_effect(self, actor, row.effect, _vec(data.launch_point))
			elif mode == "scene" and held and row.effect == "halo" and pow_shot:
				HAND.draw_effect(self, actor, "pow-halo", _vec(row.grip))
		if mode in ["scene", "figure", "head", "hat"]:
			var shift := _vec(pose.neck) - STYLE.neck()
			var tilt := _head_tilt()
			var head_actor := PROFILE.battle_space(actor * Transform2D(0, shift))
			if mode == "hat":
				_draw_hat_mask(head_actor, tilt)
			else:
				STYLE.draw_head(self, head_actor, look, Color.WHITE, tilt, "")
		if held and late and mode in ["scene", "figure", "held"]:
			HAND.draw_held(self, actor, HAND.held_art(WEAPON, hand, pow_shot), hand, row,
				float(row.travel), Color.WHITE)

	func _head_tilt() -> float:
		if row.body == "nam" and not row.get("idle", false) and not row.charging:
			return -.035
		return deg_to_rad(data.poses[row.body].head_angle)

	func _draw_hat_mask(actor: Transform2D, tilt: float) -> void:
		# Same pivot, crop and scale as StyleB.draw_head. Isolate the hat alpha for HP measurement.
		var seat := STYLE.target_neck() + Vector2(-2, 2) + Vector2(0, STYLE.SINK * STYLE.ground_scale(0))
		var scale := (PROFILE.NECK.y - PROFILE.SKULL.y) * PROFILE.HEAD_SCALE \
			/ (STYLE.SIDE_NECK.y - STYLE.SIDE_SKULL_Y) * STYLE.HEAD_K
		draw_set_transform_matrix(actor * Transform2D(tilt, seat) * Transform2D(0, -seat))
		STYLE._side_layer(self, HEAD_LAYERS.texture("hat", look.hat, "side"),
			HEAD_LAYERS.rect("hat", look.hat, "side"), seat, scale, Color.WHITE)
		draw_set_transform_matrix(Transform2D.IDENTITY)

	func _badge(at: Vector2) -> void:
		# Profile B seat badge, isolated from the HP bar for measurement.
		var center := at + Vector2(0, -64)
		var color := Color("#ffc87c")
		draw_circle(center, 11, Color("#17263c"), true, -1, true)
		draw_arc(center, 11, 0, TAU, 24, color, 1.5, true)
		draw_string(ThemeDB.fallback_font, center + Vector2(-8, 4),
			"P1" if facing > 0 else "P2", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, color)

	func _draw_original() -> void:
		var timing := rig._timing(WEAPON)
		var charging: bool = row.get("charging", false)
		rig._pow_held = pow_shot
		rig._charge_age = float(row.get("age", 0.0))
		rig._draw_time = minf(rig._charge_age, timing.x) if charging else 0.0
		rig._fire_angle = aim
		rig._fire = 99.0 if row.get("idle", false) or charging else \
			timing.y + (.17 if row.id == "chong_cam" else .08)
		rig.draw(self, feet, facing, aim, 1.0, {"charging": charging, "pow": pow_shot,
			"charge": POWER if charging else 0.0, "ground_contact": contact, "hide_shadow": true})

	func _arm(actor: Transform2D, side: String) -> void:
		if row.body == "nam":
			HAND.draw_arm(self, actor, 0, row.id, side, Color.WHITE)
			return
		HAND.draw_arm(self, actor, PREVIEW_BODY, row.id, side, Color.WHITE)

	func _sprite(actor: Transform2D, record: Dictionary) -> void:
		var box: Array = record.rect
		draw_set_transform_matrix(actor)
		draw_texture_rect(textures[record.file], Rect2(box[0], box[1], box[2], box[3]), false)
		draw_set_transform_matrix(Transform2D.IDENTITY)



	static func _vec(value: Array) -> Vector2:
		return Vector2(value[0], value[1])


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	output = ProjectSettings.globalize_path("res://captures/2026-12-11/mb21-nhom-nem/out/b3") \
		if args.is_empty() else args[0]
	var source := FileAccess.get_file_as_string(output.path_join("nhom.json"))
	var loaded = JSON.parse_string(source)
	if not loaded is Dictionary:
		push_error("Missing MB-21 draft metadata: " + output.path_join("nhom.json"))
		quit(1)
		return
	draft = loaded
	if not _make_stage():
		quit(1)
		return
	for seat in ([0] if slim else [0, 1]):
		for angle in ([45.0] if slim else [20.0, 45.0, 70.0]):
			for pow_shot in [false, true]:
				var shot := _shot(seat, angle, pow_shot, draft.launch_point)
				shot.baselines = {}
				var offsets := {"v2": draft.v2_launch, "v1": draft.v1_launch, "mb19": draft.old_launch}
				for source_id: String in offsets:
					var offset: Array = offsets[source_id]
					var baseline := _shot(seat, angle, pow_shot, offset)
					shot.baselines[source_id] = {"launch": baseline.launch, "impact": baseline.impact,
						"trajectory": baseline.trajectory, "flight_end_ms": baseline.flight_end_ms}
				manifest.shots.append(shot)
	for shot: Dictionary in manifest.shots:
		if shot.angle == 45.0 and not (await _capture(shot)):
			quit(1)
			return
	var file := FileAccess.open(output.path_join("manifest.json"), FileAccess.WRITE)
	if file == null:
		push_error("Cannot write MB-21 manifest")
		quit(1)
		return
	file.store_string(JSON.stringify(manifest, "  "))
	quit()


func _make_stage() -> bool:
	stage = SubViewport.new()
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	stage.transparent_bg = true
	root.add_child(stage)
	world = Node2D.new()
	stage.add_child(world)
	rainbow = RAINBOW.new()
	world.add_child(rainbow)
	painter = Preview.new()
	painter.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	painter.data = draft
	# Register only temporary frame IDs and a preview-only body in HandLayer's process-local cache.
	# Live asset paths and the real body 0 continue to serve the actor in the old prone poses.
	var live_bodies: Dictionary = HAND.DATA.data.bodies
	var live_frames: Dictionary = HAND.DATA.data.frames
	live_bodies[str(PREVIEW_BODY)] = PREVIEW_HAND_PATH
	for frame_id: String in draft.frames:
		var frame: Dictionary = draft.frames[frame_id]
		var rects := {}
		for side: String in frame.layers:
			var record: Dictionary = frame.layers[side]
			var texture := _load_sprite(record.file)
			if texture == null:
				return false
			rects[side] = record.rect
			HAND._textures[HAND.ROOT + PREVIEW_HAND_PATH + "/%s-%s.png" % [frame_id, side]] = texture
		live_frames[frame_id] = {"layers": rects}
	for record: Dictionary in draft.torso.values():
		var texture := _load_sprite(record.file)
		if texture == null:
			return false
		painter.textures[record.file] = texture
	world.add_child(painter)
	gauge = Gauge.new()
	var overlay := Node.new()
	overlay.name = "Overlay"
	var hud := Node.new()
	hud.name = "HUD"
	overlay.add_child(hud)
	gauge.add_child(overlay)
	world.add_child(gauge)
	return true


func _load_sprite(filename: String) -> ImageTexture:
	# captures/.gdignore prevents importing temporary art. Read each PNG directly.
	var image := Image.load_from_file(output.path_join("sprite").path_join(filename))
	if image == null or image.is_empty():
		push_error("Cannot read B3 sprite: " + filename)
		return null
	return ImageTexture.create_from_image(image)


func _rules(seat: int, launch: Array, pow_shot: bool) -> RULES:
	var combat: Dictionary = CATALOG.item("weapon_minotaur").combat.duplicate(true)
	combat.launch_point = launch
	combat.crit = 0.0
	var loadouts: Array[Dictionary] = [combat, combat]
	var state := RULES.new(21, MAP.Id.RAINBOW, false, true, 0, 0, loadouts)
	state.active = seat
	state.wind = 0.0
	if pow_shot:
		state.rage[seat] = RULES.MAX_RAGE
		state.toggle_rage()
	return state


func _shot(seat: int, angle: float, pow_shot: bool, offset: Array) -> Dictionary:
	var state := _rules(seat, offset, pow_shot)
	var was_pow := state.rage_armed
	var facing: float = state.facing[seat]
	var feet: Vector2 = state.feet[seat]
	var contact: Transform2D = state.ground_contact(seat)
	state.fire(angle, POWER)
	var first: Vector2 = state.flights[0].position
	var trajectory: Array = [_flight(state, 0)]
	var impact = null
	var ms := 0
	for tick in range(1, 12 * RULES.TICKS_PER_SECOND + 1):
		if not state.advance_shot():
			continue
		ms = roundi(tick * 1000.0 / RULES.TICKS_PER_SECOND)
		if state.has_impact:
			impact = _arr(state.impact)
			break
		if state.flights.is_empty():
			break
		trajectory.append(_flight(state, ms))
	var craters := []
	for crater: Vector4 in state.craters:
		craters.append([crater.x, crater.y, crater.z, crater.w])
	var contact_data := [_arr(contact.x), _arr(contact.y), _arr(contact.origin)]
	var key := "ghe-%d-%s-%d" % [seat, "pow" if pow_shot else "thuong", int(angle)]
	return {"id": key, "seat": seat, "angle": angle, "pow": pow_shot, "rage_armed": was_pow,
		"facing": facing, "feet": _arr(feet), "contact": contact_data, "launch": _arr(first),
		"trajectory": trajectory, "impact": impact, "flight_end_ms": ms, "wind": 0, "craters": craters}


func _flight(state: RULES, ms: int) -> Dictionary:
	var flight: Dictionary = state.flights[0]
	return {"ms": ms, "p": _arr(flight.position), "v": _arr(flight.velocity)}


func _capture(shot: Dictionary) -> bool:
	var dir := output.path_join("frames").path_join(shot.id)
	for folder in ["960", "640", "close", "mask", "actual"]:
		if DirAccess.make_dir_recursive_absolute(dir.path_join(folder)) != OK:
			push_error("Cannot create " + dir.path_join(folder))
			return false
	var seat: int = shot.seat
	var state := _rules(seat, draft.launch_point, shot.pow)
	rainbow.match_state = state
	rainbow.queue_redraw()
	painter.feet = state.feet[seat]
	painter.target_feet = state.feet[1 - seat]
	painter.contact = state.ground_contact(seat)
	painter.target_contact = state.ground_contact(1 - seat)
	painter.facing = shot.facing
	painter.aim = shot.angle
	painter.pow_shot = shot.pow
	gauge.match_state = state
	gauge.rigs.assign([painter.rig, painter.opponent] if seat == 0 else [painter.opponent, painter.rig])
	gauge.angle = shot.angle

	var full_view := _full_view(shot)
	var local_window := painter.feet - CLOSE_ORIGIN / 4.0
	var actual_origin := (painter.feet - MAP.VIEW_SIZE / 2.0).clamp(Vector2.ZERO,
		Vector2(MAP.WIDTH, MAP.HEIGHT) - MAP.VIEW_SIZE)
	var actual_view := Rect2(actual_origin, MAP.VIEW_SIZE)
	gauge.field_view = full_view
	var timing: Dictionary = draft.timing
	var released_at: int = int(timing.idle_ms + timing.charge_ms)
	var end_ms: int = released_at + maxi(int(shot.flight_end_ms) + 600,
		int(timing.strike_ms + timing.return_ms))
	var frame_data := []
	var impact_applied := false
	for ms in range(0, end_ms, int(1000.0 / FPS)):
		painter.row = _pose_at(ms)
		painter.snapshot = _shot_at(shot, ms - released_at)
		if painter.snapshot.get("impact", false) and not impact_applied:
			for hole: Array in shot.craters:
				state.craters.append(Vector4(hole[0], hole[1], hole[2], hole[3]))
			rainbow.queue_redraw()
			impact_applied = true
		gauge.drawing = ms < released_at
		var number := "%04d.png" % frame_data.size()
		for size: Vector2i in ([] if slim else SIZES):
			_configure(size, float(size.x) / full_view.size.x, full_view.position, "scene")
			if not (await _save(dir.path_join(str(size.x)).path_join(number))):
				return false
		# Re-use the same fixed contact and camera for every close-up frame.
		_configure(CLOSE_SIZE, 4.0, local_window, "scene")
		if not (await _save(dir.path_join("close").path_join(number))):
			return false
		frame_data.append({"ms": ms, "id": painter.row.id, "body": painter.row.body,
			"tilt_deg": rad_to_deg(painter._head_tilt())})

	if slim:
		return true
	var probes := []
	var representative := []
	gauge.field_view = actual_view
	# Snapshot the first and last appearance of each pose, including both swing frames
	# and both endpoints of the transfer that interpolates during the charge.
	var previous := ""
	var picked := {}
	for index: int in frame_data.size():
		var row := _pose_at(int(frame_data[index].ms))
		var phase := "%s/%s/%s" % [row.id, row.effect, str(row.charging)]
		if phase != previous:
			picked[index] = true
			representative.append(index)
			if index > 0:
				picked[index - 1] = true
			previous = phase
	for index: int in picked:
		painter.row = _pose_at(int(frame_data[index].ms))
		painter.snapshot = {}
		for part: String in PARTS:
			_configure(CLOSE_SIZE, 4.0, local_window, part)
			if not (await _save(dir.path_join("mask/%04d-%s.png" % [index, part]))):
				return false
		for overlay: String in ["badge", "hp"]:
			_configure(CLOSE_SIZE, 4.0, local_window, overlay)
			if not (await _save(dir.path_join("mask/%04d-%s.png" % [index, overlay]))):
				return false
		if frame_data[index].ms < released_at:
			gauge.drawing = true
			_configure(CLOSE_SIZE, 4.0, local_window, "gauge")
			if not (await _save(dir.path_join("mask/%04d-gauge.png" % index))):
				return false
			gauge.drawing = false
		if index in representative:
			for size: Vector2i in SIZES:
				gauge.drawing = frame_data[index].ms < released_at
				_configure(size, float(size.x) / 960.0, actual_view.position, "scene")
				if not (await _save(dir.path_join("actual/%04d-%d.png" % [index, size.x]))):
					return false
			gauge.drawing = false
		probes.append(index)
	# Sample the projectile alpha separately from the pose at each near-body sample.
	var projectile_probes := {}
	for flight: Dictionary in manifest.shots:
		if flight.seat != seat or flight.pow != shot.pow:
			continue
		var samples := []
		var step_ms := 5 if flight.angle == 70.0 else 10
		for ms in range(0, int(flight.flight_end_ms), step_ms):
			var snapshot := _shot_at(flight, ms)
			if not snapshot.get("flying", false) or absf(snapshot.p[0] - flight.launch[0]) > 85.0:
				break
			painter.snapshot = snapshot
			_configure(CLOSE_SIZE, 4.0, local_window, "projectile")
			var filename := "mask/flight-%d-%04d.png" % [int(flight.angle), ms]
			if not (await _save(dir.path_join(filename))):
				return false
			samples.append({"ms": ms, "path": filename})
		projectile_probes[str(int(flight.angle))] = samples
	var held_probes := []
	if shot.pow:
		for index in frame_data.size():
			if index in picked or frame_data[index].ms >= int(timing.idle_ms) + 230:
				continue
			painter.row = _pose_at(int(frame_data[index].ms))
			if not painter.row.charging:
				continue
			_configure(CLOSE_SIZE, 4.0, local_window, "held")
			if not (await _save(dir.path_join("mask/%04d-held.png" % index))):
				return false
			held_probes.append(index)
	manifest.captures.append({"id": shot.id, "frame_data": frame_data, "probes": probes,
		"close_view": {"origin": _arr(local_window), "zoom": 4, "size": [CLOSE_SIZE.x, CLOSE_SIZE.y]},
		"full_view": {"origin": _arr(full_view.position), "size": _arr(full_view.size)},
		"actual_view": {"origin": _arr(actual_view.position), "size": [960, 540]},
		"ground_columns": _ground_columns(state), "held_probes": held_probes,
		"projectile_probes": projectile_probes,
		"representative": representative, "release_ms": released_at,
		"selection_bounds": _rect_array(Rect2(painter.feet + ACTOR_RECT.position, ACTOR_RECT.size)),
		"hp_rect": _rect_array(Rect2(painter.feet + HP_BAR_OFFSET.position, HP_BAR_OFFSET.size))})
	print(shot.id, " · ", frame_data.size(), " frames")
	return true


func _configure(size: Vector2i, zoom: float, at: Vector2, mode: String) -> void:
	stage.size = size
	world.scale = Vector2.ONE * zoom
	world.position = -at * zoom
	rainbow.visible = mode == "scene"
	gauge.visible = mode == "scene" or mode == "gauge"
	painter.visible = mode != "gauge"
	painter.mode = mode


func _save(path: String) -> bool:
	painter.queue_redraw()
	gauge.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var error := stage.get_texture().get_image().save_png(path)
	if error != OK:
		push_error("Cannot save %s (%s)" % [path, error_string(error)])
	return error == OK


func _pose_at(ms: int) -> Dictionary:
	var motion: Dictionary = draft.timing
	var age := ms - int(motion.idle_ms)
	var charging := age >= 0 and age < int(motion.charge_ms)
	var idle := age < 0 or age >= int(motion.charge_ms + motion.strike_ms + motion.return_ms)
	var row: Dictionary
	if idle:
		row = motion.sections.rut[0].duplicate()
	elif charging:
		row = _at(motion.sections.rut.slice(1), age)
	else:
		row = _at(motion.sections.tha, age - int(motion.charge_ms))
	row.merge({"charging": charging, "idle": idle, "age": age / 1000.0, "show_held": charging,
		"end": not charging and row.id == "chong_cam" and not idle}, true)
	if charging:
		row.travel = clampf(age / 230.0, 0, 1)
	return row


func _at(entries: Array, age: int) -> Dictionary:
	for row: Dictionary in entries:
		if age < int(row.ms):
			return row.duplicate()
		age -= int(row.ms)
	return entries.back().duplicate()


func _shot_at(shot: Dictionary, ms: int) -> Dictionary:
	if ms < 0:
		return {}
	var span := int(shot.flight_end_ms)
	if ms >= span:
		return {} if shot.impact == null else {"impact": true, "p": shot.impact, "blast_age": (ms-span)/1000.0}
	var samples: Array = shot.trajectory
	for index in range(1, samples.size()):
		var a: Dictionary = samples[index - 1]
		var b: Dictionary = samples[index]
		if ms < b.ms:
			return {"flying": true, "age": ms / 1000.0, "v": a.v,
				"p": _arr(Preview._vec(a.p).lerp(Preview._vec(b.p), (ms-float(a.ms))/float(b.ms-a.ms)))}
	var last: Dictionary = samples.back()
	var end := Preview._vec(shot.impact) if shot.impact != null else Preview._vec(last.p)
	var fraction := float(ms - int(last.ms)) / float(maxi(1, span-int(last.ms)))
	return {"flying": true, "age": ms / 1000.0, "v": last.v, "p": _arr(Preview._vec(last.p).lerp(end, fraction))}


func _full_view(shot: Dictionary) -> Rect2:
	var bounds := Rect2(Preview._vec(shot.feet) - Vector2(48, 80), Vector2(142, 95))
	if shot.facing < 0:
		bounds.position.x -= 46
	for sample: Dictionary in shot.trajectory:
		bounds = bounds.expand(Preview._vec(sample.p))
	if shot.impact != null:
		bounds = bounds.expand(Preview._vec(shot.impact))
	var needed := bounds.grow(32.0).size
	var ratio := maxf(1.0, maxf(needed.x / MAP.VIEW_SIZE.x, needed.y / MAP.VIEW_SIZE.y))
	var size := MAP.VIEW_SIZE * ratio
	var origin := (bounds.get_center() - size * .5).clamp(Vector2.ZERO, Vector2(MAP.WIDTH, MAP.HEIGHT) - size)
	return Rect2(origin, size)


func _ground_columns(state: RULES) -> Array:
	var columns := []
	for cell: Rect2 in state.terrain:
		columns.append([cell.position.x, cell.end.x, cell.position.y])
	return columns


static func _rect_array(rect: Rect2) -> Array:
	return [rect.position.x, rect.position.y, rect.end.x, rect.end.y]


static func _arr(point: Vector2) -> Array:
	return [point.x, point.y]
