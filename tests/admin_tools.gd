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
	_check_bag()
	_check_panel()
	_check_archived_record()
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	if not failed:
		print("PASS: admin balances, level, stat bonus, stones, enhancement, bag give, delete and enhance steps, panel")
	quit(int(failed))


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)


## SD-11 MB-22 A3: an id the catalog no longer defines stands for an archived item (tests never name a real
## archived id). Its record stays in the profile with its instance, but no list shows it and no slot wears it.
func _check_archived_record() -> void:
	var id := "retired_fixture_hat"
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.items.append({"instance_id": "retired-fixture", "item_id": id})
		for saved in data.loadouts:
			if saved is Dictionary and saved.get("id") == data.active_loadout_id and saved.get("slots") is Dictionary:
				saved.slots.hat = "retired-fixture"
		return OK) == OK, "A profile can hold a record the catalog no longer defines")
	var profile := Profile.load_profile()
	_check(Profile.item_record(profile, id).get("instance_id") == "retired-fixture" and Profile.owned_count(profile, id) == 1,
		"An archived record keeps its instance after loading")
	_check(not Profile.loadout(profile).has("hat"), "A slot that wore an archived item falls back to empty")
	_check(Admin.bag_entries(profile).all(func(entry: Dictionary) -> bool: return entry.id != id)
		and id not in Admin.forgeable_items(profile)
		and Admin.catalog_entries().all(func(entry: Dictionary) -> bool: return entry.id != id),
		"The admin bag, the send list and the Workshop list skip an archived item")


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
	_check(items.has("weapon_lightning"), "The standard weapon is listed for enhancement")
	_check(Admin.set_enhance_level("weapon_lightning", 12) == OK
		and Economy.weapon_level(Profile.load_profile(), Catalog.item("weapon_lightning")) == 12,
		"The weapon enhancement level can be set to +12")
	_check(Admin.set_enhance_level("weapon_lightning", 13) != OK, "Weapons stop at +12")
	var armor := items.filter(func(item: String) -> bool: return Catalog.item(item).get("slot_type") != "weapon")
	if not armor.is_empty():
		_check(Admin.set_enhance_level(armor[0], 13) != OK and Admin.set_enhance_level(armor[0], 12) == OK,
			"Hats and shirts stop at +12")


func _check_bag() -> void:
	var catalog := Admin.catalog_entries()
	var ids := catalog.map(func(entry: Dictionary) -> String: return entry.id)
	_check(catalog.size() > 60 and ids.has("hat_captain") and ids.has("stone_luck_5") and ids.has("charm_protect")
		and ids.has("card_gender") and ids.has("outfit_male_pilot") and ids.has("piece_outfit_male_pilot_pants"),
		"The send list holds equipment, Set pieces, stones, charms, boxes and cards")
	# Archived items (SD-11 MB-22 A3) left the catalog, so every gear entry must resolve to a catalog item.
	_check(ids.size() == ids.duplicate().size() and catalog.all(func(entry: Dictionary) -> bool:
		return entry.kind == "stack" or not Catalog.item(entry.id).is_empty()), "Hidden items stay out of the send list")
	_check(Admin.group_of("hat_captain") == "Mũ" and Admin.group_of("stone_luck_2") == "Đá"
		and Admin.group_of("charm_protect") == "Bùa" and Admin.group_of("box_lucky") == "Hòm"
		and Admin.group_of("card_gender") == "Thẻ" and Admin.group_of("nope") == "", "Items sort into filter groups")

	var held := Admin.bag_entries(Profile.load_profile()).map(func(entry: Dictionary) -> String: return entry.id)
	var gear := catalog.filter(func(entry: Dictionary) -> bool: return entry.kind == "gear" and entry.id not in held)
	_check(not gear.is_empty(), "Some equipment is not owned yet")
	var gift: String = gear[0].id
	var logged := _admin_entries()
	_check(Admin.give_item(gift, 5) == OK and Profile.owned_count(Profile.load_profile(), gift) == 1,
		"Sending equipment adds exactly one record whatever the amount")
	_check(Admin.give_item(gift, 1) == ERR_ALREADY_EXISTS and Profile.owned_count(Profile.load_profile(), gift) == 1,
		"Equipment already owned is refused")
	_check(_admin_entries() == logged + 1, "A send leaves one ledger entry")
	var before := Stones.count(Profile.load_profile(), "stone_luck_2")
	_check(Admin.give_item("stone_luck_2", 5) == OK and Stones.count(Profile.load_profile(), "stone_luck_2") == before + 5,
		"Sending a stackable adds the amount")
	_check(Admin.give_item("nope", 1) == ERR_INVALID_PARAMETER and Admin.give_item("stone_luck_2", 0) != OK,
		"Unknown items and empty amounts are refused")

	_check(Profile.regranted(Profile.load_profile(), "hair_bob") and not Profile.regranted(Profile.load_profile(), "shirt_pilot"),
		"Items the profile grants on load are told apart")
	_check(Admin.remove_item("hair_bob", 1) == ERR_LOCKED and Profile.owned_count(Profile.load_profile(), "hair_bob") == 1,
		"A regranted item cannot be deleted")
	_check(Admin.remove_item(gift, 1) == OK and Profile.owned_count(Profile.load_profile(), gift) == 0,
		"Deleting equipment removes its record")
	_check(Admin.remove_item(gift, 1) == ERR_DOES_NOT_EXIST, "Deleting equipment that is gone is refused")
	before = Stones.count(Profile.load_profile(), "stone_luck_2")
	_check(Admin.remove_item("stone_luck_2", 3) == OK and Stones.count(Profile.load_profile(), "stone_luck_2") == before - 3,
		"Deleting a stackable lowers the count")
	_check(Admin.remove_item("stone_luck_2", 999) == OK and Stones.count(Profile.load_profile(), "stone_luck_2") == 0
		and Admin.remove_item("stone_luck_2", 1) == ERR_DOES_NOT_EXIST, "Stacks stop at 0 and an empty stack is refused")
	# New profiles start bare-headed in the NV0e base (SD-11 MB-22 Q6), so put Short hair on first.
	var worn := Profile.loadout(Profile.load_profile())
	worn.hair = "hair_short"
	_check(Profile.save_loadout(Profile.load_profile(), worn) == OK
		and Profile.loadout(Profile.load_profile()).get("hair") == "hair_short", "The profile wears Short hair")
	_check(Admin.remove_item("hair_short", 1) == OK and Profile.loadout(Profile.load_profile()).get("hair") != "hair_short",
		"Deleting a worn item takes it off the saved loadout")

	_check(Admin.set_enhance_level("weapon_lightning", 5) == OK and Admin.step_enhance_level("weapon_lightning", 1) == OK
		and Economy.weapon_level(Profile.load_profile(), Catalog.item("weapon_lightning")) == 6, "A step raises the level by one")
	_check(Admin.step_enhance_level("weapon_lightning", -2) == OK
		and Economy.weapon_level(Profile.load_profile(), Catalog.item("weapon_lightning")) == 4, "A step can lower the level")
	_check(Admin.set_enhance_level("weapon_lightning", 0) == OK and Admin.step_enhance_level("weapon_lightning", -1) == ERR_PARAMETER_RANGE_ERROR,
		"Steps stop at +0")
	_check(Admin.set_enhance_level("weapon_lightning", 12) == OK and Admin.step_enhance_level("weapon_lightning", 1) == ERR_PARAMETER_RANGE_ERROR,
		"Steps stop at the maximum")
	_check(Admin.step_enhance_level("stone_luck_2", 1) != OK, "Only equipment has an enhancement level")
	var standard := Admin.bag_entries(Profile.load_profile()).filter(func(entry: Dictionary) -> bool: return entry.id == "weapon_lightning")
	_check(not standard.is_empty() and standard[0].level == 12 and standard[0].max_level == 12 and standard[0].equipped,
		"The bag scan reports level, maximum and worn state")
	Admin.set_enhance_level("weapon_lightning", 0)


func _check_panel() -> void:
	var panel := preload("res://ui/admin_panel.gd").new()
	root.add_child(panel)
	_check(panel.summary.text.contains("Vàng") and panel.bag_list.item_count > 0, "The panel reads the profile")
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
	_check(panel.profile_tab.visible and not panel.bag_tab.visible, "The panel opens on the profile tab")
	panel._set_tab(1)
	_check(panel.bag_tab.visible and not panel.profile_tab.visible and panel.bag_mode == panel.MODE_GIVE
		and panel.bag_list.item_count > 60, "The bag tab opens on the send list")
	panel.bag_search.text = "bach ho"
	panel._rebuild_list()
	_check(panel.bag_list.item_count == 5, "The search ignores accents and case (found %d)" % panel.bag_list.item_count)
	panel.bag_search.text = "zzz"
	panel._rebuild_list()
	_check(panel.bag_list.item_count == 0 and panel.bag_empty.text != "", "No match shows an empty note")
	panel.bag_search.text = ""
	panel.bag_group.select(Admin.GROUPS.find("Bùa"))
	panel._rebuild_list()
	_check(panel.bag_list.item_count == 4, "The group filter narrows the list")
	panel.bag_group.select(0)
	panel._rebuild_list()
	panel._select("stone_luck_3")
	var luck := Stones.count(Profile.load_profile(), "stone_luck_3")
	panel.bag_qty.value = 7
	panel._do_action()
	_check(Stones.count(Profile.load_profile(), "stone_luck_3") == luck + 7 and panel.status.text.begins_with("Đã gửi"),
		"The Send button puts the chosen amount in the bag")
	panel._select("hat_captain")
	_check(panel.bag_action.disabled, "Equipment already in the bag cannot be sent again")

	panel._set_mode(panel.MODE_REMOVE)
	panel._select("stone_luck_3")
	panel.bag_qty.value = 4
	panel._do_action()
	_check(Stones.count(Profile.load_profile(), "stone_luck_3") == luck + 7 and panel.bag_action.text == "Bấm lại để xóa",
		"The first Delete press only arms the delete")
	panel._select("stone_luck_4")
	_check(panel.armed_id == "" and panel.bag_action.text != "Bấm lại để xóa", "Choosing another item disarms the delete")
	panel._select("stone_luck_3")
	panel.bag_qty.value = 4
	panel._do_action()
	panel._do_action()
	_check(Stones.count(Profile.load_profile(), "stone_luck_3") == luck + 3 and panel.status.text.begins_with("Đã xóa"),
		"The second Delete press removes the chosen amount")
	panel._select("hair_bob")
	_check(panel.bag_action.disabled and panel.bag_info.text.contains("Tự cấp lại"), "A regranted item cannot be deleted from the panel")

	panel._set_mode(panel.MODE_ENHANCE)
	_check(panel.bag_list.item_count > 0 and not panel.bag_list.get_item_text(0).is_empty(), "The enhance list holds enhanceable equipment")
	panel._select("weapon_lightning")
	panel.enhance_level.value = 4
	panel._do_action()
	_check(Economy.weapon_level(Profile.load_profile(), Catalog.item("weapon_lightning")) == 4, "Set level writes the chosen level")
	panel._step(1)
	_check(Economy.weapon_level(Profile.load_profile(), Catalog.item("weapon_lightning")) == 5, "The + button raises one level")
	panel._step(-1)
	panel._step(-1)
	_check(Economy.weapon_level(Profile.load_profile(), Catalog.item("weapon_lightning")) == 3, "The − button lowers one level")
	Admin.set_enhance_level("weapon_lightning", 0)
	panel._set_tab(0)
	panel.supply_picker.select(Admin.supplies().find("chest_fortune"))
	panel.supply_amount.value = 3
	var chests := Stones.count(Profile.load_profile(), "chest_fortune")
	panel._apply_supply()
	_check(Stones.count(Profile.load_profile(), "chest_fortune") == chests + 3, "The panel adds chests")
	panel.queue_free()
