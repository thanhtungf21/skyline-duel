extends RefCounted

const Catalog = preload("res://equipment/catalog.gd")
const HandLayer = preload("res://equipment/hand_layer.gd")
const AvatarRig = preload("res://equipment/avatar_rig.gd")
const Profile = preload("res://equipment/profile.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Level = preload("res://equipment/character_level.gd")
const MatchRules = preload("res://battle/match_rules.gd")

enum Action { CRAFT, BUY, RENEW }
enum StoneAction { ENHANCE, COMPOSE, MERGE }

const FORGE_ITEM := "shirt_pilot"
## Admin stat bonus saved in the profile by the debug panel (SD-14), added on top of gear.
const ADMIN_STAT_KEYS := ["attack", "defence", "agility", "luck", "max_hp"]
const ADMIN_STAT_LIMIT := 9999
const CRAFT_ITEM := "glasses_lam"
const SHOP_ITEM := "hat_aviator"
## Hộ giáp of a hat or shirt grows ×1.1 per enhance level, like DDTank 4.1 `GamePlayer.GetBaseDefence`
## (`getHertAddition`: round(base × 1.1^level) − base). Thủ does not change with the level.
const GUARD_ENHANCE_MULTIPLIER := 1.10
const WEAPON_ENHANCE_MULTIPLIER := 1.10
const ATTRIBUTE_KEYS := ["attack", "defence", "agility", "luck"]
const SHARDS_PER_CRAFT := 2
const REWARD_GOLD := 40
const BATTLE_ITEM_PRICE := 50
const REWARD_SHARDS := 1
const REWARD_GOLD_BONUSES := [0, 10, 20]
const CHANGES := {
	Action.CRAFT: {"gold": -100},
}


static func balance(profile: Dictionary, currency: String) -> int:
	return int(profile.wallet[currency])


static func buy_battle_items(count: int) -> Error:
	if count < 0 or count > 6:
		return ERR_INVALID_PARAMETER
	return Profile.update(_buy_battle_items.bind(count)) if count > 0 else OK


static func _buy_battle_items(profile: Dictionary, count: int) -> Error:
	var cost := count * BATTLE_ITEM_PRICE
	if balance(profile, "gold") < cost:
		return ERR_UNAVAILABLE
	_record(profile, "battle_items", {"gold": -cost}, int(Time.get_unix_time_from_system()))
	return OK


## Gold price of one forge charm, sold at the Workshop like gunny-online's forge shop.
static func charm_price(charm_id: String) -> int:
	return int(Stones.CHARMS.get(charm_id, {}).get("price", 0))


static func charm_problem(profile: Dictionary, charm_id: String) -> String:
	if not Stones.CHARMS.has(charm_id):
		return "Không bán món này"
	if Stones.count(profile, charm_id) >= Stones.MAX_CHARMS:
		return "Đã đủ %d bùa" % Stones.MAX_CHARMS
	if balance(profile, "gold") < charm_price(charm_id):
		return "Thiếu Vàng"
	return ""


static func buy_charm(charm_id: String) -> Error:
	return Profile.update(_buy_charm.bind(charm_id))


static func _buy_charm(profile: Dictionary, charm_id: String) -> Error:
	if not charm_problem(profile, charm_id).is_empty():
		return ERR_UNAVAILABLE
	if not profile.has("stones"):
		profile.stones = {}
	profile.stones[charm_id] = Stones.count(profile, charm_id) + 1
	_record(profile, "buy_charm", {"gold": -charm_price(charm_id)}, int(Time.get_unix_time_from_system()))
	profile.ledger[-1].item_id = charm_id
	return OK


static func level(profile: Dictionary) -> int:
	return int(Profile.item_record(profile, FORGE_ITEM).get("enhance_level", 0))


static func gear_stats(profile: Dictionary, loadout: Dictionary) -> Dictionary:
	var stats := Catalog.stats(loadout)
	var bonus := upgrade_stats(profile, loadout)
	for stat in bonus:
		stats[stat] = int(stats.get(stat, 0)) + bonus[stat]
	var weapon := Catalog.item(loadout.get("weapon", ""))
	var attributes := weapon_attributes(weapon, weapon_level(profile, weapon))
	for stat in attributes:
		stats[stat] += attributes[stat]
	var admin := admin_stat_bonus(profile)
	for stat in admin:
		stats[stat] = int(stats.get(stat, 0)) + admin[stat]
	return stats


## Sanitised admin stat bonus of a profile; all zero when the debug panel never set one.
static func admin_stat_bonus(profile: Dictionary) -> Dictionary:
	var saved: Variant = profile.get("admin_stats", {})
	var bonus := {}
	for key: String in ADMIN_STAT_KEYS:
		var value: Variant = saved.get(key, 0) if saved is Dictionary else 0
		bonus[key] = clampi(int(value) if value is int or value is float else 0, 0, ADMIN_STAT_LIMIT)
	return bonus


## Slots whose items take Hợp thành stones (+10 per tier, +10 … +50, to Công, Thủ, Nhanh, May), whatever their `kind`.
## Ring and bracelet are listed ahead of the day they open.
const FORGE_SLOTS := ["hat", "shirt", "glasses", "ring", "bracelet", "weapon"]
## Slots that also take Cường hóa: a hat or shirt raises its Hộ giáp, a weapon its damage.
const ENHANCE_SLOTS := ["hat", "shirt", "weapon"]


static func can_forge(definition: Dictionary) -> bool:
	return definition.get("slot_type") in FORGE_SLOTS and not definition.get("avatar_only", false) \
		and Catalog.can_equip(definition.item_id)


static func can_enhance(definition: Dictionary) -> bool:
	return definition.get("slot_type") in ENHANCE_SLOTS and can_forge(definition)


## Hộ giáp the enhance level adds to a hat or shirt: round(base × 1.1^level) − base, base from the item's own stats.
static func guard_bonus(item_id: String, level: int) -> int:
	var base := float(Catalog.item_stats(item_id).get("guard", 0))
	return roundi(base * pow(GUARD_ENHANCE_MULTIPLIER, level) - base)


static func upgrade_stats(profile: Dictionary, loadout: Dictionary) -> Dictionary:
	var bonus := {"attack": 0, "defence": 0, "agility": 0, "luck": 0, "guard": 0}
	for slot in FORGE_SLOTS:
		var id: String = loadout.get(slot, "")
		if not can_forge(Catalog.item(id)):
			continue
		var record := Profile.item_record(profile, id)
		if not Profile.is_active(record):
			continue
		if slot in ["hat", "shirt"]:
			bonus.guard += guard_bonus(id, clampi(int(record.get("enhance_level", 0)), 0, Stones.ARMOR_MAX_LEVEL))
		var composition: Dictionary = record.get("composition", {})
		for attribute in ATTRIBUTE_KEYS:
			bonus[attribute] += clampi(int(composition.get(attribute, 0)), 0, Stones.MAX_TIER) * Stones.COMPOSE_PER_TIER
	return bonus


static func weapon_damage(definition: Dictionary, enhance_level: int) -> int:
	var base_damage := float(definition.get("combat", {}).get("damage", MatchRules.BASE_DAMAGE))
	return roundi(base_damage * pow(WEAPON_ENHANCE_MULTIPLIER, enhance_level))


static func weapon_level(profile: Dictionary, definition: Dictionary) -> int:
	var id: String = definition.get("item_id", "")
	var record := Profile.item_record(profile, id)
	if not Profile.is_active(record):
		return 0
	var xp := Stones.enhancement_xp(record, Stones.WEAPON_MAX_LEVEL)
	return Stones.level_for_xp(xp, Stones.WEAPON_MAX_LEVEL)


static func weapon_attributes(definition: Dictionary, enhance_level: int) -> Dictionary:
	var id: String = definition.get("item_id", "")
	var base: Dictionary = Catalog.item(id).get("attributes", {})
	var percent := 156 if enhance_level >= 12 else (120 if enhance_level >= 8 else 100)
	var values := {}
	for stat in ATTRIBUTE_KEYS:
		values[stat] = floori(int(base.get(stat, 0)) * percent / 100.0)
	return values


## Totals the bag and the lobby profile card show for a loadout (SD-15). Stats and combat values
## come from the same calls the match uses, so the screens and the duel never disagree.
static func profile_summary(profile: Dictionary, loadout: Dictionary) -> Dictionary:
	var xp := int(profile.get("xp", 0))
	var level := Level.level_for_xp(xp)
	var gear := loadout.duplicate()
	var weapon := Catalog.weapon(loadout)
	gear.weapon = weapon.item_id
	var stats := gear_stats(profile, gear)
	return {
		"level": level,
		"progress": Level.progress(xp),
		"stats": stats,
		"combat": weapon_combat(profile, gear, level),
		"power": combat_power(profile, gear, level),
		"stamina": MatchRules.stamina_for_agility(int(stats.agility)),
		"sources": {
			"Trang bị": Catalog.stats(gear),
			"Cường hóa": upgrade_stats(profile, gear),
			"Vũ khí": weapon_attributes(weapon, weapon_level(profile, weapon)),
			"Quản trị": admin_stat_bonus(profile),
		},
	}


## DDTank41 `GamePlayer.UpdateFightPower()` (commit 7fcb552): a show-off number, not a match rule.
## armor is the hat and shirt guard (Hộ giáp, SD-16). The match also reduces damage with it (4.1 layers).
static func fight_power(stat_total: int, weapon_damage: float, armor: float, hp: int) -> int:
	var power := (stat_total + 1000) * (pow(weapon_damage, 3) + 3.5 * pow(armor, 3)) / 100_000_000.0 + hp * 0.95
	return maxi(0, int(power))


## Lực chiến of a loadout at the profile's level, from the same stats, weapon damage and HP the match uses.
static func combat_power(profile: Dictionary, loadout: Dictionary, level := 0) -> int:
	if level <= 0:
		level = Level.level_for_xp(int(profile.get("xp", 0)))
	var weapon := Catalog.weapon(loadout)
	var gear := loadout.duplicate()
	gear.weapon = weapon.item_id
	var stats := gear_stats(profile, gear)
	var total := 0
	for stat in ATTRIBUTE_KEYS:
		total += int(stats.get(stat, 0))
	var hp := Level.max_hp(level, int(stats.defence)) + maxi(0, int(stats.get("max_hp", 0)))
	return fight_power(total, weapon_damage(weapon, weapon_level(profile, weapon)), float(stats.get("guard", 0)), hp)


## Fair and progression rooms use the same hold geometry.
static func weapon_config(loadout: Dictionary) -> Dictionary:
	var weapon := Catalog.weapon(loadout)
	var combat: Dictionary = weapon.get("combat", {}).duplicate(true)
	combat.merge(weapon.get("hold", {}).duplicate(true), true)
	# Where this body's throw lets go: thrown weapons launch there, and so does the Bay plane whatever
	# the weapon (SD-11, MatchRules.muzzle_offset).
	var throw_point := HandLayer.throw_release(-1)
	var look := Catalog.ProfileArt.look(Catalog.battle_look(loadout))
	var body: int = look.get("body", -1)
	if Catalog.StyleB.applies(look) and HandLayer.can_kneel(body):
		throw_point = HandLayer.throw_release(body)
		if HandLayer.weapon(weapon).get("action") == "throw":
			combat.launch_point = [throw_point.x, throw_point.y]
	combat.throw_launch_point = [throw_point.x, throw_point.y + AvatarRig.GROUND_SINK]
	var launch: Array = combat.get("launch_point", [])
	if launch.size() == 2:
		combat.launch_point = [launch[0], float(launch[1]) + AvatarRig.GROUND_SINK]
	return combat


## Seat config for MatchRules. level > 0 adds max_hp from the level table, Defence and gear (SD-13);
## level 0 leaves max_hp out so the rules use the Fair room value.
static func weapon_combat(profile: Dictionary, loadout: Dictionary, level := 0) -> Dictionary:
	var weapon := Catalog.weapon(loadout)
	var combat := weapon_config(loadout)
	var combat_loadout := loadout.duplicate()
	combat_loadout.weapon = weapon.item_id
	var stats := gear_stats(profile, combat_loadout)
	combat.damage = weapon_damage(weapon, weapon_level(profile, weapon))
	combat.attack_multiplier = 1.0 + stats.attack / 1000.0
	combat.guard = float(stats.get("guard", 0))
	combat.defence = float(stats.defence)
	# Display value only: same formula the match uses.
	combat.armor = MatchRules.damage_reduction(combat.guard, combat.defence)
	combat.agi = stats.agility
	combat.luck = int(stats.luck)
	combat.crit = MatchRules.crit_chance(combat.luck, int(stats.attack))
	combat.crit_mult = MatchRules.crit_multiplier(combat.luck)
	if level > 0:
		combat.max_hp = Level.max_hp(level, stats.defence) + maxi(0, int(stats.get("max_hp", 0)))
	return combat


static func price(action: Action, item_id := SHOP_ITEM) -> int:
	var offer := Catalog.offer(item_id)
	return int(offer.get("renew_price" if action == Action.RENEW else "price", 0))


static func problem(profile: Dictionary, action: Action, item_id := SHOP_ITEM) -> String:
	match action:
		Action.CRAFT:
			if not Profile.item_record(profile, CRAFT_ITEM).is_empty():
				return "Đã có Kính Lam"
			if int(profile.glass_shards) < SHARDS_PER_CRAFT:
				return "Thiếu mảnh kính"
		Action.BUY:
			if price(action, item_id) == 0:
				return "Món này chưa bán"
			if not Profile.item_record(profile, item_id).is_empty():
				return "Đã sở hữu"
		Action.RENEW:
			var record := Profile.item_record(profile, item_id)
			if price(action, item_id) == 0 or not record.has("expires_at"):
				return "Món này không thể gia hạn"
	var delta := _delta(action, item_id)
	for currency in delta:
		var next := balance(profile, currency) + int(delta[currency])
		if next < 0:
			return "Thiếu %s" % {"gold": "Vàng", "premium": "Xu", "bound": "Xu khóa"}[currency]
		if next > Profile.MAX_BALANCE:
			return "Đã đạt giới hạn ví"
	return ""


static func transact(action: Action, item_id := SHOP_ITEM) -> Error:
	if not CHANGES.has(action) and action not in [Action.BUY, Action.RENEW]:
		return ERR_INVALID_PARAMETER
	return Profile.update(_transact.bind(action, item_id))


static func _delta(action: Action, item_id: String) -> Dictionary:
	if action in [Action.BUY, Action.RENEW]:
		return {"bound": -price(action, item_id)}
	return CHANGES[action]


static func _transact(profile: Dictionary, action: Action, item_id: String) -> Error:
	if not problem(profile, action, item_id).is_empty():
		return ERR_CANT_ACQUIRE_RESOURCE
	var now := int(Time.get_unix_time_from_system())
	match action:
		Action.CRAFT:
			profile.glass_shards = int(profile.glass_shards) - SHARDS_PER_CRAFT
			profile.items.append(Profile.new_item(CRAFT_ITEM))
		Action.BUY:
			var record := Profile.new_item(item_id)
			var days := int(Catalog.offer(item_id).get("days", 0))
			if days > 0:
				record.expires_at = now + days * 86400
			profile.items.append(record)
			var kit := Catalog.clothing_parts(item_id)
			for slot in ["pants", "boots"]:
				if kit.has(slot) and Profile.item_record(profile, kit[slot]).is_empty():
					profile.items.append(Profile.new_item(kit[slot]))
		Action.RENEW:
			var record := Profile.item_record(profile, item_id)
			record.expires_at = maxi(now, int(record.expires_at)) + int(Catalog.offer(item_id).days) * 86400
	var operation: String = Action.keys()[action].to_lower()
	_record(profile, operation, _delta(action, item_id), now)
	if action in [Action.BUY, Action.RENEW]:
		profile.ledger.back().item_id = item_id
	return OK


static func enhancement_cap(definition: Dictionary) -> int:
	return Stones.WEAPON_MAX_LEVEL if definition.get("slot_type") == "weapon" else Stones.ARMOR_MAX_LEVEL


static func stone_fee(action: StoneAction, tier: int) -> int:
	return [60, 80, 20][action] * tier


## `lucky` is the luck charm id for a Hợp thành attempt, "" for none; other actions ignore it.
static func stone_problem(profile: Dictionary, action: StoneAction, target_id: String, stone_id: String,
		lucky := "") -> String:
	var stone := Stones.item(stone_id)
	if stone.is_empty():
		return "Chọn đá"
	if action == StoneAction.MERGE:
		if stone.tier == Stones.MAX_TIER:
			return "Đá đã đạt cấp 5"
		if Stones.count(profile, Stones.key(stone.family, stone.tier + 1)) >= Profile.MAX_BALANCE:
			return "Kho đá đã đầy"
	else:
		var record := Profile.item_record(profile, target_id)
		var target := Catalog.item(target_id)
		if not (can_enhance(target) if action == StoneAction.ENHANCE else can_forge(target)) or not Profile.is_active(record):
			return "Chọn trang bị còn hiệu lực"
		if action == StoneAction.ENHANCE:
			return enhance_problem(profile, target_id, enhance_request(stone_id))
		else:
			if stone.family == "enhance":
				return "Chọn đá thuộc tính"
			if int(record.get("composition", {}).get(stone.family, 0)) >= stone.tier:
				return "Cần đá cấp cao hơn cho thuộc tính này"
			var luck := Stones.luck_charm(lucky)
			if not luck.is_empty() and Stones.count(profile, luck) < 1:
				return "Đã hết %s" % Stones.CHARMS[luck].name
	var count := Stones.MERGE_COUNT if action == StoneAction.MERGE else 1
	if Stones.count(profile, stone_id) < count:
		return "Cần %d viên cùng loại và cấp" % count
	if balance(profile, "gold") < stone_fee(action, stone.tier):
		return "Thiếu Vàng"
	return ""


static func use_stone(action: StoneAction, target_id: String, stone_id: String, receipt: String, lucky := "") -> Error:
	if action not in StoneAction.values() or receipt.is_empty():
		return ERR_INVALID_PARAMETER
	if action == StoneAction.ENHANCE:
		return enhance(target_id, enhance_request(stone_id), receipt)
	return Profile.update(_use_stone.bind(action, target_id, stone_id, receipt, randf(), lucky))


## Convenience request for 1–3 stones from a single stack.
static func enhance_request(stone_id: String, quantity := 1, lucky: Variant = "", protect := false) -> Dictionary:
	return {"stone": stone_id, "quantity": quantity, "lucky": Stones.luck_charm(lucky), "protect": protect}


static func _enhance_stacks(request: Dictionary) -> Dictionary:
	if request.has("stones"):
		var stacks: Variant = request.stones
		return stacks if stacks is Dictionary else {}
	return {str(request.get("stone", "")): int(request.get("quantity", 1))}


## Current level, the chance of the next attempt and the level after a miss; the forge screen and the
## transaction read the same numbers.
static func enhance_preview(profile: Dictionary, target_id: String, request: Dictionary) -> Dictionary:
	var cap := enhancement_cap(Catalog.item(target_id))
	var level := Stones.enhance_level(Profile.item_record(profile, target_id), cap)
	var chance := 0.0
	var stacks := _enhance_stacks(request)
	if level < cap and _enhance_stone_problem(stacks).is_empty():
		for id: String in stacks:
			chance += Stones.enhance_chance(level + 1, Stones.item(id).tier, stacks[id], request.get("lucky", ""))
		chance = minf(100.0, chance)
	return {"level": level, "next": mini(level + 1, cap), "cap": cap, "chance": chance,
		"miss": Stones.enhance_result(level, false, bool(request.get("protect", false)))}


static func enhance_problem(profile: Dictionary, target_id: String, request: Dictionary) -> String:
	var record := Profile.item_record(profile, target_id)
	var target := Catalog.item(target_id)
	if not can_enhance(target) or not Profile.is_active(record):
		return "Chọn trang bị còn hiệu lực"
	var cap := enhancement_cap(target)
	if Stones.enhance_level(record, cap) >= cap:
		return "Đã đạt +%d" % cap
	var stacks := _enhance_stacks(request)
	var issue := _enhance_stone_problem(stacks)
	if not issue.is_empty():
		return issue
	for id: String in stacks:
		if Stones.count(profile, id) < stacks[id]:
			return "Không đủ %s" % Stones.item(id).name
	var luck := Stones.luck_charm(request.get("lucky", ""))
	if not luck.is_empty() and Stones.count(profile, luck) < 1:
		return "Đã hết %s" % Stones.CHARMS[luck].name
	if request.get("protect", false) and Stones.count(profile, Stones.PROTECT) < 1:
		return "Đã hết Bùa bảo vệ"
	return ""


static func _enhance_stone_problem(stacks: Dictionary) -> String:
	if stacks.is_empty():
		return "Chọn đá cường hóa"
	var total := 0
	for id: Variant in stacks:
		if not id is String or Stones.item(id).get("family") != "enhance":
			return "Chọn đá cường hóa"
		var count: Variant = stacks[id]
		if not count is int or count < 1 or count > Stones.MAX_ENHANCE_STONES:
			return "Đặt 1–%d viên mỗi lần" % Stones.MAX_ENHANCE_STONES
		total += count
	if total > Stones.MAX_ENHANCE_STONES:
		return "Đặt 1–%d viên mỗi lần" % Stones.MAX_ENHANCE_STONES
	return ""


## One enhancement attempt (gunny-online ForgeRules.result): success raises the item one level; a miss
## from +5 drops one level unless protected. Stones and the chosen charms are spent either way; no Gold.
static func enhance(target_id: String, request: Dictionary, receipt: String) -> Error:
	if receipt.is_empty():
		return ERR_INVALID_PARAMETER
	return Profile.update(_enhance.bind(target_id, request, receipt, randf()))


static func _enhance(profile: Dictionary, target_id: String, request: Dictionary, receipt: String, roll: float) -> Error:
	if not stone_receipt(profile, receipt).is_empty():
		return ERR_ALREADY_EXISTS
	if not enhance_problem(profile, target_id, request).is_empty():
		return ERR_CANT_ACQUIRE_RESOURCE
	var preview := enhance_preview(profile, target_id, request)
	var result: bool = preview.chance >= 100.0 or roll * 100.0 < preview.chance
	var level := Stones.enhance_result(preview.level, result, bool(request.get("protect", false)))
	var record := Profile.item_record(profile, target_id)
	record.enhance_level = level
	record.enhance_xp = Stones.LEVEL_XP[level]
	var changes := _enhance_stacks(request).duplicate()
	for id: String in changes:
		changes[id] = -changes[id]
	var luck := Stones.luck_charm(request.get("lucky", ""))
	if not luck.is_empty():
		changes[luck] = -1
	if request.get("protect", false):
		changes[Stones.PROTECT] = -1
	for id: String in changes:
		profile.stones[id] = Stones.count(profile, id) + changes[id]
	_record(profile, "enhance", {}, int(Time.get_unix_time_from_system()))
	profile.ledger.back().merge({"receipt": receipt, "item_id": target_id, "stones": changes, "success": result,
		"chance": preview.chance, "level": level})
	return OK


static func _use_stone(profile: Dictionary, action: StoneAction, target_id: String, stone_id: String,
		receipt: String, roll: float, lucky := "") -> Error:
	if not stone_receipt(profile, receipt).is_empty():
		return ERR_ALREADY_EXISTS
	if action == StoneAction.ENHANCE:
		return _enhance(profile, target_id, enhance_request(stone_id), receipt, roll)
	if not stone_problem(profile, action, target_id, stone_id, lucky).is_empty():
		return ERR_CANT_ACQUIRE_RESOURCE
	var stone := Stones.item(stone_id)
	var result := true
	var count := Stones.MERGE_COUNT if action == StoneAction.MERGE else 1
	var changes := {stone_id: -count}
	var record := Profile.item_record(profile, target_id)
	match action:
		StoneAction.COMPOSE:
			# XR-N1: a luck charm multiplies the chance like Cường hóa and is spent on a miss too.
			var luck := Stones.luck_charm(lucky)
			var chance := Stones.compose_chance(stone.tier, luck)
			result = chance >= 100.0 or roll * 100.0 < chance
			if not luck.is_empty():
				changes[luck] = -1
			if result:
				var ranks: Dictionary = record.get("composition", {})
				ranks[stone.family] = stone.tier
				record.composition = ranks
		StoneAction.MERGE:
			# A miss spends all four stones and the fee, as in DDTank41 ItemFusionHandler.
			var chance := Stones.merge_chance(stone.family, stone.tier)
			result = chance >= 100.0 or roll * 100.0 < chance
			if result:
				changes[Stones.key(stone.family, stone.tier + 1)] = 1
	for id in changes:
		profile.stones[id] = Stones.count(profile, id) + changes[id]
	_record(profile, StoneAction.keys()[action].to_lower(), {"gold": -stone_fee(action, stone.tier)}, int(Time.get_unix_time_from_system()))
	profile.ledger.back().merge({"receipt": receipt, "item_id": target_id, "stones": changes, "success": result})
	return OK


## Tab Di chuyển after DDTank41 ItemTransferHandler: two weapons swap enhancement level and Hợp thành.
const TRANSFER_FEE_PER_LEVEL := 200
const TRANSFER_KEYS := ["enhance_level", "enhance_xp", "composition"]


static func _transfer_level(profile: Dictionary, id: String) -> int:
	return Stones.enhance_level(Profile.item_record(profile, id), Stones.WEAPON_MAX_LEVEL)


static func transfer_fee(profile: Dictionary, a: String, b: String) -> int:
	return maxi(_transfer_level(profile, a), _transfer_level(profile, b)) \
		* TRANSFER_FEE_PER_LEVEL


static func transfer_problem(profile: Dictionary, a: String, b: String) -> String:
	if a.is_empty() or b.is_empty():
		return "Chọn đủ hai vũ khí"
	if a == b:
		return "Chọn hai vũ khí khác nhau"
	for id in [a, b]:
		var definition := Catalog.item(id)
		if definition.get("slot_type") != "weapon" or not can_forge(definition) \
				or not Profile.is_active(Profile.item_record(profile, id)):
			return "Chọn vũ khí còn hiệu lực"
	var ra := Profile.item_record(profile, a)
	var rb := Profile.item_record(profile, b)
	var same := _transfer_level(profile, a) == _transfer_level(profile, b)
	for key: String in ATTRIBUTE_KEYS:
		same = same and int(ra.get("composition", {}).get(key, 0)) == int(rb.get("composition", {}).get(key, 0))
	if same:
		return "Hai món giống nhau, không cần đổi"
	if balance(profile, "gold") < transfer_fee(profile, a, b):
		return "Thiếu %d Vàng" % (transfer_fee(profile, a, b) - balance(profile, "gold"))
	return ""


static func transfer(a: String, b: String, receipt: String) -> Error:
	if receipt.is_empty():
		return ERR_INVALID_PARAMETER
	return Profile.update(_transfer.bind(a, b, receipt))


static func _transfer(profile: Dictionary, a: String, b: String, receipt: String) -> Error:
	if not stone_receipt(profile, receipt).is_empty():
		return ERR_ALREADY_EXISTS
	if not transfer_problem(profile, a, b).is_empty():
		return ERR_CANT_ACQUIRE_RESOURCE
	var fee := transfer_fee(profile, a, b)
	var before := {a: _transfer_level(profile, a), b: _transfer_level(profile, b)}
	var ra := Profile.item_record(profile, a)
	var rb := Profile.item_record(profile, b)
	for key: String in TRANSFER_KEYS:
		var from_a: Variant = ra.get(key)
		var from_b: Variant = rb.get(key)
		if from_b == null:
			ra.erase(key)
		else:
			ra[key] = from_b
		if from_a == null:
			rb.erase(key)
		else:
			rb[key] = from_a
	_record(profile, "transfer", {"gold": -fee}, int(Time.get_unix_time_from_system()))
	profile.ledger.back().merge({"receipt": receipt, "item_id": a, "with_item": b, "levels": before})
	return OK


static func stone_receipt(profile: Dictionary, receipt: String) -> Dictionary:
	for entry in profile.ledger:
		if entry is Dictionary and entry.get("receipt") == receipt:
			return entry
	return {}


static func reward_duel(match_id: String, bonus_gold := 0) -> Error:
	if match_id.is_empty() or bonus_gold not in REWARD_GOLD_BONUSES:
		return ERR_INVALID_PARAMETER
	return Profile.update(_reward_duel.bind(match_id, REWARD_GOLD + bonus_gold))


static func _reward_duel(profile: Dictionary, match_id: String, gold: int) -> Error:
	if not _duel_receipt(profile, match_id).is_empty():
		return ERR_ALREADY_EXISTS
	if balance(profile, "gold") + gold > Profile.MAX_BALANCE \
			or int(profile.glass_shards) + REWARD_SHARDS > Profile.MAX_BALANCE:
		return ERR_CANT_ACQUIRE_RESOURCE
	profile.glass_shards = int(profile.glass_shards) + REWARD_SHARDS
	var stones := {}
	var attribute: String = Stones.FAMILIES[1 + posmod(match_id.hash(), 4)]
	for family in ["enhance", attribute]:
		var id := Stones.key(family, 1)
		if Stones.count(profile, id) < Profile.MAX_BALANCE:
			profile.stones[id] = Stones.count(profile, id) + 1
			stones[id] = 1
	_record(profile, "duel_reward", {"gold": gold}, int(Time.get_unix_time_from_system()), match_id)
	profile.ledger.back().stones = stones
	return OK


## Adds a finished duel's experience to the profile once per match (SD-13 LV-3).
static func grant_duel_xp(match_id: String, xp: int) -> Error:
	if match_id.is_empty() or xp <= 0:
		return ERR_INVALID_PARAMETER
	return Profile.update(_grant_duel_xp.bind(match_id, xp))


static func _grant_duel_xp(profile: Dictionary, match_id: String, xp: int) -> Error:
	if not _duel_receipt(profile, match_id, "duel_xp").is_empty():
		return ERR_ALREADY_EXISTS
	var before := int(profile.get("xp", 0))
	profile.xp = mini(Profile.MAX_BALANCE, before + xp)
	profile.ledger.append({"operation": "duel_xp", "xp": int(profile.xp) - before,
		"time": int(Time.get_unix_time_from_system()), "match_id": match_id})
	return OK


static func paid_duel_xp(match_id: String) -> int:
	return int(_duel_receipt(Profile.load_profile(), match_id, "duel_xp").get("xp", 0))


static func paid_duel_gold(match_id: String) -> int:
	var receipt := _duel_receipt(Profile.load_profile(), match_id)
	return int(receipt.get("delta", {}).get("gold", 0))


static func paid_duel_stones(match_id: String) -> int:
	var receipt := _duel_receipt(Profile.load_profile(), match_id)
	var count := 0
	for value in receipt.get("stones", {}).values():
		count += int(value)
	return count


static func _duel_receipt(profile: Dictionary, match_id: String, operation := "duel_reward") -> Dictionary:
	for entry in profile.ledger:
		if entry is Dictionary and entry.get("match_id") == match_id and entry.get("operation") == operation:
			return entry
	return {}


static func _record(profile: Dictionary, operation: String, delta: Dictionary, now: int, match_id := "") -> void:
	for currency in delta:
		profile.wallet[currency] = balance(profile, currency) + int(delta[currency])
	var entry := {"operation": operation, "delta": delta, "time": now}
	if not match_id.is_empty():
		entry.match_id = match_id
	profile.ledger.append(entry)
