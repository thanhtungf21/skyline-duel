extends SceneTree

## MB-21 integration check: the real Arena on Rainbow, Pilot throwing each throw weapon from both seats,
## normal and Pow. Steps the arena by hand (MatchRules.STEP) so frames are deterministic, keeps the camera
## on the shooter, saves the full field and a ×4 close-up of the shooter at each beat.
const Catalog = preload("res://equipment/catalog.gd")
const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const WEAPONS := ["weapon_brick", "weapon_minotaur", "weapon_boomerang", "weapon_cannon"]
# Label, seconds into the charge (release at RELEASE), or seconds after the release when "fire".
const BEATS := [["0-ngam", "draw", 0.10], ["1-nua", "draw", 0.20], ["2-lay-da", "draw", 0.62], ["2b-giu-luc", "draw", 2.4],
	["3-nha", "fire", 0.02], ["4-theo-da", "fire", 0.11], ["5-nua-thu", "fire", 0.18], ["6-nam", "fire", 0.40]]
const RELEASE := 2.4
const CLOSE := Vector2(180, 99)
const CLOSE_FEET := Vector2(90, 80)

var out_dir := ""
var only_slim := false


func _initialize() -> void:
	call_deferred("_run")


func _snap(image: Image, path: String) -> void:
	image.save_png(path)


func _grab() -> Image:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	only_slim = OS.get_environment("MB21_SLIM") == "1"
	root.size = Vector2i(1920, 1080)
	var weapons := WEAPONS
	for weapon: String in weapons:
		for pow: bool in [false, true]:
			for seat in [0, 1]:
				await _case(weapon, pow, seat)
	quit()


func _case(weapon: String, pow: bool, seat: int) -> void:
	var name := "%s-%s-ghe%d" % [weapon.trim_prefix("weapon_"), "pow" if pow else "thuong", seat + 1]
	DirAccess.make_dir_recursive_absolute("%s/%s" % [out_dir, name])
	var pilot := Catalog.starter(0)
	pilot.weapon = weapon
	var other := Catalog.starter(0)
	other.weapon = weapon
	var arena = load("res://battle/arena.tscn").instantiate()
	arena.map_id = Maps.Id.RAINBOW
	arena.duel_items_enabled = false
	arena.fighter_loadouts.assign([pilot, other])
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	var state: Rules = arena.match_state
	state.active = seat
	arena._sync_turn_intro()
	arena.intro_remaining = 0.0
	if pow:
		state.rage[seat] = Rules.MAX_RAGE
		arena._toggle_rage()
	arena.angle = 45.0
	for i in 30:
		_step(arena, seat)
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	var time := 0.0
	var released := false
	var fire_time := 0.0
	for beat: Array in BEATS:
		var target: float = beat[2] if beat[1] == "draw" else RELEASE + beat[2]
		while time + 1e-6 < target:
			if not released and time + 1e-6 >= RELEASE:
				arena._release_charge(arena.ChargeSource.KEYBOARD)
				released = true
			_step(arena, seat)
			time += Rules.STEP
		if beat[1] == "fire" and not released:
			arena._release_charge(arena.ChargeSource.KEYBOARD)
			released = true
		arena.queue_redraw()
		var image := await _grab()
		var feet: Vector2 = arena.rigs[seat].visual_feet(state.feet[seat])
		var screen: Vector2 = (feet + arena.position) * 2.0
		var facing: float = state.facing[seat]
		var origin := Vector2(CLOSE_FEET.x if facing > 0 else CLOSE.x - CLOSE_FEET.x, CLOSE_FEET.y)
		var region := Rect2i(Vector2i((screen - origin * 2.0).round()), Vector2i(CLOSE * 2.0))
		var close := image.get_region(region)
		close.resize(int(CLOSE.x * 4), int(CLOSE.y * 4), Image.INTERPOLATE_LANCZOS)
		close.save_png("%s/%s/%s-can.png" % [out_dir, name, beat[0]])
		if not only_slim:
			image.save_png("%s/%s/%s-1920.png" % [out_dir, name, beat[0]])
		print("Saved ", name, " ", beat[0])
	if seat == 0 and not pow and not only_slim:
		# One genuine 960 frame of the kneel with the HUD, the HP bar and the aim gauge.
		arena.queue_free()
		await process_frame
		await _hud_960(weapon, name)
		return
	arena.queue_free()
	await process_frame


func _hud_960(weapon: String, name: String) -> void:
	root.size = Vector2i(960, 540)
	var pilot := Catalog.starter(0)
	pilot.weapon = weapon
	var arena = load("res://battle/arena.tscn").instantiate()
	arena.map_id = Maps.Id.RAINBOW
	arena.duel_items_enabled = false
	arena.fighter_loadouts.assign([pilot, pilot.duplicate(true)])
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.match_state.active = 0
	arena._sync_turn_intro()
	arena.intro_remaining = 0.0
	arena.angle = 45.0
	for i in 30:
		_step(arena, 0)
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	for i in roundi(0.62 / Rules.STEP):
		_step(arena, 0)
	arena.queue_redraw()
	var image := await _grab()
	image.save_png("%s/%s/hud-960.png" % [out_dir, name])
	arena.queue_free()
	await process_frame
	root.size = Vector2i(1920, 1080)


func _step(arena, seat: int) -> void:
	arena._physics_process(Rules.STEP)
	var feet: Vector2 = arena.match_state.feet[seat]
	arena.camera_center = arena._clamp_center(feet + Vector2(arena.match_state.facing[seat] * 150.0, -40.0))
	arena._apply_camera()
