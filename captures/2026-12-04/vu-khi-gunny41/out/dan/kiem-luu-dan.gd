extends SceneTree
## Grenade preview in a real match: normal/Pow × normal/reduced motion, one bullet each, with impact.
## Run: tools/capture-script.sh res://captures/2026-12-04/vu-khi-gunny41/out/dan/kiem-luu-dan.gd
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


func step(n):
	arena.set_physics_process(true)
	for i in n: await physics_frame
	arena.set_physics_process(false)


func capture(name):
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		arena.queue_redraw()
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + name + "-%d.png" % size.x))
	root.size = Vector2i(960, 540)


func run():
	root.size = Vector2i(960, 540)
	var img = Image.load_from_file(ProjectSettings.globalize_path(OUT + "luu-dan.png"))
	var tex = ImageTexture.create_from_image(img.get_region(Rect2i(510, 225, 515, 595)))
	for reduced in [false, true]:
		for use_pow in [false, true]:
			Rig.reduced_motion = reduced
			arena = load("res://battle/skyport.tscn").instantiate()
			arena.set_script(load(OUT + "luu-dan-arena.gd"))
			arena.map_id = 1
			arena.fair_mode = false
			var first = Catalog.starter()
			first.weapon = "weapon_grenade"
			arena.fighter_loadouts.append(first)
			arena.fighter_loadouts.append(Catalog.starter(1))
			arena.preview_projectile = tex
			root.add_child(arena)
			await process_frame
			arena.set_physics_process(false)
			arena.match_state.wind = 0.0
			arena.match_state.active = 0
			if use_pow:
				arena.match_state.rage[0] = Rules.MAX_RAGE
				arena.match_state.rage_armed = true
			arena._snap_camera()
			arena.angle = 45.0
			arena._start_charge(arena.ChargeSource.BUTTON)
			arena.power = 0.45
			arena._release_charge(arena.ChargeSource.BUTTON)
			var suffix = ("giam" if reduced else "thuong") + ("-pow" if use_pow else "")
			await step(30)
			await capture("luu-dan-thu-grenade-" + suffix + "-bay")
			var flights: int = arena.match_state.flights.size()
			check(arena._volley_weapon() == "grenade", suffix + " volley weapon is grenade")
			check(flights == 1, suffix + " one grenade in flight (got %d)" % flights)
			check(arena.preview_drawn == flights, suffix + " preview drew the grenade (%d/%d)" % [arena.preview_drawn, flights])
			arena.set_physics_process(true)
			for i in 400:
				await physics_frame
				if not arena.blasts.is_empty(): break
			arena.set_physics_process(false)
			check(arena.blasts.size() == 1 and arena.blasts[0].get("id", "") == "grenade",
				suffix + " one grenade impact (got %d)" % arena.blasts.size())
			await capture("luu-dan-thu-grenade-" + suffix + "-cham")
			arena.queue_free()
			await process_frame
	Rig.reduced_motion = false
	print("RESULT failures=%d" % failures)
	quit(1 if failures else 0)
