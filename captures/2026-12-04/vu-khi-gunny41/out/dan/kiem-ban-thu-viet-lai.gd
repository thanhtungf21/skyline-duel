extends SceneTree
## Review items 1-2: the previews draw only their own flights; every other flight stays with
## the production _draw_projectile (no plane on normal/Nuclear shots, no invisible bullets).
## Run: tools/capture-script.sh res://captures/2026-12-04/vu-khi-gunny41/out/dan/kiem-ban-thu-viet-lai.gd
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")
const OUT = "res://captures/2026-12-04/vu-khi-gunny41/out/dan/"
var arena
var failures := 0


func _initialize(): call_deferred("run")


func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1


func start(script: String, weapon: String) -> void:
	arena = load("res://battle/skyport.tscn").instantiate()
	arena.set_script(load(OUT + script))
	arena.map_id = 1
	arena.fair_mode = false
	var first = Catalog.starter()
	if weapon != "":
		first.weapon = weapon
	arena.fighter_loadouts.append(first)
	arena.fighter_loadouts.append(Catalog.starter(1))
	var blank := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	var tex := ImageTexture.create_from_image(blank)
	if script == "luu-dan-arena.gd":
		arena.preview_projectile = tex
	else:
		arena.preview_ice = tex
		arena.preview_wind = tex
	root.add_child(arena)
	await process_frame
	arena.match_state.wind = 0.0
	arena.match_state.active = 0
	arena._snap_camera()


## Fires with an optional item, then returns [flights, drawn by preview] for a frame in flight.
func shoot(item: int) -> Array:
	if item >= 0:
		arena._toggle_item(item)
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.BUTTON)
	arena.power = 0.45
	arena._release_charge(arena.ChargeSource.BUTTON)
	for i in 30: await physics_frame
	arena.set_physics_process(false)
	arena.preview_drawn = -1
	arena.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	return [arena.match_state.flights.size(), arena.preview_drawn]


func finish() -> void:
	arena.queue_free()
	await process_frame


func case(script: String, weapon: String, item: int, ammo: int, own: bool, label: String) -> void:
	await start(script, weapon)
	if item >= 0:
		arena._toggle_item(item)
		if arena.match_state.ammo != ammo:
			print("SKIP %s (item not available here)" % label)
			await finish()
			return
		arena._toggle_item(item)
	var got: Array = await shoot(item)
	check(got[0] > 0, label + " has flights (%d)" % got[0])
	check(arena.match_state.phase == Rules.Phase.FLIGHT, label + " still in flight when drawn")
	var expected: int = got[0] if own else 0
	check(got[1] == expected, label + " preview drew %d of %d (want %d)" % [got[1], got[0], expected])
	await finish()


func run():
	root.size = Vector2i(960, 540)
	for reduced in [false, true]:
		Rig.reduced_motion = reduced
		var mode := " [giam]" if reduced else " [thuong]"
		await case("bang-bay-chat-lieu-arena.gd", "", Rules.Item.FREEZE, Rules.Ammo.FREEZE, true, "Bang-Bay: Freeze" + mode)
		await case("bang-bay-chat-lieu-arena.gd", "", Rules.Item.TELEPORT, Rules.Ammo.TELEPORT, true, "Bang-Bay: Teleport" + mode)
		await case("bang-bay-chat-lieu-arena.gd", "", -1, Rules.Ammo.NORMAL, false, "Bang-Bay: normal shot" + mode)
		await case("bang-bay-chat-lieu-arena.gd", "", Rules.Item.NUCLEAR, Rules.Ammo.NUCLEAR, false, "Bang-Bay: Nuclear" + mode)
		await case("luu-dan-arena.gd", "weapon_grenade", -1, Rules.Ammo.NORMAL, true, "Luu Dan: grenade" + mode)
		await case("luu-dan-arena.gd", "weapon_grenade", Rules.Item.FREEZE, Rules.Ammo.FREEZE, false, "Luu Dan: grenade + Freeze" + mode)
		await case("luu-dan-arena.gd", "weapon_cannon", -1, Rules.Ammo.NORMAL, false, "Luu Dan: cannon" + mode)
	Rig.reduced_motion = false
	print("RESULT failures=%d" % failures)
	quit(1 if failures else 0)
