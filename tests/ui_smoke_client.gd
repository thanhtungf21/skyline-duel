extends "res://tests/support/smoke_base.gd"

## Client smoke: everything outside a match. Profile migration and stones, armor kits, the lobby,
## thẻ Nhân vật, Túi, Xưởng, Cửa hàng, Tủ đồ and the Phòng chờ tabs, seats and weapons.
## Run after changing the lobby, bag, shop, wardrobe, workshop or room:
## godot --headless --path . --script res://tests/ui_smoke_client.gd
## Avatar art alone needs only `tests/avatar_stage.gd`; matches and the HUD are in `tests/ui_smoke_battle.gd`.


func _run() -> void:
	_check_profile_migration()
	_check_complete_armor_and_standard_styles()
	var opened: bool = await _open_main_scene()
	if not opened:
		return
	await _check_lobby()
	_check(is_instance_valid(current_scene) and current_scene.name == "Hub", "The arena entry opens the room")
	var room = current_scene
	_check(room.mode == 0 and room.mode_buttons[0].button_pressed, "The arena entry opens the Trận đơn tab")
	_check(room.selected_map == Maps.Id.WIND_TEMPLE, "A fresh room selects Wind Temple by default")
	_check(not room.map_buttons[Maps.Id.WIND_TEMPLE].visible and room.mystery.visible and room.map_title.text == "Bản đồ ngẫu nhiên",
		"Trận đơn hides the map choice and shows a random map")
	_check(not room.play_button.disabled and room.play_caption.text == "Ghép 1v1 · Bản đồ ngẫu nhiên",
		"A host alone can start Trận đơn")
	_check(not current_scene.fair_mode, "Actual stats are the default")
	_check(current_scene.fair_buttons[0].button_pressed and not current_scene.fair_buttons[1].button_pressed,
		"The first stat rule selects actual stats")
	await _mouse_click(current_scene.fair_buttons[1].get_global_rect().get_center())
	_check(current_scene.fair_mode and current_scene.fair_buttons[1].button_pressed
		and not current_scene.fair_buttons[0].button_pressed and current_scene.seat_cards[0].get_node("Meta").text.ends_with("1000 HP"), "The room can switch to fair stats")
	_check(current_scene.mode_buttons[0].button_pressed, "The stat rule does not change the mode tab")
	_check(current_scene.get("weapon_selectors") == null and current_scene.fighter_loadouts[0].get("weapon")
		== Profile.loadout(Profile.load_profile()).get("weapon"), "The room has no weapon picker and P1 takes the bag's weapon")
	await _mouse_click(current_scene.fair_buttons[0].get_global_rect().get_center())
	await _mouse_click(room.play_button.get_global_rect().get_center())
	_check(room.state.phase == Room.Phase.SEARCHING and room.play_button.text.begins_with("Hủy") and room.versus.visible
		and room.mode_buttons[2].disabled, "Bắt đầu in Trận đơn searches behind a Hủy button with a clock")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _frames(2)
	_check(current_scene == room and room.state.phase == Room.Phase.WAITING and room.play_button.text == "Bắt đầu",
		"Escape cancels the search and stays in the room")
	await _mouse_click(room.mode_buttons[2].get_global_rect().get_center())
	_check(room.mode == 2 and room.play_button.disabled and room.play_caption.text == "Chờ P2 chuẩn bị · 1/2 sẵn sàng",
		"Khiêu chiến waits for P2 and says so under Bắt đầu")
	await _mouse_click(room.map_buttons[Maps.Id.SKYTRAIN].get_global_rect().get_center())
	_check(room.room_subtitle.text == "1v1 cùng máy", "Khiêu chiến says it is 1v1 on one machine")
	var caption_rect: Rect2 = room.play_caption.get_rect()
	var gap: float = room.play_button.get_rect().position.x - caption_rect.end.x
	_check(gap >= 0.0 and gap <= 12.0 and caption_rect.position.y >= room.play_button.get_rect().position.y
		and caption_rect.end.y <= room.play_button.get_rect().end.y, "The blocking reason sits right beside Bắt đầu")
	_check(room.map_title.text == "Đoàn Tàu Mây", "Pointer selection updates the map briefing")
	_check(not room.map_buttons[Maps.Id.WIND_TEMPLE].button_pressed, "Only one map is selected")
	var train_button: Button = room.map_buttons[Maps.Id.SKYTRAIN]
	_check(room.map_buttons.size() == 2 and train_button.get_rect().end.y < room.info_rows[0].position.y,
		"Both map buttons fit above the room info")
	await _mouse_click(room.guest_ready_button.get_global_rect().get_center())
	_check(not room.play_button.disabled
		and room.guest_ready_button.text == "Đã chuẩn bị", "P2 Chuẩn bị unlocks Bắt đầu")
	_check(room.play_caption.text == "2/2 sẵn sàng · Đoàn Tàu Mây", "A ready P2 shows 2/2 and the map")
	room.map_buttons[Maps.Id.WIND_TEMPLE].grab_focus()
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await _frames(2)
	_check(room.map_title.text == "Đền Đỉnh Gió", "Keyboard selection updates the map briefing")
	_check(not room.state.ready[1] and room.toast.visible and room.play_button.disabled,
		"Changing the map asks P2 to confirm again")
	await _mouse_click(room.switch_team_button.get_global_rect().get_center())
	var seated: Array = room.seat_cards.filter(func(card: Panel) -> bool: return card.visible and card.get_meta("player") >= 0)
	_check(room.state.players() == [0, 1] and seated.size() == 2 and room.state.seat_of(0) == 0
		and Room.team_of(room.state.seat_of(1)) == 0, "Đổi đội moves P2 only, nobody is added or dropped")
	await _mouse_click(room.guest_ready_button.get_global_rect().get_center())
	_check(room.play_button.disabled and room.play_caption.text == "Đội Cam chưa có người", "An empty team blocks Bắt đầu")
	await _mouse_click(room.seat_cards[3].get_global_rect().get_center())
	_check(room.state.seat_of(1) == 3 and not room.state.ready[1], "Clicking an open seat moves P2 back to Đội Cam")
	_check_room_weapons(current_scene)
	if not failed:
		print("PASS: client — profile migration, stones, armor, lobby, player toolbar, shop, bag, wallet, workshop, wardrobe, room tabs, seats and weapons")


func _check_complete_armor_and_standard_styles() -> void:
	var profile := Profile._starter_profile()
	# SD-11 MB-22 Q3, Q5: the two NV1 shirts sell for 150 as single cosmetic items. Áo Chỉ huy left the shop
	# and was archived in A3, so no apparel offer may name an item the catalog no longer defines.
	var undefined_offers: Array = Catalog.DATA.data.offers.filter(func(entry: Dictionary) -> bool:
		return Shop.section_of(entry.item_id) == "apparel" and Catalog.item(entry.item_id).is_empty())
	_check(undefined_offers.is_empty(), "Every apparel offer names an item the catalog defines: %s" % [undefined_offers])
	for shirt: String in ["shirt_nv1_rider", "shirt_nv1_cheerleader"]:
		var price := Economy.price(Economy.Action.BUY, shirt)
		_check(price == 150 and Shop.section_of(shirt) == "apparel", "%s sells in Trang phục for 150 (Q5)" % shirt)
		var buyer := Profile._starter_profile()
		var count: int = buyer.items.size()
		buyer.wallet.bound = price - 1
		_check(Economy._transact(buyer, Economy.Action.BUY, shirt) != OK and buyer.items.size() == count,
			"An unaffordable %s grants nothing" % shirt)
		buyer.wallet.bound = price
		_check(Economy._transact(buyer, Economy.Action.BUY, shirt) == OK and buyer.wallet.bound == 0
			and buyer.items.size() == count + 1 and Profile.is_active(Profile.item_record(buyer, shirt))
			and Catalog.item_stats(shirt).is_empty(),
			"Buying %s grants the one cosmetic shirt, no pants, boots or stats" % shirt)
	# Legacy save: the Ống gió carried an upgrade and were worn; they retire and Sấm Sét inherits it.
	profile.items.append({"instance_id": "old-clay", "item_id": "weapon_clay", "enhance_level": 2, "composition": {"luck": 3}})
	profile.items.append({"instance_id": "old-standard", "item_id": "weapon_standard"})
	profile.loadouts[0].slots.weapon = "weapon_clay"
	profile.blowpipes_retired = false
	var migrated := Profile._upgrade(profile)
	var heir := Economy.upgrade_stats(migrated, {"weapon": "weapon_lightning"})
	_check(heir.attack == 0 and heir.luck == 30
		and Economy.weapon_level(migrated, Catalog.item("weapon_lightning")) == 2
		and Economy.weapon_combat(migrated, {"weapon": "weapon_lightning"}).damage == 266
		and Profile.item_record(migrated, "weapon_clay").is_empty()
		and Profile.item_record(migrated, "weapon_standard").is_empty()
		and migrated.loadouts[0].slots.weapon == "weapon_lightning",
		"The retired Ống gió hand their upgrade to Sấm Sét and leave the save")
	_check(Profile._upgrade(migrated.duplicate(true)) == migrated, "Retiring the Ống gió twice changes nothing")
	# Regression: Sấm Sét already composed in another family keeps it and takes the best rank per family.
	var composed := {"loadouts": [], "blowpipes_retired": false, "items": [
		{"instance_id": "basic-weapon_lightning", "item_id": "weapon_lightning", "composition": {"defence": 4, "luck": 1}},
		{"instance_id": "old-clay", "item_id": "weapon_clay", "enhance_level": 2, "composition": {"luck": 3}},
		{"instance_id": "old-brass", "item_id": "weapon_brass", "composition": {"luck": 2, "attack": 2}}]}
	Profile._retire_blowpipes(composed)
	var composed_heir := Profile.item_record(composed, "weapon_lightning")
	_check(composed_heir.get("composition", {}) == {"defence": 4, "luck": 3, "attack": 2},
		"Sấm Sét keeps a family only it had and takes the best rank per family from the Ống gió")
	var composed_again: Dictionary = composed.duplicate(true)
	composed_again.blowpipes_retired = false
	Profile._retire_blowpipes(composed_again)
	_check(composed_again.items == composed.items, "Retiring a composed Sấm Sét twice changes nothing")
	var xp_only := {"loadouts": [], "blowpipes_retired": false, "items": [
		{"instance_id": "basic-weapon_lightning", "item_id": "weapon_lightning", "composition": {"agility": 2}},
		{"instance_id": "old-clay", "item_id": "weapon_clay", "enhance_level": 3}]}
	Profile._retire_blowpipes(xp_only)
	_check(Profile.item_record(xp_only, "weapon_lightning").get("composition", {}) == {"agility": 2},
		"Ống gió with an upgrade but no Hợp thành leave the composition of Sấm Sét alone")
	for weapon: Dictionary in Catalog.options("weapon"):
		var expected := 225 if weapon.item_id == "weapon_cannon" else (230 if weapon.item_id in ["weapon_minotaur", "weapon_boomerang"] else 220)
		_check(Economy.weapon_damage(weapon, 0) == expected, "Base damage matches the Gunny baseline for %s" % weapon.name)
		# Special weapons (Búa Minotaur, Boomerang, from the chest) sit outside the WOW point budget.
		if not weapon.get("special", false):
			var base := Economy.weapon_attributes(weapon, 0)
			var last := Economy.weapon_attributes(weapon, 12)
			_check(base.attack + base.defence + base.agility + base.luck == 418
				and last.attack + last.defence + last.agility + last.luck == 650,
				"The basic weapon has the WOW point budget at +0 and +12")
	var cannon := Catalog.item("weapon_cannon")
	_check(Economy.weapon_damage(cannon, 1) == 248 and Economy.weapon_damage(cannon, 5) == 362,
		"Cannon enhancement rounds the final damage from its 225 baseline")
	var cannon_milestones := [
		{"attack": 275, "defence": 66, "agility": 44, "luck": 33},
		{"attack": 330, "defence": 79, "agility": 52, "luck": 39},
		{"attack": 330, "defence": 79, "agility": 52, "luck": 39},
		{"attack": 429, "defence": 102, "agility": 68, "luck": 51},
	]
	var milestone_levels := [7, 8, 11, 12]
	for i in milestone_levels.size():
		var level: int = milestone_levels[i]
		_check(Economy.weapon_attributes(cannon, level) == cannon_milestones[i],
			"All four Cannon attributes match the Gunny baseline at +%d" % level)


func _check_profile_migration() -> void:
	var legacy := {
		"schema_version": 1, "active_loadout_id": "default",
		"items": [
			# Ids the catalog no longer defines stand for archived items (SD-11 MB-22 A3).
			{"instance_id": "original-hat", "item_id": "retired_fixture_hat"},
			{"instance_id": "original-kit", "item_id": Economy.FORGE_ITEM},
			{"instance_id": "original-set", "item_id": "retired_fixture_set"},
		],
		"loadouts": [{"id": "default", "set_overlay": true, "frame": "female",
			"slots": {"hat": "original-hat", "shirt": "original-kit", "outfit": "original-set"}}],
	}
	var file := FileAccess.open(Profile.PATH, FileAccess.WRITE)
	if file == null:
		_check(false, "A v1 fixture can be written in the isolated profile directory")
		return
	file.store_string(JSON.stringify(legacy))
	file.close()
	var legacy_look := Profile.loadout(Profile.load_profile())
	_check(not legacy_look.has("hat") and not legacy_look.has("outfit") and legacy_look.frame == "female"
		and Catalog.wears_clothing_parts(legacy_look, Economy.FORGE_ITEM),
		"A v1 profile repairs its approved kit and drops unavailable attire from the active look")
	var unavailable := {"shirt": "retired_fixture_shirt", "hat": "retired_fixture_hat", "hair": "retired_fixture_hair",
		"weapon": "weapon_cannon"}
	# The front figure shows the NV0e base clothes; the battle model still falls back to the Pilot kit.
	var base_art := ProfileArt.look(Catalog.battle_look(unavailable))
	_check(Catalog.playable_loadout(unavailable) == {"weapon": "weapon_cannon"} and base_art.get("body") == 0
		and not Catalog.fitting_look(unavailable).has("shirt"),
		"An expired or retired outfit resolves to the compatible base art without equipping extra stats")
	_check(Economy.use_stone(Economy.StoneAction.ENHANCE, Economy.FORGE_ITEM, Stones.key("enhance", 1), "migration") == OK,
		"A wallet transaction migrates a v1 profile")
	var migrated := Profile.load_profile()
	_check(Profile.owned_count(migrated, "hair_bob") == 1
		and Profile.owned_count(migrated, "hair_tousled") == 1
		and Profile.owned_count(migrated, "hair_swept") == 0,
		"An existing profile receives Bob once and keeps Swept as a shop offer")
	_check(int(migrated.schema_version) == Profile.VERSION
		and Profile.item_record(migrated, "retired_fixture_hat").instance_id == "original-hat"
		and Economy.balance(migrated, "gold") == int(Profile.STARTING_WALLET.gold),
		"Migration preserves archived item IDs and enhancement costs no Gold")
	_check(Profile.item_record(migrated, "retired_fixture_set").instance_id == "original-set"
		and Catalog.offer("retired_fixture_glasses").is_empty()
		and Economy.transact(Economy.Action.BUY, "retired_fixture_glasses") != OK
		and Profile.save_loadout(migrated, {"hat": "retired_fixture_hat"}) == ERR_INVALID_DATA,
		"Archived items keep their instance but cannot be purchased or equipped")
	var fixture := migrated.duplicate(true)
	fixture.items.append({"instance_id": "hidden-hat-fixture", "item_id": "retired_fixture_hat"})
	fixture.loadouts[0].slots.hat = "hidden-hat-fixture"
	_check(not Profile.loadout(fixture).has("hat")
		and fixture.loadouts[0].slots.hat == "hidden-hat-fixture"
		and fixture.items.back().item_id == "retired_fixture_hat",
		"A saved archived hat stays owned but is excluded from the active look")
	var basic_weapons: Array = migrated.items.filter(func(record: Dictionary) -> bool:
		return Catalog.item(record.item_id).has("combat"))
	_check(basic_weapons.size() == 9 and Profile.item_record(migrated, "weapon_minotaur").is_empty()
		and Profile.item_record(migrated, "weapon_boomerang").is_empty(),
		"Existing profiles receive all nine basic weapons once, never the chest-only Búa Minotaur or Boomerang")
	var outfit_id := "outfit_male_wind_ninja"
	var outfit_instance: String = Profile.item_record(migrated, outfit_id).instance_id
	var dressed := Profile.loadout(migrated)
	dressed.outfit = outfit_id
	dressed.weapon = "weapon_lightning"
	dressed.frame = "male"  # the v1 fixture is female (playable since MB-6); the ninja Set is male
	_check(Profile.save_loadout(migrated, dressed) == OK, "An existing profile can save a granted outfit")
	var reopened := Profile.load_profile()
	_check(Profile.loadout(reopened) == dressed and Profile.item_record(reopened, outfit_id).instance_id == outfit_instance,
		"Reopening restores an available Set with the same instance")
	_check_stones()
	DirAccess.remove_absolute(Profile.PATH)
	if FileAccess.file_exists(Profile.BACKUP):
		DirAccess.remove_absolute(Profile.BACKUP)


func _check_stones() -> void:
	var enhance := Economy.StoneAction.ENHANCE
	var compose := Economy.StoneAction.COMPOSE
	var merge := Economy.StoneAction.MERGE
	var target := Economy.FORGE_ITEM
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = 100_000
		var armour := Profile.item_record(data, target)
		armour.enhance_level = 0
		armour.enhance_xp = 0
		return OK) == OK, "The stone fixture starts the armour at +0")
	for tier in range(2, 6):
		_check(Economy.use_stone(enhance, target, Stones.key("enhance", tier), "enhance-%d" % tier) == OK
			and Economy.level(Profile.load_profile()) == tier - 1, "A tier %d stone reaches +%d for sure" % [tier, tier - 1])
	var tier_five_enhance := Stones.key("enhance", 5)
	var tier_one_enhance := Stones.key("enhance", 1)
	_check(is_equal_approx(Stones.enhance_chance(9, 5, 3), 57.6) and Stones.enhance_chance(5, 5, 2) == 100.0
		and is_equal_approx(Stones.enhance_chance(1, 1, 1), 80.0)
		and is_equal_approx(Stones.enhance_chance(12, 5, 3, true), 9.0)
		and Stones.enhance_chance(1, 1, 4) == 0.0,
		"Enhancement chance follows gunny-online: base × 2^(tier−1) × stones, ×1.25 with luck, 1–3 stones")
	_check(is_equal_approx(Stones.enhance_chance(9, 1, 1, Stones.LUCKY_15), 1.2 * 1.15)
		and is_equal_approx(Stones.enhance_chance(9, 1, 1, Stones.LUCKY), 1.5)
		and is_equal_approx(Stones.enhance_chance(9, 1, 1, Stones.LUCKY_50), 1.8)
		and is_equal_approx(Stones.enhance_chance(9, 1, 1, Stones.PROTECT), 1.2)
		and Economy.charm_price(Stones.LUCKY_15) == 120 and Economy.charm_price(Stones.LUCKY_50) == 600,
		"Luck charms multiply by 1.15, 1.25 and 1.5 and cost 120, 200 and 600 Gold")
	var mixed := Profile.load_profile()
	var mixed_armour := Profile.item_record(mixed, target)
	mixed_armour.enhance_level = 8
	mixed_armour.enhance_xp = Stones.LEVEL_XP[8]
	mixed.stones[tier_one_enhance] = 2
	mixed.stones[tier_five_enhance] = 1
	var recipe := {"stones": {tier_one_enhance: 2, tier_five_enhance: 1}, "lucky": Stones.LUCKY}
	_check(is_equal_approx(Economy.enhance_preview(mixed, target, recipe).chance, 27.0),
		"Mixed tiers add their chances before the luck multiplier")
	_check(Economy._enhance(mixed, target, recipe, "mixed-miss", 0.9) == OK
		and Economy.stone_receipt(mixed, "mixed-miss").stones == {
			tier_one_enhance: -2, tier_five_enhance: -1, Stones.LUCKY: -1}
		and Stones.count(mixed, tier_one_enhance) == 0 and Stones.count(mixed, tier_five_enhance) == 0
		and Economy.level(mixed) == 7,
		"A mixed-tier miss spends each selected stack and records the downgrade")
	mixed.stones[tier_one_enhance] = 2
	_check(Economy._enhance(mixed, target, recipe, "mixed-miss", 0.9) == ERR_ALREADY_EXISTS
		and Economy._enhance(mixed, target, recipe, "mixed-short", 0.0) == ERR_CANT_ACQUIRE_RESOURCE
		and Stones.count(mixed, tier_one_enhance) == 2,
		"A replay or a short stack leaves the remaining stones available")
	var request := Economy.enhance_request(tier_one_enhance)
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.stones[tier_one_enhance] = 4
		return Economy._enhance(data, target, request, "enhance-miss", 0.99)) == OK,
		"A missed enhancement records its transaction")
	var missed := Profile.load_profile()
	_check(not Economy.stone_receipt(missed, "enhance-miss").success and Economy.level(missed) == 4
		and Stones.count(missed, tier_one_enhance) == 3 and int(missed.wallet.gold) == 100_000,
		"A miss below +5 keeps the level, spends the stone and costs no Gold")
	_check(Profile.update(func(data: Dictionary) -> Error:
		return Economy._enhance(data, target, request, "enhance-hit", 0.0)) == OK
		and Economy.level(Profile.load_profile()) == 5, "A hit raises the armour to +5")
	_check(Profile.update(func(data: Dictionary) -> Error:
		var armour := Profile.item_record(data, target)
		armour.enhance_level = 11
		armour.enhance_xp = Stones.LEVEL_XP[11]
		data.stones[tier_one_enhance] = 4
		return Economy._enhance(data, target, request, "enhance-cap", 0.0)) == OK
		and Economy.level(Profile.load_profile()) == 12
		and Economy.upgrade_stats(Profile.load_profile(), {"shirt": target}).guard == roundi(60 * pow(1.1, 12) - 60)
		and Economy.upgrade_stats(Profile.load_profile(), {"shirt": target}).defence == 0,
		"Armour reaches the same +12 cap as weapons and adds Hộ giáp ×1.1 per level, never Thủ")
	_check(Economy.can_enhance(Catalog.item("hat_chieftain")) and not Economy.can_enhance(Catalog.item("glasses_round"))
		and Economy.can_forge(Catalog.item("glasses_round")) and not Economy.can_forge(Catalog.item("hair_short")),
		"Only hats, shirts and weapons enhance; glasses compose; hair does neither")
	_check(Economy.enhance(target, Economy.enhance_request(""), "empty") != OK
		and Economy.enhance_problem(Profile.load_profile(), target, Economy.enhance_request(tier_five_enhance, 4)) != "",
		"Enhancement needs one to three stones")
	var previous := Profile.load_profile()
	var level_one := Stones.key("enhance", 1)
	_check(Economy.use_stone(enhance, target, level_one, "capped") != OK
		and Stones.count(Profile.load_profile(), level_one) == Stones.count(previous, level_one),
		"Enhancement cap preserves stones")
	var fixture_id := Stones.key("defence", 1)
	_check(Economy.use_stone(merge, "", fixture_id, "merge") == OK
		and Economy.use_stone(merge, "", fixture_id, "merge") == ERR_ALREADY_EXISTS
		and Stones.count(Profile.load_profile(), fixture_id) == 0
		and Stones.count(Profile.load_profile(), Stones.key("defence", 2)) == 1,
		"Four stones merge into one of the same family and retry is idempotent")
	var attack := Stones.key("attack", 1)
	_check(Profile.update(func(data: Dictionary) -> Error:
		return Economy._use_stone(data, compose, target, attack, "first-compose", 0.0)) == OK,
		"Tier 1 composition succeeds")
	var record := Profile.item_record(Profile.load_profile(), target)
	_check(record.composition.attack == 1 and Economy.use_stone(compose, target, attack, "same-tier") != OK,
		"Hợp thành refuses an equal or lower tier")
	var tier_five := Stones.key("attack", 5)
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.stones[tier_five] = 2
		return Economy._use_stone(data, compose, target, tier_five, "miss", 0.99)) == OK,
		"Failed composition records its transaction")
	var after := Profile.load_profile()
	_check(not Economy.stone_receipt(after, "miss").success and Stones.count(after, tier_five) == 1
		and Profile.item_record(after, target).composition.attack == 1,
		"A miss consumes the stone but preserves the old attribute")
	# XR-N1: luck charms multiply the Hợp thành chance, capped at 100%, and are spent either way.
	_check(Stones.compose_chance(5, Stones.LUCKY_50) == 7.5 and Stones.compose_chance(4, Stones.LUCKY) == 12.5
		and Stones.compose_chance(1, Stones.LUCKY_50) == 100.0 and Stones.compose_chance(3) == 30.0,
		"Luck charms multiply the Hợp thành chance up to 100%")
	var luck_five := Stones.key("luck", 5)
	var agility_five := Stones.key("agility", 5)
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[luck_five] = 1
		data.stones[agility_five] = 1
		data.stones[Stones.LUCKY_50] = 1
		data.stones[Stones.LUCKY_15] = 1
		data.stones.erase(Stones.LUCKY)
		data.wallet.gold = maxi(Economy.balance(data, "gold"), 2000)
		return OK)
	_check(Economy.stone_problem(Profile.load_profile(), compose, target, luck_five, Stones.LUCKY).begins_with("Đã hết"),
		"Hợp thành refuses a luck charm the player does not have")
	_check(Profile.update(func(data: Dictionary) -> Error:
		return Economy._use_stone(data, compose, target, luck_five, "charm-hit", 0.07, Stones.LUCKY_50)) == OK
		and Economy.stone_receipt(Profile.load_profile(), "charm-hit").success
		and Stones.count(Profile.load_profile(), Stones.LUCKY_50) == 0,
		"A 50% luck charm turns a 7 roll into a tier 5 hit and is spent")
	_check(Profile.update(func(data: Dictionary) -> Error:
		return Economy._use_stone(data, compose, target, agility_five, "charm-miss", 0.9, Stones.LUCKY_15)) == OK
		and not Economy.stone_receipt(Profile.load_profile(), "charm-miss").success
		and Stones.count(Profile.load_profile(), Stones.LUCKY_15) == 0,
		"A luck charm is spent on a Hợp thành miss too")
	_check(Profile.update(func(data: Dictionary) -> Error:
		return Economy._use_stone(data, compose, target, tier_five, "hit", 0.0)) == OK
		and Economy.upgrade_stats(Profile.load_profile(), {"shirt": target}).attack == 50,
		"Successful tier 5 composition replaces the bonus and feeds equipped gear")
	_check(Economy.use_stone(merge, "", tier_five, "cap-merge") != OK, "Tier 5 cannot be merged")
	_check(Stones.merge_chance("enhance", 3) == 90.0 and Stones.merge_chance("attack", 3) == 100.0
		and Stones.merge_chance("enhance", 4) == 70.0 and Stones.merge_chance("luck", 4) == 70.0
		and Stones.merge_chance("luck", 5) == 0.0, "Dung luyện chances follow DDTank41")
	var merge_source := Stones.key("agility", 4)
	var merge_product := Stones.key("agility", 5)
	var products := Stones.count(Profile.load_profile(), merge_product)
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.stones[merge_source] = Stones.MERGE_COUNT
		data.wallet.gold = maxi(Economy.balance(data, "gold"), 1000)
		return Economy._use_stone(data, merge, "", merge_source, "merge-miss", 0.7)) == OK
		and not Economy.stone_receipt(Profile.load_profile(), "merge-miss").success
		and Stones.count(Profile.load_profile(), merge_source) == 0
		and Stones.count(Profile.load_profile(), merge_product) == products,
		"A missed Dung luyện spends all four stones and makes nothing")
	var standard := Catalog.item("weapon_lightning")
	var weapon_stone := Stones.key("enhance", 5)
	_check(Profile.update(func(data: Dictionary) -> Error:
		var weapon := Profile.item_record(data, "weapon_lightning")
		if weapon.is_empty():
			weapon = Profile.new_item("weapon_lightning")
			data.items.append(weapon)
		weapon.enhance_level = 5
		weapon.enhance_xp = 153
		weapon.composition = {"attack": 2}
		data.stones[weapon_stone] = 8
		return OK) == OK, "The weapon fixture starts with a saved old +5 upgrade")
	for attempt in 7:
		_check(Profile.update(func(data: Dictionary) -> Error:
			return Economy._enhance(data, "weapon_lightning", Economy.enhance_request(weapon_stone), "weapon-milestone-%d" % attempt, 0.0)) == OK,
			"A weapon enhancement goes through a real forge transaction")
		var data := Profile.load_profile()
		var level := Economy.weapon_level(data, standard)
		_check(level == 6 + attempt, "Weapon levels survive reloading at every milestone")
		var attributes := Economy.weapon_attributes(standard, level)
		var expected_attack: int = attributes.attack + 20
		_check(Economy.gear_stats(data, {"weapon": "weapon_lightning"}).attack == expected_attack,
			"The milestone scales weapon points, then adds composition")
		if level == 12:
			var combat := Economy.weapon_combat(data, {"weapon": "weapon_lightning"})
			_check(combat.damage == 690 and is_equal_approx(combat.attack_multiplier, 1.0 + expected_attack / 1000.0)
				and is_equal_approx(combat.armor, Rules.damage_reduction(combat.guard, float(attributes.defence)))
				and combat.agi == attributes.agility
				and combat.luck == attributes.luck and is_equal_approx(combat.crit, Rules.crit_chance(attributes.luck, expected_attack)),
				"The +12 weapon upgrade reaches the combat config on all four attributes")
	_check(Economy.use_stone(enhance, "weapon_lightning", weapon_stone, "weapon-cap") != OK
		and Stones.count(Profile.load_profile(), weapon_stone) == 1, "Weapon +12 rejects another stone")
	_check(Profile.update(func(data: Dictionary) -> Error:
		var weapon := Profile.item_record(data, "weapon_lightning")
		weapon.enhance_level = 6
		weapon.enhance_xp = Stones.LEVEL_XP[6]
		data.stones[Stones.key("enhance", 1)] = 3
		data.stones[Stones.LUCKY] = 1
		data.stones[Stones.PROTECT] = 1
		return Economy._enhance(data, "weapon_lightning", Economy.enhance_request(Stones.key("enhance", 1), 1, true, true),
			"weapon-protected", 0.99)) == OK, "A protected attempt records its transaction")
	var guarded := Profile.load_profile()
	_check(Economy.weapon_level(guarded, standard) == 6 and Stones.count(guarded, Stones.LUCKY) == 0
		and Stones.count(guarded, Stones.PROTECT) == 0, "Protection keeps +6 on a miss and both charms are spent")
	_check(Economy.enhance_problem(guarded, "weapon_lightning", Economy.enhance_request(Stones.key("enhance", 1), 1, true)) != "",
		"A charm cannot be used without stock")
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.key("enhance", 1)] = 3
		data.stones[Stones.LUCKY_15] = 2
		data.stones[Stones.LUCKY_50] = 2
		data.stones[Stones.PROTECT] = 1
		return Economy._enhance(data, "weapon_lightning", Economy.enhance_request(Stones.key("enhance", 1), 1, Stones.LUCKY_50, true),
			"weapon-luck-50", 0.99)) == OK, "An attempt with the 50% luck charm records its transaction")
	var one_charm := Profile.load_profile()
	_check(Stones.count(one_charm, Stones.LUCKY_50) == 1 and Stones.count(one_charm, Stones.LUCKY_15) == 2
		and one_charm.ledger[-1].stones.get(Stones.LUCKY_50) == -1 and not one_charm.ledger[-1].stones.has(Stones.LUCKY_15),
		"An attempt spends only the one luck charm it names")
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = Economy.charm_price(Stones.PROTECT) + 50
		return Economy._buy_charm(data, Stones.PROTECT)) == OK
		and Stones.count(Profile.load_profile(), Stones.PROTECT) == 1
		and Economy.balance(Profile.load_profile(), "gold") == 50
		and Profile.load_profile().ledger[-1].operation == "buy_charm",
		"A protection charm is bought for gold at the forge")
	_check(Economy.charm_problem(Profile.load_profile(), Stones.LUCKY) == "Thiếu Vàng"
		and Profile.update(func(data: Dictionary) -> Error: return Economy._buy_charm(data, Stones.LUCKY)) != OK,
		"A charm purchase is refused without enough gold")
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.PROTECT] = 0
		return OK)
	_check(Profile.update(func(data: Dictionary) -> Error:
		return Economy._enhance(data, "weapon_lightning", Economy.enhance_request(Stones.key("enhance", 1), 2),
			"weapon-drop", 0.99)) == OK
		and Economy.weapon_level(Profile.load_profile(), standard) == 5
		and Stones.count(Profile.load_profile(), Stones.key("enhance", 1)) == 0,
		"An unprotected miss from +5 or higher drops one level")


func _check_room_weapons(room) -> void:
	var saved: Array[Dictionary] = room.fighter_loadouts.duplicate(true)
	var legacy := {"weapon": "weapon_fruit"}
	_check(Catalog.demo_loadout(legacy).weapon == Catalog.DEMO_DEFAULT_WEAPON
		and legacy.weapon == "weapon_fruit", "A legacy weapon falls back to Cannon for the demo without rewriting the loadout")
	_check(not Catalog.demo_loadout({"hat": "hat_chieftain"}).has("weapon"), "No worn weapon stays empty for the room to refuse")
	# Chest-only weapons (Búa Minotaur, Boomerang) show on the player's seat only once won; the guest seat lists all.
	var chest_only := Catalog.DEMO_WEAPONS.filter(func(id: String) -> bool:
		return Catalog.item(id).get("acquisition", "") == "chest")
	_check(chest_only == ["weapon_minotaur", "weapon_boomerang"], "Búa Minotaur and Boomerang come only from the chest")
	# P1 fights with the bag's weapon, P2 with Sấm Sét; the room offers no picker (2026-12-14).
	_check(room.fighter_loadouts[1].get("weapon") == Catalog.DEMO_DEFAULT_WEAPON, "P2 takes Sấm Sét by default")
	room.fighter_loadouts[0].weapon = "weapon_lightning"
	room.fighter_loadouts[1].weapon = "weapon_grenade"
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.key("enhance", 2)] = Stones.count(data, Stones.key("enhance", 2)) + 1
		return OK) == OK, "The room fixture holds a sure-hit enhancement stone")
	_check(Economy.use_stone(Economy.StoneAction.ENHANCE, "weapon_lightning",
		Stones.key("enhance", 2), "room-weapon-enhancement") == OK, "The worn weapon can be enhanced")
	var fair = load("res://battle/wind_temple.tscn").instantiate()
	fair.fair_mode = true
	fair.fighter_loadouts = room.fighter_loadouts.duplicate(true)
	root.add_child(fair)
	fair.set_physics_process(false)
	_check(fair.match_state.max_hp == PackedInt32Array([1000, 1000])
		and fair.match_state.weapons[0].id == "lightning" and fair.match_state.weapons[1].id == "grenade"
		and fair.match_state.weapons[0].damage == 220 and not fair.match_state.weapons[0].has("agi"),
		"Fair mode keeps weapon mechanics and ignores equipment upgrades")
	_check(fair.rigs[0].loadout.get("weapon") == "weapon_lightning"
		and fair._volley_weapon() == "lightning", "Fair mode uses the selected weapon appearance and effects")
	var before_forfeit := Profile.load_profile()
	fair.hud.set_help_open(true)
	for child in fair.hud.help_panel.get_children():
		if child is Button and child.text == "P1 đầu hàng":
			child.pressed.emit()
			break
	fair.hud.show_rewards(fair.match_state)
	_check(fair.match_state.winner == 1 and "Đầu hàng" in fair.hud.reward_message.text,
		"Surrender reports the winner and reason in the result")
	fair._claim_duel_reward(0)
	var after_forfeit := Profile.load_profile()
	_check(fair.hud.reward_cards[0].disabled and not fair.hud.reward_room.disabled
		and Economy.balance(after_forfeit, "gold") == Economy.balance(before_forfeit, "gold")
		and after_forfeit.xp == before_forfeit.xp and after_forfeit.glass_shards == before_forfeit.glass_shards,
		"Surrendering P1 cannot receive gold, shards or XP and may leave")
	_check(not fair.match_state._wind_locked, "The Fair room never applies the rookie wind lock")
	fair.queue_free()
	for action in ["_request_restart", "_request_return"]:
		var leaving = load("res://battle/wind_temple.tscn").instantiate()
		root.add_child(leaving)
		leaving.set_physics_process(false)
		leaving.call(action)
		_check(leaving.match_state.finish_reason == "surrender" and leaving.match_state.winner == 1,
			"%s during a duel records P1 surrender" % action)
		leaving.queue_free()
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fair_mode = false
	arena.fighter_loadouts = room.fighter_loadouts.duplicate(true)
	root.add_child(arena)
	arena.set_physics_process(false)
	_check(arena.match_state._wind_locked == (arena.seat_levels[0] > 0 and arena.seat_levels[0] <= Rules.WIND_ROOKIE_MAX_LEVEL),
		"Actual-stat rooms keep the rookie wind lock by level")
	_check(arena.match_state.weapons[0].id == "lightning" and arena.match_state.weapons[1].id == "grenade"
		and arena.match_state.active == 0, "Selected weapons and agility reach the match")
	_check(arena.match_state.weapons[0].damage == 242 and arena.match_state.weapons[1].damage == 220,
		"The match uses enhanced P1 damage and the stock P2 weapon")
	arena.match_state.weapons[0].crit = 0.0
	arena.match_state._apply_blast(arena.match_state.fighter(1).get_center(), 1.0, Rules.Ammo.NORMAL)
	var attacker: Dictionary = arena.match_state.weapons[0]
	var defender: Dictionary = arena.match_state.weapons[1]
	var reduction := Rules.damage_reduction(defender.guard, defender.defence)
	var expected_damage := roundi(242.0 * attacker.attack_multiplier * (1.0 - reduction))
	_check(defender.armor >= Rules.damage_reduction(0.0, 275.0) and attacker.attack_multiplier >= 1.033
		and arena.match_state.health[1] == arena.match_state.max_hp[1] - expected_damage, "A hit applies enhanced damage, attack and defence")
	# SD-12 GM-10: every bullet that takes HP floats its own number; a critical one is flagged and named in the feedback line.
	arena._consume_events()
	_check(arena.damage_popups.size() == 1 and arena.damage_popups[0].seat == 1
		and arena.damage_popups[0].amount == expected_damage and not arena.damage_popups[0].crit,
		"A plain hit floats one number with the HP lost over the target")
	arena.match_state.weapons[0].crit = 1.0
	arena.match_state._apply_blast(arena.match_state.fighter(1).get_center(), 1.0, Rules.Ammo.NORMAL)
	arena._consume_events()
	var crit_popup: Dictionary = arena.damage_popups.back()
	_check(arena.damage_popups.size() == 2 and crit_popup.crit and crit_popup.duration == arena.CRIT_POPUP_DURATION
		and crit_popup.anchor != arena.damage_popups[0].anchor and "Bạo kích" in arena.volley_notes,
		"A critical hit floats a separate critical number and notes Bạo kích")
	# Review R1: bullets of one volley land frames apart; a later number never reuses a slot still on screen.
	arena.damage_popups.clear()
	for bullet in 3:
		for popup in arena.damage_popups:
			popup.age += 0.2
		arena._spawn_damage_popup(1, 205, true)
	var anchors: Array = arena.damage_popups.map(func(popup: Dictionary) -> Vector2: return popup.anchor)
	_check(anchors[0] != anchors[1] and anchors[1] != anchors[2] and anchors[0] != anchors[2],
		"Staggered bullets of one volley float at separate spots")
	arena._restart()
	_check(arena.damage_popups.is_empty(), "Restart clears floating numbers")
	_check(arena.match_state.weapons[0].id == "lightning" and arena.match_state.weapons[0].damage == 242,
		"Restart retains the room selection and enhanced damage")
	arena.queue_free()
	room.fighter_loadouts.assign(saved)




func _check_lobby() -> void:
	var lobby = await _scene()
	_check(lobby.name == "Lobby", "Game opens in the lobby")
	var menu = lobby.player_menu
	var browser = menu.browser
	_check(not lobby.area_buttons["practice"].disabled, "The practice range is open")
	_check(lobby.area_buttons["duel"].has_focus(), "The arena entry has keyboard focus")

	await _mouse_click(menu.identity.get_global_rect().get_center())
	_check(menu.current_page == "person" and is_instance_valid(menu.portrait), "The player portrait opens the profile on the island")
	_check(menu.stat_chips.size() == 4 and menu.stat_chips.all(func(chip: Label) -> bool:
		var font := chip.get_theme_font("font")
		var points := chip.get_theme_font_size("font_size")
		var widest := font.get_string_size("9999", HORIZONTAL_ALIGNMENT_LEFT, -1, points).x
		return widest <= chip.size.x and menu.content.get_global_rect().encloses(chip.get_global_rect())),
		"Person stat chips fit four-digit values without trimming")
	var hub_summary := Economy.profile_summary(Profile.load_profile(), Catalog.demo_loadout(Profile.loadout(Profile.load_profile())))
	var hub_attack: String = "%s %s" % [menu.stat_chips[0].get_meta("caption").text, menu.stat_chips[0].text]
	_check(hub_attack == "Tấn công %d" % hub_summary.stats.attack, "The Person card shows total Tấn công from the shared summary")
	_check(menu.content.get_global_rect().end.y <= menu.toolbar_panel.get_global_rect().position.y,
		"The Person page stays above the toolbar")
	# Item id → slot. Ids the catalog no longer defines stand for archived clothes (SD-11 MB-22 A3).
	var retired := {"retired_fixture_hat": "hat", "retired_fixture_glasses": "glasses", "retired_fixture_shirt": "shirt"}
	for slot: String in ["hair", "outfit"]:
		for definition: Dictionary in Catalog.options(slot):
			if not Catalog.can_equip(definition.item_id):
				retired[definition.item_id] = slot
	_check(Profile.update(func(data: Dictionary) -> Error:
		for id: String in retired:
			data.items.append(Profile.new_item(id))
		# SD-16: the shop sells this Set, so a new guest starts without it.
		for id: String in ["outfit_male_wind_ninja"]:
			if Profile.item_record(data, id).is_empty():
				data.items.append(Profile.new_item(id))
		return OK) == OK, "The fixture owns archived clothes and the shop Set")
	await _mouse_click(menu.toolbar.bag.get_global_rect().get_center())
	_check(menu.current_page == "bag" and browser.visible, "The toolbar opens the owned inventory")
	_check(retired.keys().all(func(id: String) -> bool: return not browser.visible_ids.has(id)),
		"The bag hides retired clothing even when the profile owns it")
	_check(Catalog.offers().all(func(offer: Dictionary) -> bool: return not retired.has(offer.item_id)),
		"The shop hides every incompatible hair and set")
	for id: String in retired:
		var slot: String = retired[id]
		_check(not Catalog.playable_loadout({slot: id}).has(slot),
			"Archived item %s cannot appear on a saved look" % id)
	var saved: Dictionary = browser.committed.duplicate()
	browser.show_owned("weapon_cannon")
	_check(browser.detail_value.text == "Sát thương 225", "The bag shows the balanced Cannon damage")
	var cannon_card: Button = browser.cards[browser.visible_ids.find("weapon_cannon")]
	browser.scroller.ensure_control_visible(cannon_card)
	await _frames(2)
	await _mouse_click(cannon_card.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _mouse_click(cannon_card.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(browser.draft.weapon == "weapon_cannon" and Profile.loadout(Profile.load_profile()).get("weapon") == "weapon_cannon"
		and browser.get("save_button") == null and browser.get("cancel_button") == null,
		"Right-click wears a weapon and saves it at once, with no Undo or Save button (D9)")
	_check(Profile.save_loadout(Profile.load_profile(), saved) == OK, "The fixture can restore its archived weapon")
	browser.show_page(Profile.load_profile())
	await _mouse_click(browser.bag_tabs.fashion.get_global_rect().get_center())
	var sets := Array(browser.visible_ids).filter(func(id: String) -> bool: return Catalog.item(id).slot_type == "outfit")
	_check(sets.size() == 2 and "outfit_male_pilot" in sets and "outfit_male_wind_ninja" in sets,
		"Thời trang lists only the compatible Set presets")
	browser.show_owned("outfit_male_pilot")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.draft.get("outfit") == "outfit_male_pilot"
		and browser.rig.pose(Vector2.ZERO).outfit == "outfit_male_pilot",
		"Wearing a set updates the shared rig")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.draft == saved and Profile.loadout(Profile.load_profile()) == saved, "Taking off a set restores and saves the original outfit")
	# SD-11 MB-22 (2026-12-18): dressing a female model, a Set drawn for the male one still goes on, with a note.
	browser.draft.frame = "female"
	browser.show_owned("outfit_male_pilot")
	_check(not browser.detail_action.disabled and browser.detail_status.text == "Thiết kế cho nam · nữ mặc được"
		and not browser.detail_type.text.ends_with("· Nam") and "outfit_male_pilot" in browser.visible_ids,
		"The bag lists a Set drawn for the other model, notes it and leaves Mặc Set open")
	browser._activate()
	_check(browser.draft.get("outfit") == "outfit_male_pilot", "Activating the other model's Set wears it")
	await _restore_bag(browser, saved)
	browser.show_owned(Economy.FORGE_ITEM)
	_check(browser.selected_id == Economy.FORGE_ITEM and browser.detail_name.text.begins_with("Áo Phi công"),
		"Selecting the forgeable Áo shows its detail")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.draft != saved and browser.committed == browser.draft and Profile.loadout(Profile.load_profile()) == browser.draft
		and browser.status.text.begins_with("Đã "), "Wearing or taking off saves at once and says so in the title bar")
	# New profiles wear the Pilot shirt again (A6): the quick-wear checks start without it.
	var shirtless := saved.duplicate()
	for slot in ["shirt", "pants", "boots"]:
		shirtless.erase(slot)
	await _restore_bag(browser, shirtless)
	browser._set_bag_tab("gear")
	var quick_card: Button = browser.cards[browser.visible_ids.find("shirt_pilot")]
	browser.scroller.ensure_control_visible(quick_card)
	await _frames(2)
	await _mouse_click(quick_card.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(Catalog.wears_clothing_parts(browser.draft, "shirt_pilot") and browser.selected_id == "shirt_pilot"
		and Catalog.wears_clothing_parts(Profile.loadout(Profile.load_profile()), "shirt_pilot"), "Right-click wears and saves all parts of an Áo")
	await _mouse_click(quick_card.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(Catalog.wears_clothing_parts(browser.draft, "shirt_pilot"), "Right-click on worn gear keeps it equipped")
	await _restore_bag(browser, shirtless)
	await _frames(2)
	browser.show_owned(browser.visible_ids[0] if browser.visible_ids[0] != "shirt_pilot" else browser.visible_ids[1])
	quick_card = browser.cards[browser.visible_ids.find("shirt_pilot")]
	browser.scroller.ensure_control_visible(quick_card)
	await _frames(2)
	await _mouse_click(quick_card.get_global_rect().get_center())
	var hinted: bool = browser.status.text == "Bấm lần nữa để mặc" \
		and not Catalog.wears_clothing_parts(browser.draft, "shirt_pilot")
	await _mouse_click(quick_card.get_global_rect().get_center())
	_check(hinted and Catalog.wears_clothing_parts(browser.draft, "shirt_pilot")
		and Catalog.wears_clothing_parts(Profile.loadout(Profile.load_profile()), "shirt_pilot"), "A second left click wears and saves the chosen Áo")
	await _mouse_click(quick_card.get_global_rect().get_center())
	_check(Catalog.wears_clothing_parts(browser.draft, "shirt_pilot"), "Clicking worn gear again does not take it off")
	await _restore_bag(browser, shirtless)
	await _frames(2)
	browser.show_owned(browser.visible_ids[0] if browser.visible_ids[0] != "shirt_pilot" else browser.visible_ids[1])
	quick_card = browser.cards[browser.visible_ids.find("shirt_pilot")]
	quick_card.grab_focus()
	for press in 2:
		_key(KEY_ENTER, true)
		_key(KEY_ENTER, false)
		await _frames(2)
	_check(Catalog.wears_clothing_parts(Profile.loadout(Profile.load_profile()), "shirt_pilot"), "Enter twice on a focused tile wears and saves it")
	_check(_bag_sizes(browser).is_empty(), "Trang bị text is at least 10 px and its buttons at least 17 px: %s" % [_bag_sizes(browser)])
	await _restore_bag(browser, saved)
	await _mouse_click(browser.bag_tabs.props.get_global_rect().get_center())
	browser.show_owned("glass_shard")
	_check(browser.bag_tab == "props" and "glass_shard" in browser.visible_ids and browser.detail_value.text.begins_with("Số lượng"),
		"Inventory materials sit in Đạo cụ with a count")
	await _frames(2)
	_check(browser.secondary_action.size.y >= 30 and browser.detail_panel.visible
		and (not browser.secondary_action.visible
			or browser.detail_panel.get_global_rect().encloses(browser.secondary_action.get_global_rect()))
		and not browser.detail_action.get_global_rect().intersects(browser.secondary_action.get_global_rect()),
		"The item menu buttons are at least 30 px tall and apart")
	_check(_bag_sizes(browser).is_empty(), "Đạo cụ text is at least 10 px and its buttons at least 17 px: %s" % [_bag_sizes(browser)])
	var prop_tile: StyleBoxFlat = browser.cards[0].get_theme_stylebox("normal")
	var prop_plate: StyleBoxFlat = browser.detail_panel.get_theme_stylebox("panel")
	_check(prop_tile.bg_color == browser.BAG_CELL and prop_plate.bg_color == browser.K.PAPER
		and browser.detail_name.get_theme_color("font_color") == browser.BAG_TITLE
		and browser.detail_type.get_theme_color("font_color") == browser.BAG_INK,
		"Props share the cream cells and brown-name item menu of the other tabs (C3, Pha E)")
	var bound_chip: Label = browser.wallet_values.bound
	var billion: String = browser.short_balance(1_000_000_000)
	_check(bound_chip.text == browser.short_balance(Economy.balance(browser.profile, "bound"))
		and bound_chip.get_theme_font("font").get_string_size(billion, HORIZONTAL_ALIGNMENT_LEFT, -1,
			bound_chip.get_theme_font_size("font_size")).x <= bound_chip.size.x
		and not browser.status.get_global_rect().intersects(bound_chip.get_parent().get_global_rect()),
		"The bag footer shows the bound-coin balance and a billion still fits its chip")
	var now := int(Time.get_unix_time_from_system())
	_check(browser._short_left({"expires_at": now + 2 * 86400 - 60}) == "2n"
		and browser._short_left({"expires_at": now + 5 * 3600 - 60}) == "5g"
		and browser._short_left({"expires_at": now + 4 * 86400}).is_empty() and browser._short_left({}).is_empty(),
		"Tiles mark only items that run out within three days")
	await _mouse_click(browser.bag_tabs.gear.get_global_rect().get_center())
	browser.show_owned(Economy.FORGE_ITEM)
	await _frames(2)
	var forge_worn := Catalog.wears_clothing_parts(browser.draft, Economy.FORGE_ITEM)
	var compare: String = browser.detail_compare.get_parsed_text()
	_check(compare.begins_with("Đang" if forge_worn else "Nếu mặc")
		and browser.detail_panel.get_global_rect().encloses(browser.detail_compare.get_global_rect())
		and browser.detail_panel.visible and not browser.detail_panel.get_global_rect().intersects(
			browser.cards[browser.visible_ids.find(browser.selected_id)].get_global_rect()),
		"The item menu shows the stat change of the selected garment beside its cell, not over it (Pha E)")
	var fitted := Economy.profile_summary(browser.profile, Catalog.demo_loadout(browser.draft))
	var totals_match: bool = browser.bag_tabs.fashion.get_meta("title") == "Thời trang" and browser.slots.size() == 8
	_check("face" in browser.FIT_SLOTS and "eyes" in browser.FIT_SLOTS, "The bag opens the Face and Eyes slots")
	# The four totals and Lực chiến show what the chosen garment would give (2026-12-18); bars stay as worn.
	var power_gear: Dictionary = browser._try_on(Catalog.demo_loadout(browser.draft))
	var previewed := fitted if power_gear.is_empty() else Economy.profile_summary(browser.profile, power_gear)
	for key: String in ["attack", "defence", "agility", "luck"]:
		totals_match = totals_match and browser.stat_values[key].text == str(previewed.stats[key])
	totals_match = totals_match and browser.derived_values.max_hp.text == str(fitted.combat.max_hp) \
		and browser.derived_values.stamina.text == str(Rules.stamina_for_agility(fitted.stats.agility)) \
		and browser.derived_values.damage.text == str(fitted.combat.damage) \
		and browser.power_label.text == str(previewed.power)
	if power_gear.is_empty():
		totals_match = totals_match and browser.stat_values.attack.text == hub_attack.get_slice(" ", 2)
	for value: Label in browser.derived_values.values() + browser.stat_values.values() + [browser.power_label]:
		for label: Label in [value, value.get_meta("caption")]:
			# One line each, inside its box (2026-12-18: no more two-line Nhanh / nhẹn).
			totals_match = totals_match and not label.text.contains("\n") and label.get_theme_font("font").get_string_size(
				label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x <= label.size.x
	_check(totals_match, "The Character tab totals match Economy and the lobby Person card")
	var grid_ok := true
	for key: String in browser.stat_values:
		var box: Control = browser.stat_values[key].get_parent()
		var caption: Label = browser.stat_values[key].get_meta("caption")
		var plate: Control = box.get_parent()
		grid_ok = grid_ok and not caption.get_global_rect().intersects(box.get_global_rect()) \
			and plate.get_global_rect().encloses(box.get_global_rect()) \
			and box.get_global_rect().grow(0.5).encloses(browser.stat_deltas[key].get_global_rect().grow_individual(0, -4, 0, -4)) \
			and is_equal_approx(caption.get_global_rect().get_center().y, box.get_global_rect().get_center().y)
	_check(grid_ok, "Totals sit in a grid: caption beside its box, the arrow inside the box, all inside the plate")
	# Lực chiến previews the selected garment: the arrow and the Nếu mặc line agree with Economy.
	var power_step := 0 if power_gear.is_empty() else \
		Economy.combat_power(browser.profile, power_gear) - int(fitted.power)
	_check(browser.power_delta.text == ("" if power_step == 0 else ("▲%d" % power_step if power_step > 0 else "▼%d" % -power_step)),
		"The Lực chiến arrow previews the selected garment (%s, want %d)" % [browser.power_delta.text, power_step])
	_check(_bag_sizes(browser).is_empty(), "Sheet text is at least 10 px and its buttons at least 17 px: %s" % [_bag_sizes(browser)])
	# Pha F: stat hats and shirts sit in Trang bị, glasses and Sets in Thời trang.
	var gain := ""
	for tab: String in ["gear", "fashion"]:
		browser._set_bag_tab(tab)
		for id: String in browser.visible_ids:
			browser.show_owned(id)
			if browser.detail_compare.visible and browser.detail_compare.text.contains(browser.BAG_UP.to_html(false)):
				gain = id
				break
		if not gain.is_empty():
			break
	_check(not gain.is_empty() and browser._fit_target() == ("kit" if Catalog.item(gain).slot_type == "shirt" else Catalog.item(gain).slot_type),
		"Choosing a garment lights the slot it goes into")
	await _frames(2)
	_check(browser.stat_deltas.values().any(func(label: Label) -> bool: return label.text.begins_with("▲")),
		"Choosing a better garment shows an up arrow beside the total before wearing it")
	browser._activate(true)
	await _frames(2)
	_check(browser.stat_deltas.values().all(func(label: Label) -> bool: return label.text.is_empty()),
		"Once worn (and saved) the stat arrows clear")
	await _restore_bag(browser, saved)
	await _mouse_click(browser.fit_tiles[5].get_global_rect().get_center())
	_check(browser.bag_tab == "gear" and browser.selected_id == Catalog.demo_loadout(browser.draft).weapon,
		"The weapon slot opens Trang bị on the staged weapon")
	var worn_weapon: String = browser.draft.get("weapon", "")
	await _mouse_click(browser.fit_tiles[5].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(not worn_weapon.is_empty() and not browser.draft.has("weapon")
		and not Profile.loadout(Profile.load_profile()).has("weapon") and browser.status.text.begins_with("Đã tháo"),
		"Right click on the worn weapon slot takes the weapon off and saves")
	_check(not browser.unequip_slot("weapon"), "An empty slot has nothing to take off")
	var bare = load("res://ui/hub.tscn").instantiate()
	root.add_child(bare)
	await _frames(2)
	_check(bare.play_button.disabled and bare.play_caption.text == "Chưa trang bị vũ khí · trang bị trong Túi"
		and "Túi" in bare.play_button.tooltip_text, "With no weapon worn the room locks Bắt đầu and says why")
	bare._on_main_pressed()
	_check(bare.state.phase == Room.Phase.WAITING and bare.toast.visible, "Pressing Bắt đầu without a weapon only shows the reason")
	bare.queue_free()
	await _frames(2)
	await _mouse_click(browser.fit_tiles[0].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(not browser.draft.has("hat") or saved.get("hat", "").is_empty(), "Right click takes off the worn hat too")
	await _restore_bag(browser, saved)

	await _mouse_click(browser.close_button.get_global_rect().get_center())
	# SD-16: the shop is its own full-screen panel with a fitting room and a cart.
	_check(Profile.update(func(data: Dictionary) -> Error:
		data.wallet.bound = int(data.wallet.bound) + 1000
		return OK) == OK, "The fixture tops up Xu khóa for the cart")
	await _mouse_click(menu.toolbar.shop.get_global_rect().get_center())
	var shop = menu.shop
	_check(menu.current_page == "shop" and shop.visible and not browser.visible and shop.section == "featured"
		and menu.toolbar_panel.visible, "The toolbar opens the full-screen shop on Featured")
	# SD-02 2026-12-15: the dock stays on Túi and Cửa hàng, in the strip under the page (DDTank41 MainToolBar).
	for tile: Control in [menu.person_tile, menu.toolbar.bag, menu.toolbar.shop, menu.toolbar.forge]:
		_check(tile.visible and tile.get_global_rect().position.y >= 480.0 and tile.get_global_rect().end.y <= 540.0,
			"The %s tile sits in the strip under the full-screen shop" % tile.name)
	_check(menu.toolbar.shop.button_pressed and not menu.toolbar.settings.visible,
		"The shop tile reads as open and the gear stays hidden over the shop")
	var today := Shop.featured(shop.day)
	var today_ids := PackedStringArray([today.hero]) + PackedStringArray(today.deals)
	# The rest may run past the first page as Sets are added (SD-11 Cầu Thủ): look in every page.
	_check(shop.bulk_rows[0].visible and shop.bulk_ids == PackedStringArray(shop.BULK) and Catalog.item(today.hero).slot_type == "outfit"
		and shop.card_ids.slice(0, today_ids.size()) == today_ids and shop._results().has("weapon_cannon"),
		"Mua nhiều lists the stacks; Hot lists today's set and deals first, then the rest")
	_check(Array(today.deals).all(func(id: String) -> bool: return Shop.price(id, shop.day) < Shop.list_price(id)),
		"Featured deals cost less for the day")
	# The hero turns daily once two or more Sets are on sale (SD-11 MB-22 A3 archived Thuyền trưởng and Trinh sát).
	var set_count := Array(Shop.items("apparel", shop.day)).filter(func(id: String) -> bool:
		return Catalog.item(id).slot_type == "outfit").size()
	_check(Shop.featured(shop.day) == today and (set_count < 2 or Shop.featured(shop.day + 1).hero != today.hero),
		"The featured rotation repeats within a day and turns the next day")
	await _mouse_click(shop.section_tabs.apparel.get_global_rect().get_center())
	_check(shop.section == "apparel" and shop.card_ids.has("hair_swept") and shop.card_ids.has("outfit_male_wind_ninja")
		and Array(shop.card_ids).all(func(id: String) -> bool: return not Catalog.item(id).is_empty()),
		"Apparel lists compatible cosmetics and sets, never archived ones")
	shop.search.text = "Kính Sương"
	shop.search.text_changed.emit(shop.search.text)
	_check(shop.card_ids.is_empty() and shop.empty_label.visible, "An archived cosmetic is absent from shop search")
	var shop_item := "hat_aviator"
	shop.search.text = "Mũ Phi công"
	shop.search.text_changed.emit(shop.search.text)
	_check(shop.card_ids == PackedStringArray([shop_item]), "Shop search narrows the item cards")
	shop.cards[0].mouse_entered.emit()
	_check(shop.info.visible and shop.info_body.text.contains("Công +5") and shop.info_body.text.contains("Hộ giáp 60"),
		"Hovering a hat shows its four stats and Hộ giáp")
	shop.cards[0].mouse_exited.emit()
	await _mouse_click(shop.cards[0].get_global_rect().get_center())
	shop.search.text = Catalog.item("hair_swept").name
	shop.search.text_changed.emit(shop.search.text)
	await _mouse_click(shop.cards[0].get_global_rect().get_center())
	_check(shop.trial.get("hat") == shop_item and shop.trial.get("hair") == "hair_swept"
		and shop.rig.loadout.hat == shop_item and shop.rig.loadout.hair == "hair_swept"
		and Catalog.fitting_look(shop.rig.loadout).get("hair") == "hair_swept",
		"The fitting room keeps several items on the figure at once")
	_check(shop.cart.has(shop_item) and shop.cart.has("hair_swept") and Profile.loadout(Profile.load_profile()) == saved,
		"Trying on unowned items fills the cart without touching the saved loadout")
	shop.cards[0].focus_entered.emit()
	_check(shop.info.visible and shop.info_body.text.contains("May +5") and not shop.info_body.text.contains("Hộ giáp"),
		"Keyboard focus shows hair stats without Hộ giáp")
	shop.cards[0].focus_exited.emit()
	await _mouse_click(shop.section_tabs.items.get_global_rect().get_center())
	var stone_id := Stones.key("enhance", 1)
	_check(shop.card_ids[0] == stone_id and Shop.currency(stone_id) == "gold", "Forge sells stones for Gold")
	await _mouse_click(shop.cards[0].get_global_rect().get_center())
	await _mouse_click(shop.cards[0].get_global_rect().get_center())
	_check(int(shop.cart.get(stone_id, 0)) == 2 and shop.trial.size() == 2, "Clicking a stone twice puts two in the cart")
	shop._change_count(stone_id, 1)
	shop._change_count(stone_id, -1)
	_check(int(shop.cart.get(stone_id, 0)) == 2 and shop.cart_list.get_child_count() == shop.cart.size()
		and not shop.cart_empty.visible, "The cart stepper changes a stone line and each line has a row")
	shop._pick("weapon_cannon")
	_check(not shop.trial.has("weapon") and not shop.fit_tiles.has("weapon") and not shop.rig.loadout.has("weapon")
		and shop.section_tabs.items.text == "Đạo cụ", "Weapons skip the fitting room, which shows looks only")
	var before_buy := Profile.load_profile()
	var quoted := Shop.quote(shop.cart, shop.day)
	_check(not shop.buy_button.disabled and shop.buy_button.text == "Mua 4 món", "The buy button counts every line")
	await _mouse_click(shop.buy_button.get_global_rect().get_center())
	_check(shop.dialog.visible and shop.dialog_text.text.contains("Tổng"), "Buying opens a confirmation with the total")
	await _mouse_click(shop.dialog_ok.get_global_rect().get_center())
	var after_buy := Profile.load_profile()
	_check(Economy.balance(after_buy, "bound") == Economy.balance(before_buy, "bound") - int(quoted.bound)
		and Economy.balance(after_buy, "gold") == Economy.balance(before_buy, "gold") - int(quoted.gold)
		and Profile.is_active(Profile.item_record(after_buy, shop_item))
		and Profile.is_active(Profile.item_record(after_buy, "hair_swept"))
		and Stones.count(after_buy, stone_id) == Stones.count(before_buy, stone_id) + 2
		and after_buy.ledger.size() == before_buy.ledger.size() + 1,
		"One purchase charges each currency once, grants every line and writes one ledger entry")
	_check(shop.cart.is_empty() and shop.bag_link.visible and shop.status.text.begins_with("Đã mua 4 món"),
		"A finished purchase empties the cart and links to the bag")
	var gold_before_one := Economy.balance(after_buy, "gold")
	await _mouse_click(shop.card_buys[0].get_global_rect().get_center())
	_check(shop.qty_view.visible and not shop.dialog.visible and shop.qty_count == 1 and shop.qty_edit.text == "1"
		and shop.cart.is_empty(), "A stone card's Mua asks how many first, starting at one, outside the cart")
	await _mouse_click(shop.qty_ok.get_global_rect().get_center())
	_check(shop.dialog.visible and shop.dialog_ok.text == "Mua 1 món" and not shop.qty_view.visible,
		"Confirming the quantity opens the order confirmation for that count")
	await _mouse_click(shop.dialog_ok.get_global_rect().get_center())
	after_buy = Profile.load_profile()
	_check(Stones.count(after_buy, stone_id) == Stones.count(before_buy, stone_id) + 3
		and Economy.balance(after_buy, "gold") == gold_before_one - Shop.price(stone_id, shop.day),
		"Mua on a card buys one stone at once")
	_check(Shop.buy({shop_item: 1}, Shop.quote({shop_item: 1}, shop.day)) != OK
		and Economy.balance(Profile.load_profile(), "bound") == Economy.balance(after_buy, "bound"),
		"A purchase cannot charge again for an owned item")
	_check(Shop.buy({stone_id: 1}, {"gold": 1}) == ERR_INVALID_DATA
		and Stones.count(Profile.load_profile(), stone_id) == Stones.count(after_buy, stone_id),
		"A stale price is rejected without charging")
	# Bulk buying: type a count, use quick steps and Tối đa, in the picker and in the cart.
	Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = 5000
		return OK)
	shop.profile = Profile.load_profile()
	var unit := Shop.price(stone_id, shop.day)
	shop._ask_buy_card(stone_id)
	shop.qty_edit.text = "4x2"
	shop.qty_edit.text_changed.emit(shop.qty_edit.text)
	_check(shop.qty_edit.text == "42" and shop.qty_count == 42 and shop.qty_total.text.begins_with("Tổng"),
		"Typing a quantity keeps digits and updates the total as you type")
	shop.qty_edit.text = "999"
	shop.qty_edit.text_changed.emit(shop.qty_edit.text)
	_check(shop.qty_count == Shop.MAX_STACK and shop.qty_edit.text == str(Shop.MAX_STACK) and shop.qty_ok.disabled
		and not shop.qty_issue.text.is_empty(), "A 999 count that Gold cannot pay for locks Mua with a reason")
	shop.qty_edit.text = ""
	shop.qty_edit.text_changed.emit("")
	_check(shop.qty_ok.disabled and shop.qty_issue.text == "Nhập số lượng", "An empty field cannot be bought")
	shop._set_quantity(Shop.max_count(shop.profile, {}, stone_id, shop.day))
	_check(shop.qty_count == mini(Shop.MAX_STACK, int(5000.0 / unit)) and not shop.qty_ok.disabled,
		"Tối đa is what the Gold in hand pays for, capped at the stack limit")
	var gold_pay: int = shop.qty_count
	var stones_pay: int = Stones.count(Profile.load_profile(), stone_id)
	await _mouse_click(shop.qty_ok.get_global_rect().get_center())
	await _mouse_click(shop.dialog_ok.get_global_rect().get_center())
	var bulk := Profile.load_profile()
	_check(Stones.count(bulk, stone_id) == stones_pay + gold_pay and bulk.ledger.back().operation == "shop",
		"A bulk quantity is bought in one transaction")
	_check(Shop.max_count(bulk, {stone_id: 1}, stone_id, shop.day) == Shop.max_count(bulk, {}, stone_id, shop.day)
		and Shop.max_count(bulk, {}, "hat_aviator", shop.day) == 0,
		"max_count ignores the line itself and is zero for wearables")
	shop.cart = {stone_id: 3}
	shop._refresh_cart()
	var amount: LineEdit = null
	for child in shop.cart_list.get_child(0).get_children():
		if child is LineEdit:
			amount = child
	amount.text = "120"
	amount.text_changed.emit("120")
	_check(int(shop.cart[stone_id]) == 120 and shop.cart_list.get_child(0).get_children().has(amount)
		and shop.cart_title.text == "Giỏ hàng (120)", "Typing in a cart row sets the count without rebuilding the row")
	shop._change_count(stone_id, 10)
	_check(int(shop.cart[stone_id]) == 130, "The +10 step adds ten")
	shop._cart_max(stone_id)
	_check(int(shop.cart[stone_id]) == maxi(1, Shop.max_count(Profile.load_profile(), {}, stone_id, shop.day)),
		"Max fills the cart line to what can be paid for")
	shop.cart.clear()
	# The bulk buy spent the Gold; give the later box checks their Gold back.
	Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = gold_before_one
		return OK)
	shop.profile = Profile.load_profile()
	shop._refresh()
	# SD-17: the lucky box opens its own view with public odds; buy one there, then open it.
	shop._show_box("box_lucky")
	_check(shop.box_view.visible and shop.box_open_one.disabled and not shop.box_buy.disabled
		and shop.box_view.get_child(1).get_node("Odds/Rows").get_child_count() == LootBox.rewards("box_lucky").size(),
		"The box view lists every reward line and waits for a box")
	await _mouse_click(shop.box_buy.get_global_rect().get_center())
	_check(shop.dialog.visible and shop.dialog_ok.text == "Mua 1 món", "Buying a box confirms one box")
	await _mouse_click(shop.dialog_ok.get_global_rect().get_center())
	_check(shop.box_view.visible and not shop.box_open_one.disabled and LootBox.count(Profile.load_profile(), "box_lucky") == 1,
		"The bought box shows in the view, ready to open")
	await _mouse_click(shop.box_open_one.get_global_rect().get_center())
	var opened := Profile.load_profile()
	_check(LootBox.count(opened, "box_lucky") == 0 and shop.box_drops.size() == 1 and shop.box_tiles[0].visible
		and opened.ledger.back().operation == "box_open", "Mở 1 spends the box and shows its drop")
	shop._close_box()
	_check(not shop.box_view.visible, "The box view closes")
	# SD-18: the fortune chest view buys a chest and a key, opens the ring and spins once.
	Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = maxi(int(data.wallet.gold), 1000)
		data.stones.erase("chest_fortune")
		data.stones.erase("key_fortune")
		data.erase("fortune")
		return OK)
	shop.profile = Profile.load_profile()
	# Picking a card hides the bag link; the bag-link checks below still need it.
	var bag_link_shown: bool = shop.bag_link.visible
	shop._pick("chest_fortune")
	var fortune = shop.fortune
	_check(fortune.visible and fortune.tiles.size() == 18 and fortune.open_button.text.begins_with("Mua rương")
		and fortune.spin_button.disabled, "The fortune view shows a sample ring and offers a chest")
	await _mouse_click(fortune.open_button.get_global_rect().get_center())
	_check(shop.dialog.visible and shop.dialog_ok.text == "Mua 1 món", "Buying a chest confirms one chest")
	await _mouse_click(shop.dialog_ok.get_global_rect().get_center())
	_check(fortune.visible and fortune.open_button.text == "Mở rương"
		and Stones.count(Profile.load_profile(), "chest_fortune") == 1, "The bought chest is ready to open")
	await _mouse_click(fortune.open_button.get_global_rect().get_center())
	_check(not fortune.open_button.visible and fortune.spin_button.disabled and fortune.issue_label.text.contains("cần 1")
		and fortune.buy_keys.text.begins_with("Mua 1 chìa"), "An open ring waits for one key and says so")
	await _mouse_click(fortune.buy_keys.get_global_rect().get_center())
	await _mouse_click(shop.dialog_ok.get_global_rect().get_center())
	_check(not fortune.spin_button.disabled and fortune.spin_button.text == "Quay · 1 chìa", "One key unlocks the first spin")
	await _mouse_click(fortune.spin_button.get_global_rect().get_center())
	var spun := Profile.load_profile()
	_check(fortune.is_spinning() and fortune.spin_button.text == "Bỏ qua" and Stones.count(spun, "key_fortune") == 0
		and spun.ledger.back().operation == "fortune_spin", "Quay saves the spin, then the light runs")
	await _mouse_click(fortune.spin_button.get_global_rect().get_center())
	var shown := 0.0
	for slot: int in fortune._chances:
		shown += fortune._chances[slot]
	_check(not fortune.is_spinning() and fortune._won.size() == 1 and fortune.won_tiles[0].visible
		and fortune._chances.size() == 17 and is_equal_approx(shown, 100.0), "Bỏ qua lands the light; 17 chances add up to 100%")
	fortune.escape()
	_check(not fortune.visible, "Escape closes the fortune view")
	shop.bag_link.visible = bag_link_shown
	var owner := {"items": [Profile.new_item("outfit_male_wind_ninja")], "stones": {},
		"wallet": {"gold": 0, "premium": 0, "bound": 9999}}
	_check(Shop.problem(owner, {"outfit_male_wind_ninja": 1}, shop.day).begins_with("Đã có")
		and Shop.problem(owner, {Stones.key("luck", 3): 1}, shop.day) == "Thiếu 750 Vàng",
		"Owned sets cannot be bought twice and missing Gold names the shortfall")
	await _mouse_click(shop.bag_link.get_global_rect().get_center())
	_check(menu.current_page == "bag" and browser.selected_id == shop_item, "The bag link opens the bought item")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(Profile.loadout(Profile.load_profile()).hat == shop_item, "Wearing the purchased cosmetic saves it")
	# SD-17/SD-18: the box, the chest and its key sit in the bag's Props tab and open their shop screen.
	Profile.update(func(d: Dictionary) -> Error:
		d.stones.box_lucky = 1
		d.stones.chest_fortune = 1
		d.stones.key_fortune = 2
		return OK)
	menu.open("bag")
	browser.show_owned("key_fortune")
	_check(browser.bag_tab == "props" and browser.detail_type.text == "Hòm"
		and browser.detail_action.text == "Dùng ở rương", "The bag lists the fortune key under Hòm")
	_check(["box_lucky", "chest_fortune", "key_fortune"].all(func(id: String) -> bool: return id in browser.visible_ids),
		"Đạo cụ shows the box, the chest and the key")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(menu.current_page == "shop" and shop.fortune.visible, "The key opens the fortune chest screen in the shop")
	shop.fortune.close()
	menu.open("bag")
	browser.show_owned("box_lucky")
	_check(browser.detail_action.text == "Mở hòm", "The lucky box offers to open it")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(menu.current_page == "shop" and shop.box_view.visible and shop.box_id == "box_lucky",
		"The lucky box opens the box screen in the shop")
	menu.open("bag")
	# SD-11 MB-12: with one playable model the card is locked; with two it asks first. Since 2026-12-18
	# every piece fits either model, so only the hair comes off and the male Set stays on.
	var before_card := Profile.loadout(Profile.load_profile())
	var male_look := {"frame": "male", "outfit": "outfit_male_pilot", "hair": "hair_short"}
	Profile.update(func(d: Dictionary) -> Error:
		d.stones.card_gender = 1
		return Profile._set_loadout(d, male_look))
	menu.open("bag")
	Catalog.PLAYABLE_FRAMES.assign(["male"])
	browser.show_owned("card_gender")
	_check(browser.bag_tab == "props" and browser.detail_type.text == "Thẻ" and browser.detail_action.text == "Dùng thẻ"
		and browser.detail_action.disabled and browser.detail_status.text == "Chưa mở đổi giới tính.",
		"With one model the bag shows the gender card with Dùng thẻ locked and says why")
	Catalog.PLAYABLE_FRAMES.assign(["male", "female"])
	_check(shop.chips.any(func(chip: Button) -> bool: return chip.text == "Thẻ"), "Since MB-6 the shop shows the card chip")
	browser.show_owned("card_gender")
	_check(not browser.detail_action.disabled and browser.detail_status.text.is_empty(), "With two bodies the card can be used")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.gender_confirmation.visible and browser.gender_confirmation.ok_button.text == "Đổi giới"
		and browser.gender_confirmation.window.size.y >= 200
		and browser.gender_confirmation.dialog_text.contains("từ nam sang nữ")
		and browser.gender_confirmation.dialog_text.contains("Tự tháo về Túi: Tóc Ngắn")
		and not browser.gender_confirmation.dialog_text.contains("Set Phi công"),
		"Dùng thẻ asks first and names only the hair that comes off (T1 takes its place)")
	browser.gender_confirmation.hide()
	browser._complete_gender_change()
	var changed := Profile.load_profile()
	_check(Profile.loadout(changed).get("frame") == "female" and Profile.loadout(changed).get("outfit") == "outfit_male_pilot"
		and not Profile.loadout(changed).has("hair") and not changed.stones.has("card_gender")
		and browser.status.text == "Đã đổi sang nhân vật nữ. Đã tháo 1 món về Túi.",
		"Confirming spends the card, changes the body, keeps the Set and reports the hair taken off")
	browser.show_owned("outfit_male_pilot")
	_check(not browser.detail_action.disabled and browser.detail_status.text == "Thiết kế cho nam · nữ mặc được",
		"On the female model the male Set stays wearable and the bag says it was drawn for the male model")
	await _restore_bag(browser, before_card)

	await _mouse_click(browser.close_button.get_global_rect().get_center())
	_check(menu.current_page == "shop" and shop.visible, "Closing a bag opened from the shop returns to the shop")
	await _mouse_click(shop.close_button.get_global_rect().get_center())
	_check(menu.toolbar.size() == 6 and not menu.toolbar.has("topup"), "The client has no top-up entry")
	await _mouse_click(menu.toolbar.forge.get_global_rect().get_center())
	var workshop = menu.workshop
	_check(workshop.item_cells.size() > 1 and workshop.prop_cells.size() > 0 and workshop.stone_slots.size() == 3,
		"The forge shows the bench, the equipment grid and the prop grid together")
	await _mouse_click(workshop.item_cells[1].get_global_rect().get_center())
	_check(workshop.target_id == workshop._shown_targets()[1], "Clicking an equipment cell puts it on the bench")
	workshop._switch(Economy.StoneAction.COMPOSE)
	workshop._choose_filter("glasses")
	_check(Catalog.item(workshop.target_id).slot_type == "glasses" and workshop.item_cells.size() == workshop._shown_targets().size()
		and workshop._shown_targets().size() <= 14 and workshop._target_kinds().size() >= 4,
		"The equipment grid filters by kind and glasses can be forged")
	workshop._choose_filter("hat")
	workshop._switch(Economy.StoneAction.ENHANCE)
	_check(not workshop._target_kinds().any(func(kind: Array) -> bool: return kind[0] == "glasses"),
		"The Cường hóa grid leaves glasses out")
	await _mouse_click(workshop.item_cells[0].get_global_rect().get_center())
	var forge_tier_one := Stones.key("enhance", 1)
	var forge_tier_two := Stones.key("enhance", 2)
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[forge_tier_one] = 3
		data.stones[forge_tier_two] = 1
		return OK)
	workshop.profile = Profile.load_profile()
	workshop.enhance_stones.clear()
	workshop._build()
	await _mouse_click(workshop.prop_cells[0].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _mouse_click(workshop.prop_cells[1].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _mouse_click(workshop.prop_cells[1].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(workshop.enhance_stones == [forge_tier_one, forge_tier_two],
		"Right click mixes tiers in the forge and respects each stack's stock")
	await _mouse_click(workshop.prop_cells[0].get_global_rect().get_center())
	await _mouse_click(workshop.prop_cells[0].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(workshop.enhance_stones == [forge_tier_one, forge_tier_two, forge_tier_one],
		"Left click can still add a stone, and the fourth stone is blocked")
	await _mouse_click(workshop.stone_slots[1].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(workshop.enhance_stones == [forge_tier_one, "", forge_tier_one],
		"Right click removes only the selected bench stone and leaves the others in place")
	await _mouse_click(workshop.prop_cells[1].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(workshop.enhance_stones == [forge_tier_one, forge_tier_two, forge_tier_one],
		"Right click in the bag fills the first empty bench slot")
	await _mouse_click(workshop.stone_slots[1].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _mouse_click(workshop.stone_slots[2].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _mouse_click(workshop.stone_slots[0].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	_check(workshop.enhance_stones.is_empty() and workshop.action_button.disabled
		and Stones.count(Profile.load_profile(), forge_tier_one) == 3,
		"Right click can empty the bench without spending any stones")
	await _mouse_click(workshop.prop_cells[1].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _mouse_click(workshop.charm_buttons[0].get_global_rect().get_center())
	_check(workshop.lucky == workshop.shown_luck and not workshop.lucky.is_empty(),
		"The luck charm toggles from the forge panel")
	await _mouse_click(workshop.charm_buttons[0].get_global_rect().get_center())
	_check(workshop.lucky.is_empty(), "The luck charm slot turns off again")
	var tab_names := []
	for tab in workshop.TABS:
		tab_names.append(tab[0])
	_check(tab_names == ["Cường hóa", "Hợp thành", "Khảm nạm", "Dát vàng", "Di chuyển"],
		"The forge tabs are Cường hóa, Hợp thành, Khảm nạm, Dát vàng, Di chuyển")
	var tab_buttons: Array = workshop.surface.get_children().filter(func(node: Node) -> bool: return node is BaseButton and node.button_group != null)
	for index in [2, 3]:
		var locked_tab: BaseButton = tab_buttons[index]
		_check(locked_tab.disabled and locked_tab.tooltip_text.begins_with("Sắp có"),
			"%s is a disabled Sắp có tab" % workshop.TABS[index][0])
	for soon_mode in [workshop.MODE_INLAY, workshop.MODE_GILD]:
		var mode_before: int = workshop.mode
		workshop._switch(soon_mode)
		await process_frame
		_check(workshop.mode == mode_before, "A locked forge tab keeps the current bench")
	workshop._switch(Economy.StoneAction.ENHANCE)
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.LUCKY_15] = 1
		data.stones[Stones.LUCKY_50] = 1
		return OK)
	workshop.profile = Profile.load_profile()
	workshop._choose_prop(Stones.LUCKY_50)
	workshop._choose_prop(Stones.LUCKY_15)
	_check(workshop.lucky == Stones.LUCKY_15 and workshop.shown_luck == Stones.LUCKY_15
		and workshop._enhance_request().lucky == Stones.LUCKY_15,
		"Picking another luck charm in the prop grid replaces the one in use")
	workshop._choose_prop(Stones.LUCKY_15)
	workshop.shown_luck = Stones.LUCKY
	Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = maxi(Economy.balance(data, "gold"), 1000)
		return OK)
	workshop.profile = Profile.load_profile()
	workshop._build()
	var charms_before := Stones.count(workshop.profile, Stones.LUCKY)
	var gold_before := Economy.balance(workshop.profile, "gold")
	await _mouse_click(workshop.buy_buttons[0].get_global_rect().get_center())
	_check(Stones.count(Profile.load_profile(), Stones.LUCKY) == charms_before + 1
		and Economy.balance(Profile.load_profile(), "gold") == gold_before - Economy.charm_price(Stones.LUCKY)
		and workshop.status.text.begins_with("Đã mua"), "The forge buy button sells a luck charm for gold")
	await _mouse_click(workshop.prop_cells[0].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	workshop.continuous = true
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	_check(workshop.banner.visible and workshop.status.text.begins_with("Thành công"), "A forge shows the result banner")
	_check(not workshop.running and workshop.enhance_stones == ["", forge_tier_one]
		and Stones.count(Profile.load_profile(), forge_tier_one) == 2,
		"Continuous enhancement stops when one tier runs out and keeps the remaining selection")
	_check(workshop.notice != null and workshop.status.text.contains("Đã dừng rèn liên tục"),
		"Continuous enhancement says on screen that it stopped")
	# A charm that runs out stops the run even with stones left, and its slot empties.
	var stock_before: Dictionary = Profile.load_profile().stones.duplicate()
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[forge_tier_one] = 3
		data.stones[Stones.PROTECT] = 1
		return OK)
	workshop.profile = Profile.load_profile()
	workshop._build()
	_check(not workshop.protect, "The protection slot starts empty even with charms in stock")
	await _mouse_click(workshop.charm_buttons[1].get_global_rect().get_center())
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	_check(not workshop.running and not workshop.protect and workshop.notice != null
		and workshop.notice.get_child(1).text == "Hết %s" % Stones.CHARMS[Stones.PROTECT].name
		and Stones.count(Profile.load_profile(), forge_tier_one) == 2,
		"Running out of a charm stops continuous enhancement with a notice")
	Profile.update(func(data: Dictionary) -> Error:
		data.stones = stock_before
		return OK)
	workshop.profile = Profile.load_profile()
	workshop.continuous = false
	# Hợp thành: pick a stone in the stock grid, then compose it onto a clean item at 100%.
	var compose_target: String = workshop._forgeable_ids()[0]
	var kept_stones: Dictionary = Profile.load_profile().stones.duplicate()
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.key("attack", 1)] = 1
		data.stones[Stones.key("enhance", 1)] = Stones.MERGE_COUNT
		data.wallet.gold = maxi(Economy.balance(data, "gold"), 1000)
		for record in data.items:
			if record is Dictionary and record.item_id == compose_target:
				record.composition = {}
		return OK)
	workshop.profile = Profile.load_profile()
	workshop.target_id = compose_target
	workshop._switch(1)
	var attack_cell: Button
	for cell in workshop.prop_cells:
		if cell.get_meta("stone_id") == Stones.key("attack", 1):
			attack_cell = cell
	_check(attack_cell != null and workshop.item_cells.size() == workshop._shown_targets().size(),
		"Hợp thành shows the equipment row and the owned attribute stones")
	await _mouse_click(attack_cell.get_global_rect().get_center())
	_check(workshop.stone_id == Stones.key("attack", 1) and not workshop.action_button.disabled,
		"Clicking a stone puts it on the Hợp thành bench")
	# A level 1 stone is 80% on its own; the 25% charm makes this click certain.
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.LUCKY] = 1
		return OK)
	workshop.lucky = Stones.LUCKY
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	_check(int(Profile.item_record(Profile.load_profile(), compose_target).get("composition", {}).get("attack", 0)) == 1
		and workshop.banner.visible and workshop.status.text.begins_with("Thành công"),
		"Hợp thành raises the attribute rank and shows the result")
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.key("attack", 3)] = 1
		data.stones[Stones.LUCKY_15] = 1
		return OK)
	workshop.profile = Profile.load_profile()
	workshop.lucky = ""
	workshop.shown_luck = Stones.LUCKY_15
	workshop._choose_stone(Stones.key("attack", 3))
	await _mouse_click(workshop.charm_buttons[0].get_global_rect().get_center())
	_check(workshop.lucky == Stones.LUCKY_15 and workshop._compose_luck() == Stones.LUCKY_15
		and not workshop.action_button.disabled, "The Hợp thành bench takes a luck charm")
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	_check(Stones.count(Profile.load_profile(), Stones.LUCKY_15) == 0 and workshop.banner.visible,
		"Hợp thành spends the luck charm on the attempt")
	# Dung luyện: four level 1 stones become one level 2, and the bench follows the new stone.
	var level_two := Stones.count(Profile.load_profile(), Stones.key("enhance", 2))
	workshop._switch(2)
	for cell in workshop.prop_cells:
		if cell.get_meta("stone_id") == Stones.key("enhance", 1):
			await _mouse_click(cell.get_global_rect().get_center())
	_check(workshop.stone_id == Stones.key("enhance", 1) and not workshop.action_button.disabled,
		"Dung luyện puts four stones of one tier on the bench")
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	_check(Stones.count(Profile.load_profile(), Stones.key("enhance", 2)) == level_two + 1
		and Stones.count(Profile.load_profile(), Stones.key("enhance", 1)) == 0
		and workshop.stone_id == Stones.key("enhance", 2) and workshop.status.text.begins_with("Đã dung luyện"),
		"Dung luyện turns four stones into the next tier")
	# Di chuyển: two weapons swap level and Hợp thành; the fee is the higher level × 200 Gold.
	var swap_ids: PackedStringArray = workshop._weapon_ids()
	_check(swap_ids.size() >= 2, "The forge has two weapons to swap")
	var swap_a := swap_ids[0]
	var swap_b := swap_ids[1]
	Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = 5000
		var first := Profile.item_record(data, swap_a)
		first.enhance_level = 9
		first.enhance_xp = Stones.LEVEL_XP[9]
		first.composition = {"attack": 3}
		var second := Profile.item_record(data, swap_b)
		second.enhance_level = 3
		second.enhance_xp = Stones.LEVEL_XP[3]
		second.composition = {"luck": 2}
		return OK)
	workshop.profile = Profile.load_profile()
	workshop.transfer_a = ""
	workshop.transfer_b = ""
	workshop._switch(workshop.MODE_TRANSFER)
	_check(workshop.action_button.disabled and workshop.item_cells.size() == swap_ids.size(),
		"Di chuyển starts with empty slots and a disabled button")
	await _mouse_click(workshop.item_cells[0].get_global_rect().get_center())
	await _mouse_click(workshop.item_cells[1].get_global_rect().get_center())
	_check(workshop.transfer_a == swap_a and workshop.transfer_b == swap_b and not workshop.action_button.disabled
		and Economy.transfer_fee(workshop.profile, swap_a, swap_b) == 9 * Economy.TRANSFER_FEE_PER_LEVEL,
		"Clicking two weapons fills A then B and prices the swap by the higher level")
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	var swapped := Profile.load_profile()
	_check(Stones.enhance_level(Profile.item_record(swapped, swap_a), 12) == 3
		and Stones.enhance_level(Profile.item_record(swapped, swap_b), 12) == 9
		and int(Profile.item_record(swapped, swap_a).composition.get("luck", 0)) == 2
		and int(Profile.item_record(swapped, swap_b).composition.get("attack", 0)) == 3
		and Economy.balance(swapped, "gold") == 5000 - 9 * Economy.TRANSFER_FEE_PER_LEVEL
		and workshop.banner.visible and workshop.status.text.begins_with("Đã đổi"),
		"Di chuyển swaps level and Hợp thành, charges the fee and shows the result")
	var swap_receipt := Profile.new_id()
	_check(Economy.transfer(swap_a, swap_b, swap_receipt) == OK
		and Economy.transfer(swap_a, swap_b, swap_receipt) == ERR_ALREADY_EXISTS
		and Economy.transfer(swap_a, swap_a, Profile.new_id()) != OK
		and Stones.enhance_level(Profile.item_record(Profile.load_profile(), swap_a), 12) == 9,
		"A replayed receipt and a same-weapon swap change nothing")
	Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = 100
		return OK)
	workshop.profile = Profile.load_profile()
	workshop._build()
	_check(workshop.action_button.disabled and Economy.transfer_problem(workshop.profile, swap_a, swap_b).begins_with("Thiếu"),
		"Di chuyển blocks when Gold is short")
	workshop.transfer_a = ""
	workshop.transfer_b = ""
	# Empty Hợp thành bench leads to the shop; the stock the bag checks need comes back afterwards.
	Profile.update(func(data: Dictionary) -> Error:
		for family: String in Stones.FAMILIES:
			for tier in range(1, Stones.MAX_TIER + 1):
				if family != "enhance":
					data.stones.erase(Stones.key(family, tier))
		return OK)
	workshop.profile = Profile.load_profile()
	workshop._switch(1)
	_check(workshop.prop_cells.is_empty() and workshop.action_button.text == "Mua đá",
		"An empty Hợp thành bench offers the shop")
	await _mouse_click(workshop.action_button.get_global_rect().get_center())
	_check(menu.current_page == "shop", "Mua đá opens the shop")
	Profile.update(func(data: Dictionary) -> Error:
		data.stones = kept_stones
		return OK)
	# The shop covers the toolbar, so go back to the workshop the way its close button would.
	menu.open("forge")
	await _frames(2)
	menu.workshop._switch(menu.workshop.MODE_GLASS)
	await _mouse_click(menu.workshop.action_button.get_global_rect().get_center())
	_check(Profile.is_active(Profile.item_record(Profile.load_profile(), Economy.CRAFT_ITEM)),
		"The workshop crafts Kính Lam through the gold wallet")
	await _mouse_click(menu.toolbar.bag.get_global_rect().get_center())
	browser.show_owned("outfit_male_pilot")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(Profile.loadout(Profile.load_profile()).get("outfit") == "outfit_male_pilot",
		"The bag saves the active outfit slot")
	var before_hair := Profile.loadout(Profile.load_profile())
	browser.show_owned("hair_bob")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.rig.loadout.get("hair") == "hair_bob"
		and browser.rig._profile_look().get("hair") == ProfileArt.HAIR_IDS.hair_short,
		"A worn Set covers the Bob picked in the bag")
	_check(Profile.loadout(Profile.load_profile()).get("hair") == "hair_bob",
		"Bob persists after saving from the bag")
	browser.show_owned("hair_tousled")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	var under_set: Dictionary = browser.rig.loadout.duplicate()
	under_set.erase("outfit")
	_check(Catalog.fitting_look(under_set).get("hair") == "hair_tousled",
		"The registered Tousled hair waits under the Set")
	_check(Profile.loadout(Profile.load_profile()).get("hair") == "hair_tousled",
		"Tousled persists after saving from the bag")
	_check(Profile.save_loadout(Profile.load_profile(), before_hair) == OK, "Restore hair after checking the bag")
	browser.show_page(Profile.load_profile())
	await _check_wardrobe_tabs(browser)
	await _check_bag_keyboard_and_empty(browser)
	await _mouse_click(browser.close_button.get_global_rect().get_center())
	await _mouse_click(menu.toolbar.settings.get_global_rect().get_center())
	var motion_before: bool = menu.profile.get("reduced_motion", false)
	await _mouse_click(menu.reduce_motion.get_global_rect().get_center())
	_check(Profile.load_profile().get("reduced_motion") != motion_before, "Reduced motion persists in the profile")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _frames(2)
	_check(menu.current_page == "person" and menu.page_stack == ["person"],
		"Escape closes Settings and shows the Person card that was open under it")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _frames(2)
	var focused := get_root().gui_get_focus_owner()
	_check(menu.current_page == "home" and menu.page_stack.is_empty() and focused != null and focused.is_visible_in_tree(),
		"A second Escape returns to the lobby with focus on a visible control")
	menu.open_from_dock("bag")
	await _frames(2)
	menu.open("forge")
	await _frames(2)
	menu.close_page()
	await _frames(2)
	_check(menu.current_page == "bag" and menu.browser.visible and menu.page_stack == ["bag"],
		"Closing the Workshop opened from the bag shows the bag again")
	await _mouse_click(Vector2(6, 536))
	await _frames(2)
	_check(menu.current_page == "home" and not menu.browser.visible and lobby.area_buttons.duel.visible
		and not lobby.area_buttons.duel.disabled and lobby.quick_duel.visible,
		"A click outside the bag window closes it and the lobby can open a room again")
	lobby.area_buttons.duel.grab_focus()

	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await _wait_for_scene("Hub")
	_check(current_scene.name == "Hub" and current_scene.mode == 0, "Enter opens the focused duel tab")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _wait_for_scene("Lobby")

	await _mouse_click(current_scene.area_buttons["practice"].get_global_rect().get_center())
	await _wait_for_scene("Hub")
	_check(current_scene.name == "Hub" and current_scene.mode == 1, "The practice button opens the practice tab")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _wait_for_scene("Lobby")

	var map = current_scene
	_check(map.area_buttons.size() == 9, "The island lobby has nine buildings")
	var locked := ["airship_dock", "hall_of_fame", "wind_academy", "team_arena", "wind_cave"]
	_check(locked.all(func(key: String) -> bool: return not map._info[key].data.open and map._info[key].layer.visible),
		"Five buildings are locked and drawn greyed")
	map.area_buttons.duel.grab_focus()
	_key(KEY_LEFT, true)
	_key(KEY_LEFT, false)
	await _frames(2)
	var left_of: Button = map.get_viewport().gui_get_focus_owner()
	_check(map.area_buttons.values().has(left_of) and left_of != map.area_buttons.duel
		and left_of.get_global_rect().get_center().x < map.area_buttons.duel.get_global_rect().get_center().x,
		"Left moves focus to a building west of the arena")
	map.area_buttons.airship_dock.grab_focus()
	await _frames(2)
	_check(map.hint.visible and map.hint.get_node("Text").text == "Sắp có · Đấu mạng", "A focused locked building shows its Sắp có card")
	_check(not Rect2(864, 81, 96, 351).intersects(map.hint.get_global_rect()) and not Rect2(0, 0, 960, 49).intersects(map.hint.get_global_rect()),
		"The hover card stays clear of the HUD zones")
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await _frames(3)
	_check(current_scene == map and map.player_menu.current_page == "home", "A locked building does not open anything")
	var arena_tag: Rect2 = map._info.duel.tag
	_check(map.area_buttons.duel._has_point(arena_tag.get_center() - map.area_buttons.duel.position)
		and not map.area_buttons.duel._has_point(Vector2.ZERO), "The arena hit area follows its label and outline")
	map.area_buttons.forge.grab_focus()
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await _frames(3)
	_check(map.player_menu.current_page == "forge", "The forge building opens the workshop")
	map.player_menu.open("home")
	await _mouse_click(map.area_buttons.market.get_global_rect().position + map._info.market.tag.get_center() - map.area_buttons.market.position)
	_check(map.player_menu.current_page == "shop", "The cloud market opens the shop")
	map.player_menu.open("home")
	await _frames(2)
	_check(map.player_menu.side_buttons.size() == 2, "The right column keeps Sự kiện and Xếp hạng as coming soon")
	for key in map.player_menu.side_buttons:
		var side: Button = map.player_menu.side_buttons[key]
		_check(side.disabled and side.mouse_default_cursor_shape == Control.CURSOR_FORBIDDEN,
			"The locked %s side button is disabled like the locked dock tiles" % key)
	var gate_matches := true
	for key in map._info:
		var building_id: String = map._info[key].data.id
		gate_matches = gate_matches and map.Gate.BUILDINGS.has(building_id) \
			and map._info[key].data.open == map.Gate.building_open(building_id)
	_check(gate_matches, "Every lobby building takes its open state from the feature gate")
	await _mouse_click(map.player_menu.toolbar.quest.get_global_rect().get_center())
	_check(map.player_menu.current_page == "home" and map.player_menu.hint.visible, "The locked Nhiệm vụ dock tile only shows its Sắp có card")
	await _mouse_click(map.player_menu.side_buttons.event.get_global_rect().get_center())
	_check(map.player_menu.current_page == "home" and map.player_menu.hint.visible, "A locked side button only shows its Sắp có card")
	map.area_buttons.duel.grab_focus()
	_key(KEY_TAB, true)
	_key(KEY_TAB, false)
	await _frames(2)
	_check(current_scene.area_buttons["practice"].has_focus(), "Tab moves focus from the arena to the practice range")
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await _wait_for_scene("Hub")
	_check(current_scene.name == "Hub" and current_scene.mode == 1, "Enter opens the focused practice tab")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _wait_for_scene("Lobby")

	await _mouse_click(current_scene.quick_duel.get_global_rect().get_center())
	await _wait_for_scene("Hub")
	_check(current_scene.name == "Hub" and current_scene.mode == 0, "Đấu ngay opens the duel tab")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _wait_for_scene("Lobby")

	var arena: Button = current_scene.area_buttons["duel"]
	await _mouse_click(arena.get_global_rect().position + current_scene._info.duel.bounds.get_center() - arena.position)
	await _wait_for_scene("Hub")


func _bag_sizes(browser: Control) -> Array:
	var small := []
	var nodes: Array[Node] = [browser.panel]
	while not nodes.is_empty():
		var node: Node = nodes.pop_back()
		nodes.append_array(node.get_children())
		if not node is Control or not node.is_visible_in_tree():
			continue
		var points := 99
		if node is RichTextLabel:
			points = node.get_theme_font_size("normal_font_size")
		elif node is Label and not node.text.is_empty():
			points = node.get_theme_font_size("font_size")
		elif node is Button:
			# SD-15 Pha F follows concept 02: compact 17–23 px buttons on desktop, 10 px text floor.
			if node.get_parent() != browser.grid and not node.text.is_empty() and node.size.y < 17:
				small.append("%s %dpx tall" % [node.text, node.size.y])
			if not node.text.is_empty():
				points = node.get_theme_font_size("font_size")
		if points < 10:
			small.append("%s %dpx" % [node.get("text"), points])
	return small


func _check_wardrobe_tabs(browser: Control) -> void:
	var base := Profile.loadout(Profile.load_profile())
	_check(base.outfit == "outfit_male_pilot" and base.get("shirt") == "shirt_pilot",
		"A saved Set keeps the underlying clothing")
	# The new profile already wears the Pilot kit under the Set (A6): take it off, then put it back.
	browser.show_owned("shirt_pilot")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(not browser.draft.has("shirt") and not browser.draft.has("pants") and browser.draft.outfit == base.outfit,
		"Taking the Kit off keeps the worn Set")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.draft.get("shirt") == "shirt_pilot"
		and browser.draft.pants == "piece_outfit_male_pilot_pants"
		and browser.draft.boots == "piece_outfit_male_pilot_boots" and browser.draft.outfit == base.outfit,
		"An approved Kit changes all three garments under the worn Set")
	browser.show_owned("outfit_male_wind_ninja")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(browser.rig.loadout.outfit == "outfit_male_wind_ninja" and browser.draft.get("hair", "") == base.get("hair", ""),
		"The preview displays the selected Set, and base hair stays equipped")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	_check(not browser.draft.has("outfit") and browser.draft.boots == "piece_outfit_male_pilot_boots",
		"Removing the Set reveals all three kit pieces")
	await _mouse_click(browser.bag_tabs.gear.get_global_rect().get_center())
	browser.show_owned("weapon_cannon")
	var owned_demo: Array = Catalog.DEMO_WEAPONS.filter(func(id: String) -> bool:
		return not Profile.item_record(Profile.load_profile(), id).is_empty())
	_check(Array(browser.visible_ids).slice(0, owned_demo.size()) == owned_demo and "weapon_boomerang" not in browser.visible_ids,
		"Trang bị opens with the owned demo weapons, then gear with stats")
	browser.show_owned(Catalog.DEMO_DEFAULT_WEAPON)
	await _frames(2)
	var weapon_column: Array[Control] = [browser.detail_note, browser.detail_status,
		browser.detail_action, browser.secondary_action]
	var column_clear: bool = browser.selected_id == Catalog.DEMO_DEFAULT_WEAPON
	for i in weapon_column.size():
		column_clear = column_clear and browser.detail_panel.get_global_rect().encloses(weapon_column[i].get_global_rect())
		for j in range(i + 1, weapon_column.size()):
			column_clear = column_clear and not weapon_column[i].get_global_rect().intersects(weapon_column[j].get_global_rect())
	_check(column_clear and browser.secondary_action.size.y >= 30,
		"The default weapon opens its detail controls apart from each other")
	_check(_bag_sizes(browser).is_empty(), "Weapon menu text is at least 10 px and its buttons at least 17 px: %s" % [_bag_sizes(browser)])
	browser.show_owned("weapon_cannon")
	await _mouse_click(browser.detail_action.get_global_rect().get_center())
	await _mouse_click(browser.bag_tabs.props.get_global_rect().get_center())
	_check(browser.visible_ids.has(Stones.key("enhance", 1)) and not browser.visible_ids.has("prop_0")
		and browser.draft.weapon == "weapon_cannon", "The Props tab contains owned stones and retains the draft")
	# Battle items (Băng, Kích nộ, +1…) are bought in the Room and used in a match, never kept in the Bag.
	_check(Array(browser.visible_ids).all(func(id: String) -> bool: return not id.begins_with("preview_")),
		"The Props tab holds no battle items")
	browser.show_owned(Stones.key("enhance", 1))
	_check(browser.detail_name.text == "Đá cường hóa cấp 1" and browser.detail_action.text == "Mở Xưởng",
		"Stone details open the correct service")
	var saved := Profile.loadout(Profile.load_profile())
	_check(saved.weapon == "weapon_cannon" and saved.shirt == "shirt_pilot"
		and saved.boots == "piece_outfit_male_pilot_boots", "Kit and weapon persist after saving from Props")
	_check(Profile.save_loadout(Profile.load_profile(), base) == OK, "The smoke profile restores the previous loadout")
	browser.show_page(Profile.load_profile())


## SD-15 final checklist: Tab order follows what the eye reads, the bag works without a mouse,
## reduced motion freezes the slot glow and every empty state explains itself.
func _check_bag_keyboard_and_empty(browser: Control) -> void:
	await _mouse_click(browser.bag_tabs.fashion.get_global_rect().get_center())
	await _frames(2)
	var ring: Array[Control] = []
	var focus: Control = browser.bag_tabs.props
	for step in 80:
		focus = focus.find_next_valid_focus()
		if focus == null or ring.has(focus):
			break
		ring.append(focus)
	# Pha E: the item menu (and its action button) is open once a cell is chosen.
	browser._choose(0)
	await _frames(2)
	focus = browser.bag_tabs.props
	ring.clear()
	for step in 80:
		focus = focus.find_next_valid_focus()
		if focus == null or ring.has(focus):
			break
		ring.append(focus)
	var first_card: Control = browser.cards[0]
	var marks := [ring.find(browser.detail_action), ring.find(browser.sort_button), ring.find(browser.close_button),
		ring.find(browser.page_tabs[0]), ring.find(browser.fit_tiles[0]), ring.find(browser.fit_tiles[5]),
		ring.find(browser.hide_checks.hat), ring.find(first_card)]
	var ordered := not marks.has(-1)
	for i in range(1, marks.size()):
		ordered = ordered and marks[i] > marks[i - 1]
	_check(ordered, "Bag Tab order runs item menu, Sort, ×, pages, slots, Ẩn, grid: %s" % [marks])
	var pages_wip: bool = not browser.page_tabs[0].disabled
	for index in range(1, browser.page_tabs.size()):
		var page: Button = browser.page_tabs[index]
		pages_wip = pages_wip and page.disabled and page.focus_mode == Control.FOCUS_NONE \
			and page.tooltip_text.ends_with("Tính năng đang được phát triển") and not ring.has(page)
	_check(pages_wip, "Unbuilt bag pages are disabled, out of the Tab ring, and say they are in development")
	var titles: Array = browser.panel.find_children("*", "Button", true, false).filter(func(node: Node) -> bool: return node.text == "Danh hiệu")
	_check(titles.size() == 1 and titles[0].disabled and not ring.has(titles[0]), "The Danh hiệu button is locked like the unbuilt bag pages")
	var dash_fields: Array = browser.panel.find_children("*", "Label", true, false).filter(func(node: Node) -> bool: return node.text.ends_with("—"))
	_check(dash_fields.is_empty(), "The bag name band hides rank, guild, post and merit until they exist")
	var name_band := browser.panel.find_child("NameBand", false, false) as Control
	_check(name_band != null and name_band.size.y < 30.0, "The bag name band keeps one row while its other fields are hidden")

	var saved := Profile.loadout(Profile.load_profile())
	var target := ""
	for id in browser.visible_ids:
		if browser.draft.get(Catalog.item(id).get("slot_type", "")) != id and Catalog.item(id).get("slot_type") in ["hat", "glasses"]:
			target = id
			break
	var target_card: Button = browser.cards[browser.visible_ids.find(target)]
	target_card.grab_focus()
	for press in 2:
		_key(KEY_ENTER, true)
		_key(KEY_ENTER, false)
		await _frames(2)
	var worn: bool = browser.draft.get(Catalog.item(target).slot_type) == target
	_check(worn and Profile.loadout(Profile.load_profile()).get(Catalog.item(target).slot_type) == target,
		"Keyboard alone wears a %s and saves it at once" % target)
	_check(Profile.save_loadout(Profile.load_profile(), saved) == OK, "The smoke profile restores the loadout after the keyboard save")
	browser.show_page(Profile.load_profile())
	await _frames(2)

	var reduced: bool = Rig.reduced_motion
	Rig.reduced_motion = true
	browser.show_owned(target)
	var before: float = browser.fit_pulse
	await _frames(12)
	var frozen: bool = browser.fit_pulse == before and browser._fit_target() != ""
	Rig.reduced_motion = false
	await _frames(12)
	_check(frozen and browser.fit_pulse != before, "Reduced motion stops the lit-slot pulse; normal motion runs it")
	Rig.reduced_motion = reduced

	var empty_slots := 0
	for index in browser.fit_tiles.size():
		if browser.fit_tiles[index].tooltip_text.contains("Trống"):
			empty_slots += 1
	var demo: Dictionary = Catalog.demo_loadout(browser.draft)
	var expect_empty := 0
	for slot in browser.FIT_SLOTS:
		if demo.get("shirt" if slot == "kit" else slot, "").is_empty():
			expect_empty += 1
	_check(empty_slots == expect_empty and browser.fit_tiles[0].tooltip_text.contains("Bấm để xem"),
		"Slot tooltips name what is worn or say Trống, and tell what a click does")
	_check(browser._empty_text().contains("Cửa hàng") and browser.empty_label.text.is_empty()
		and not browser.empty_label.visible, "An empty tab would say where to get items; a full one shows no note")

	var lapsed := ""
	for record in browser.profile.items:
		if record is Dictionary and Catalog.can_equip(record.get("item_id", "")) \
				and Catalog.item(record.item_id).get("slot_type") != "weapon":
			lapsed = record.item_id
			record.expires_at = int(Time.get_unix_time_from_system()) - 60
			break
	browser.show_owned(lapsed)
	await _frames(2)
	var lapsed_card: Button = browser.cards[browser.visible_ids.find(lapsed)]
	_check(browser.detail_compare.get_parsed_text().begins_with("Hết hạn")
		and lapsed_card.tooltip_text.contains("Hết hạn") and not browser._wears_hint(),
		"An expired item says why it cannot be worn, on the tile and in the detail strip")
	_check(not browser.draft.values().has(lapsed) and not browser.committed.values().has(lapsed)
		and browser.draft == browser.committed, "Gear that expires while the bag is open leaves its slot without a false unsaved change")
	browser.show_page(Profile.load_profile())
	await _frames(2)

	browser.draft.weapon = "weapon_dart"
	browser.committed.weapon = "weapon_dart"
	await _mouse_click(browser.bag_tabs.gear.get_global_rect().get_center())
	browser.show_owned(Catalog.DEMO_DEFAULT_WEAPON)
	await _frames(2)
	var fallback_tile: Button = browser.cards[browser.visible_ids.find(Catalog.DEMO_DEFAULT_WEAPON)]
	_check(browser.detail_status.text == "Đang dùng · vũ khí mặc định" and fallback_tile.is_visible_in_tree(),
		"A hidden saved weapon shows the default weapon as the weapon in use, as the match does")
	browser.show_page(Profile.load_profile())
	await _mouse_click(browser.bag_tabs.fashion.get_global_rect().get_center())
	await _frames(2)




## SD-15 D9: wearing saves at once, so a check that wore something puts the earlier set back.
func _restore_bag(browser: Control, loadout: Dictionary) -> void:
	Profile.save_loadout(Profile.load_profile(), loadout)
	browser.show_page(Profile.load_profile())
	await _frames(2)
