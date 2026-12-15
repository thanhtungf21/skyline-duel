extends SceneTree

## SD-11 Nimbus acceptance: the weapon-rank circle on every avatar frame (bag, character card, shop,
## Challenge and Duel seats) at +5, +9 and +12, at 960×540 and 640×360. The real screens draw it: the
## script only saves a profile with the worn weapon at that level into the capture's own data folder.
## Writes <frame>-<width>-<level>.png. Run with tools/capture-script.sh res://tools/captures/sd11_nimbus.gd [output-dir].
const Profile = preload("res://equipment/profile.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const GearRank = preload("res://equipment/gear_rank.gd")

const LEVELS := [5, 9, 12]
const PAGES := {"tui": "bag", "nhan-vat": "person", "cua-hang": "shop"}
const SEATS := {"ghe-lon": 0, "ghe-nho": 2}

var out: String


func _initialize() -> void:
	_main.call_deferred()


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout
	await RenderingServer.frame_post_draw


func _set_level(level: int) -> void:
	var change := func(data: Dictionary) -> Error:
		var record := Profile.item_record(data, Profile.loadout(data).weapon)
		record.enhance_level = level
		record.enhance_xp = Stones.LEVEL_XP[level]
		return OK
	assert(Profile.update(change) == OK)
	var profile := Profile.load_profile()
	assert(GearRank.tier_of(profile, Profile.loadout(profile)) == GearRank.tier_for(level))


func _save(name: String) -> void:
	root.get_texture().get_image().save_png(out.path_join(name + ".png"))


func _main() -> void:
	out = OS.get_cmdline_user_args()[0]
	for width in [960, 640]:
		root.size = Vector2i(width, width * 9 / 16)
		for level in LEVELS:
			_set_level(level)
			for key in PAGES:
				var lobby: Control = load("res://ui/lobby.tscn").instantiate()
				root.add_child(lobby)
				await _wait(0.2)
				lobby.player_menu.open_from_dock(PAGES[key])
				await _wait(0.6)
				_save("%s-%d-%d" % [key, width, level])
				lobby.queue_free()
				await _wait(0.05)
			for key in SEATS:
				var hub: Control = load("res://ui/hub.tscn").instantiate()
				hub.mode = SEATS[key]
				root.add_child(hub)
				await _wait(0.6)
				_save("%s-%d-%d" % [key, width, level])
				hub.queue_free()
				await _wait(0.05)
	quit()
