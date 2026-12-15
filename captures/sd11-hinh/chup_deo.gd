extends SceneTree

## Nháp vị trí và cỡ Sấm Sét đeo lưng: đổi WeaponArt.fit lúc chạy, không sửa dữ liệu.
const Arena = preload("res://battle/wind_temple.tscn")
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")
const WeaponArt = preload("res://equipment/battle_weapon_art.gd")
const ZOOM := 4
const VARIANTS := {
	"v0-hien-tai": {},
	"v1-to-1-3": {"size": 36.0},
	"v2-to-1-3-doc-lung": {"size": 36.0, "mount_turn": -2.75, "mount_shift": Vector2(-3.0, 1.0)},
	"v3-to-1-45-cheo": {"size": 40.0, "mount_turn": -2.45, "mount_shift": Vector2(-3.0, 0.0)},
}

var out := ""


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	out = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(960, 540)
	Rig.reduced_motion = true
	var base: Dictionary = WeaponArt.fit.lightning.duplicate()
	for key: String in VARIANTS:
		WeaponArt.fit.lightning = base.duplicate()
		WeaponArt.fit.lightning.merge(VARIANTS[key], true)
		var arena = Arena.instantiate()
		arena.map_id = 1
		var a := Catalog.starter()
		a.weapon = "weapon_lightning"
		var b := Catalog.starter(1)
		b.weapon = "weapon_lightning"
		b.frame = "female"
		b.hair = "hair_bob"
		var list: Array[Dictionary] = [a, b]
		arena.fighter_loadouts = list
		root.add_child(arena)
		await process_frame
		var s: Rules = arena.match_state
		for i in 2:
			var x := 420.0 if i == 0 else 540.0
			s.feet[i] = Vector2(x, s._ground_below(x, -INF))
		s.facing[0] = 1.0
		s.facing[1] = -1.0
		arena._look_at_point((s.feet[0] + s.feet[1]) * 0.5)
		for f in 20:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var canvas: Transform2D = arena.get_global_transform_with_canvas()
		var row := Image.create(180 * ZOOM, 90 * ZOOM, false, image.get_format())
		for seat in 2:
			var feet: Vector2 = canvas * Vector2(s.feet[seat])
			var part := image.get_region(Rect2i(Vector2i(feet) - Vector2i(45, 75), Vector2i(90, 90)))
			part.resize(90 * ZOOM, 90 * ZOOM, Image.INTERPOLATE_NEAREST)
			row.blit_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), Vector2i(seat * 90 * ZOOM, 0))
		row.save_png("%s/%s.png" % [out, key])
		print("Saved ", key)
		arena.queue_free()
		await process_frame
	quit()
