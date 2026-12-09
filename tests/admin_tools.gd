extends SceneTree

## SD-14: admin edits on an isolated local profile. Run with:
## godot --headless --path . --script res://tests/admin_tools.gd

const Admin = preload("res://equipment/admin_tools.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Level = preload("res://equipment/character_level.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Catalog = preload("res://equipment/catalog.gd")

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Admin/%s" % Profile.new_id())
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir())
	_check(Admin.enabled(), "Headless test runs count as a debug build")
	_check_balances()
	_check_level()
	_check_stats()
	_check_stones_and_enhance()
	_check_panel()
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	if not failed:
		print("PASS: admin balances, level, stat bonus, stones, enhancement, panel")
	quit(int(failed))


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)


func _admin_entries() -> int:
	return Profile.load_profile().ledger.filter(func(entry: Dictionary) -> bool:
		return entry.get("operation") == "admin_adjust").size()


func _check_balances() -> void:
	var gold := Economy.balance(Profile.load_profile(), "gold")
	_check(Admin.adjust_balance("gold", 100000) == OK
		and Economy.balance(Profile.load_profile(), "gold") == gold + 100000, "Adding Gold credits the wallet")
	_check(Admin.adjust_balance("premium", -5) == OK and Economy.balance(Profile.load_profile(), "premium") == 0,
		"Subtracting stops at 0")
	_check(Admin.adjust_balance("glass_shards", 7) == OK and int(Profile.load_profile().glass_shards) >= 7,
		"Glass shards can be adjusted")
	_check(Admin.adjust_balance("gems", 5) == ERR_INVALID_PARAMETER and Admin.adjust_balance("gold", 0) != OK,
		"Unknown balances and zero changes are refused")
	_check(_admin_entries() == 3, "Each accepted edit leaves one admin_adjust ledger entry")
	_check(Admin.set_balance("bound", 123456) == OK and Economy.balance(Profile.load_profile(), "bound") == 123456,
		"Setting a balance writes the exact amount")
	_check(Admin.set_balance("gold", -1) != OK and Admin.set_balance("gems", 1) != OK,
		"Negative amounts and unknown balances are refused")
	_check(Admin.max_balances() == OK, "Max balances saves")
	var maxed := Profile.load_profile()
	_check(Economy.balance(maxed, "gold") == Profile.MAX_BALANCE and Economy.balance(maxed, "premium") == Profile.MAX_BALANCE
		and Economy.balance(maxed, "bound") == Profile.MAX_BALANCE and int(maxed.glass_shards) == Profile.MAX_BALANCE,
		"Max balances fills every currency")
	_check(Admin.adjust_balance("gold", 5) == OK and Economy.balance(Profile.load_profile(), "gold") == Profile.MAX_BALANCE,
		"Adding past the cap stops at MAX_BALANCE")
	for key: String in Admin.BALANCES:
		Admin.set_balance(key, 1000)


func _check_level() -> void:
	_check(Admin.set_level(20) == OK and Profile.character_level(Profile.load_profile()) == 20
		and int(Profile.load_profile().xp) == Level.xp_for_level(20), "Setting a level puts the profile at its start")
	_check(Admin.add_xp(Level.xp_to_next(20)) == OK and Profile.character_level(Profile.load_profile()) == 21,
		"Adding experience levels up")
	_check(Admin.add_xp(-10_000_000) == OK and int(Profile.load_profile().xp) == 0, "Removing experience stops at 0")
	_check(Admin.set_level(0) != OK and Admin.set_level(51) != OK, "Levels outside 1–50 are refused")


func _check_stats() -> void:
	var gear := Profile.loadout(Profile.load_profile())
	var base := Economy.gear_stats(Profile.load_profile(), gear)
	_check(Admin.set_bonus_stats({"attack": 50, "defence": 200, "max_hp": 300, "luck": -4}) == OK,
		"The stat bonus saves")
	var boosted := Economy.gear_stats(Profile.load_profile(), gear)
	_check(boosted.attack == base.attack + 50 and boosted.defence == base.defence + 200
		and boosted.max_hp == base.max_hp + 300 and boosted.luck == base.luck, "The bonus adds on top of gear; negatives clamp to 0")
	var combat := Economy.weapon_combat(Profile.load_profile(), gear, 1)
	_check(combat.max_hp == Level.max_hp(1, boosted.defence) + boosted.max_hp, "The bonus reaches the match seat config")
	_check(Admin.set_bonus_stats({}) == OK and Economy.gear_stats(Profile.load_profile(), gear) == base,
		"Resetting the bonus restores gear-only stats")


func _check_stones_and_enhance() -> void:
	var id := Stones.key("enhance", 3)
	var before := Stones.count(Profile.load_profile(), id)
	_check(Admin.add_stones(id, 12) == OK and Stones.count(Profile.load_profile(), id) == before + 12, "Stones are added")
	_check(Admin.add_stones("stone_fake", 1) != OK, "Unknown stones are refused")
	var supplies := Admin.supplies()
	_check(supplies.has("charm_protect") and supplies.has("box_lucky") and supplies.has("chest_fortune")
		and supplies.has("key_fortune"), "Charms, the lucky box, the fortune chest and its key are listed")
	var keys := Stones.count(Profile.load_profile(), "key_fortune")
	_check(Admin.add_stones("key_fortune", 250) == OK and Stones.count(Profile.load_profile(), "key_fortune") == keys + 250,
		"Keys can be added past the charm cap")
	_check(Admin.add_stones("charm_protect", 500) == OK
		and Stones.count(Profile.load_profile(), "charm_protect") == Stones.MAX_CHARMS, "Charms stop at MAX_CHARMS")
	var items := Admin.forgeable_items(Profile.load_profile())
	_check(items.has("weapon_standard"), "The standard weapon is listed for enhancement")
	_check(Admin.set_enhance_level("weapon_standard", 12) == OK
		and Economy.weapon_level(Profile.load_profile(), Catalog.item("weapon_standard")) == 12,
		"The weapon enhancement level can be set to +12")
	_check(Admin.set_enhance_level("weapon_standard", 13) != OK, "Weapons stop at +12")
	var armor := items.filter(func(item: String) -> bool: return Catalog.item(item).get("slot_type") != "weapon")
	if not armor.is_empty():
		_check(Admin.set_enhance_level(armor[0], 13) != OK and Admin.set_enhance_level(armor[0], 12) == OK,
			"Hats and shirts stop at +12")


func _check_panel() -> void:
	var panel := preload("res://ui/admin_panel.gd").new()
	root.add_child(panel)
	_check(panel.summary.text.contains("Vàng") and panel.enhance_item.item_count > 0, "The panel reads the profile")
	panel.balance_picker.select(0)
	panel.balance_amount.value = 500
	var gold := Economy.balance(Profile.load_profile(), "gold")
	panel._apply_balance(1)
	_check(Economy.balance(Profile.load_profile(), "gold") == gold + 500 and panel.status.text.begins_with("Đã cộng"),
		"The panel's Add button credits the chosen balance")
	panel.balance_picker.select(1)
	panel.balance_amount.value = 777
	panel._set_balance()
	_check(Economy.balance(Profile.load_profile(), "premium") == 777, "The panel's Set button writes the exact amount")
	panel._add_quick(1000)
	_check(Economy.balance(Profile.load_profile(), "premium") == 1777, "Quick top-ups add to the chosen balance")
	panel.supply_picker.select(Admin.supplies().find("chest_fortune"))
	panel.supply_amount.value = 3
	var chests := Stones.count(Profile.load_profile(), "chest_fortune")
	panel._apply_supply()
	_check(Stones.count(Profile.load_profile(), "chest_fortune") == chests + 3, "The panel adds chests")
	panel.queue_free()
