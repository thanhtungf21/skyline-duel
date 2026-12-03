extends SceneTree

## SD-13 LV-1: level table, experience curve, max HP and the duel experience formula. Run with:
## godot --headless --path . --script res://tests/character_level.gd

const Level = preload("res://equipment/character_level.gd")
const Profile = preload("res://equipment/profile.gd")

var failed := false


func _initialize() -> void:
	_check_table()
	_check_experience_curve()
	_check_duel_xp()
	_check_profile()
	if not failed:
		print("PASS: level table, experience curve, max HP, duel experience, profile v3")
	quit(int(failed))


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)


func _check_table() -> void:
	_check(Level.BASE_HP.size() == Level.MAX_LEVEL, "The HP table has one row per level")
	_check(Level.base_hp(1) == 500 and Level.base_hp(10) == 1450 and Level.base_hp(20) == 2450
		and Level.base_hp(30) == 3700 and Level.base_hp(50) == 5650, "Base HP follows the DDTank table (L1)")
	var rising := true
	for index in range(1, Level.BASE_HP.size()):
		rising = rising and Level.BASE_HP[index] > Level.BASE_HP[index - 1]
	_check(rising, "Base HP rises every level")
	_check(Level.base_hp(0) == 500 and Level.base_hp(99) == 5650, "Out-of-range levels clamp to 1–50")
	_check(Level.max_hp(1, 275) == 527 and Level.max_hp(50, 429) == 5692 and Level.max_hp(1, -40) == 500,
		"Max HP adds one point per 10 Defence")


func _check_experience_curve() -> void:
	_check(Level.xp_to_next(1) == 4 and Level.xp_to_next(10) == 108 and Level.xp_to_next(49) == 1905
		and Level.xp_to_next(50) == 0, "Experience to the next level follows 3.6L + 0.72L² (L2)")
	_check(Level.xp_for_level(1) == 0 and Level.xp_for_level(10) == 367 and Level.xp_for_level(50) == 33516,
		"Cumulative experience matches the plan table")
	_check(Level.level_for_xp(0) == 1 and Level.level_for_xp(3) == 1 and Level.level_for_xp(4) == 2
		and Level.level_for_xp(366) == 9 and Level.level_for_xp(367) == 10, "Levels start exactly at their threshold")
	_check(Level.level_for_xp(33516) == 50 and Level.level_for_xp(10_000_000) == 50, "Level 50 is the cap")
	_check(Level.progress(370) == Vector2i(3, 108) and Level.progress(40000) == Vector2i(40000 - 33516, 0),
		"Progress reports experience inside the level and the level's need")


func _check_duel_xp() -> void:
	_check(Level.duel_xp(true, 1000, 1, 10, 10) == 32 and Level.duel_xp(false, 600, 0, 10, 10) == 6,
		"Duel experience matches the plan examples at level 10")
	_check(Level.duel_xp(true, 1000, 1, 30, 30) == 95 and Level.duel_xp(false, 600, 0, 30, 30) == 17,
		"Duel experience matches the plan examples at level 30")
	_check(Level.duel_xp(true, 1000, 1, 20, 20) == 63, "A level 20 win with one knockout gives 63 like DDTank")
	_check(Level.duel_xp(false, 0, 0, 10, 10) == 1, "A loss without damage still gives 1")
	_check(Level.duel_xp(false, 99999, 0, 1, 1) == 1, "Counted damage stops at 300 × opponent level")
	_check(Level.duel_xp(false, 600, 0, 10, 14) == Level.duel_xp(false, 600, 0, 14, 14),
		"Four levels up gives no upset bonus")
	_check(Level.duel_xp(false, 600, 0, 10, 15) == ceili(0.6 * 15 * 0.9) + 20 * 5,
		"Five or more levels up adds 20 per level of the gap (L7)")


func _check_profile() -> void:
	var legacy := Profile._upgrade({"schema_version": 2, "active_loadout_id": "default", "items": [], "loadouts": [],
		"wallet": Profile.STARTING_WALLET.duplicate(), "ledger": [], "glass_shards": 0,
		"outfits_granted": true, "basic_weapons_granted": true})
	_check(int(legacy.schema_version) == Profile.VERSION and legacy.xp == 0 and Profile.character_level(legacy) == 1,
		"A v2 profile upgrades to v3 at level 1 with 0 experience")
	_check(Profile._is_supported(legacy), "An upgraded v3 profile passes validation")
	var broken := legacy.duplicate(true)
	broken.xp = -5
	_check(not Profile._is_supported(broken), "Negative experience is rejected")
	legacy.xp = 2462
	_check(Profile.character_level(legacy) == 20, "The profile level is derived from stored experience")
