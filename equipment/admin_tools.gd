extends RefCounted

## Local admin edits for the debug build (SD-14). Every change goes through Profile.update and leaves an
## "admin_adjust" ledger entry. This only touches the profile on this device: online accounts must be
## edited on the server with authentication, never from the client.

const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Level = preload("res://equipment/character_level.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Wardrobe = preload("res://equipment/wardrobe_art.gd")

## Wallet currencies plus the glass shard counter.
const BALANCES := ["gold", "premium", "bound", "glass_shards"]
## Bag filter groups, in list order. "Tất cả" is the unfiltered view.
const GROUPS := ["Tất cả", "Mũ", "Áo", "Quần", "Giày", "Kính", "Tóc", "Set", "Vũ khí", "Đá", "Bùa", "Hòm", "Thẻ"]
const SLOT_GROUPS := {"hat": "Mũ", "shirt": "Áo", "pants": "Quần", "boots": "Giày", "glasses": "Kính", "hair": "Tóc",
	"outfit": "Set", "weapon": "Vũ khí"}
const STACK_GROUPS := {"enhance": "Đá", "attack": "Đá", "defence": "Đá", "agility": "Đá", "luck": "Đá",
	"charm": "Bùa", "box": "Hòm", "card": "Thẻ"}


## The panel is available in editor runs and debug exports only.
static func enabled() -> bool:
	return OS.is_debug_build()


static func adjust_balance(key: String, delta: int) -> Error:
	if key not in BALANCES or delta == 0:
		return ERR_INVALID_PARAMETER
	return Profile.update(_adjust_balance.bind(key, delta))


static func _adjust_balance(profile: Dictionary, key: String, delta: int) -> Error:
	return _write_balance(profile, key, _balance(profile, key) + delta)


## Sets one balance to an exact amount, clamped to 0…Profile.MAX_BALANCE.
static func set_balance(key: String, amount: int) -> Error:
	if key not in BALANCES or amount < 0:
		return ERR_INVALID_PARAMETER
	return Profile.update(func(profile: Dictionary) -> Error: return _write_balance(profile, key, amount))


## Fills every balance to Profile.MAX_BALANCE in one profile write.
static func max_balances() -> Error:
	return Profile.update(func(profile: Dictionary) -> Error:
		for key: String in BALANCES:
			_write_balance(profile, key, Profile.MAX_BALANCE)
		return OK)


static func _balance(profile: Dictionary, key: String) -> int:
	return int(profile.glass_shards) if key == "glass_shards" else Economy.balance(profile, key)


static func _write_balance(profile: Dictionary, key: String, amount: int) -> Error:
	var before := _balance(profile, key)
	var after := clampi(amount, 0, Profile.MAX_BALANCE)
	if key == "glass_shards":
		profile.glass_shards = after
	else:
		profile.wallet[key] = after
	_log(profile, key, before, after)
	return OK


## Puts the profile at the start of a level (0 experience into it).
static func set_level(level: int) -> Error:
	if level < 1 or level > Level.MAX_LEVEL:
		return ERR_PARAMETER_RANGE_ERROR
	return Profile.update(_set_xp.bind(Level.xp_for_level(level)))


static func add_xp(delta: int) -> Error:
	if delta == 0:
		return ERR_INVALID_PARAMETER
	return Profile.update(func(profile: Dictionary) -> Error:
		return _set_xp(profile, clampi(int(profile.get("xp", 0)) + delta, 0, Profile.MAX_BALANCE)))


static func _set_xp(profile: Dictionary, xp: int) -> Error:
	var before := int(profile.get("xp", 0))
	profile.xp = xp
	_log(profile, "xp", before, xp)
	return OK


## Replaces the admin stat bonus that Economy.gear_stats adds on top of gear. Missing keys become 0.
static func set_bonus_stats(stats: Dictionary) -> Error:
	var clean := {}
	for key: String in Economy.ADMIN_STAT_KEYS:
		clean[key] = clampi(int(stats.get(key, 0)), 0, Economy.ADMIN_STAT_LIMIT)
	return Profile.update(func(profile: Dictionary) -> Error:
		var before := Economy.admin_stat_bonus(profile)
		profile.admin_stats = clean
		_log(profile, "admin_stats", before, clean)
		return OK)


## Stack items besides stones: charms, the lucky box, the fortune chest and its key, service cards.
static func supplies() -> Array[String]:
	var ids: Array[String] = []
	for id: String in Stones.CHARMS:
		ids.append(id)
	for id: String in Stones.BOXES:
		ids.append(id)
	for id: String in Stones.CARDS:
		ids.append(id)
	return ids


## Adds stones, charms, boxes, chests or keys. Charms stop at Stones.MAX_CHARMS like a shop purchase.
static func add_stones(id: String, amount: int) -> Error:
	if Stones.item(id).is_empty() or amount <= 0:
		return ERR_INVALID_PARAMETER
	var cap := Stones.MAX_CHARMS if Stones.CHARMS.has(id) else Profile.MAX_BALANCE
	return Profile.update(func(profile: Dictionary) -> Error:
		var before := Stones.count(profile, id)
		var after := mini(before + amount, cap)
		profile.stones[id] = after
		_log(profile, id, before, after)
		return OK)


## Owned items the Workshop can enhance (weapons share one record for the standard styles).
static func forgeable_items(profile: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	for record in profile.items:
		if record is not Dictionary or not Profile.is_active(record):
			continue
		var id := Catalog.weapon_base_id(str(record.get("item_id", "")))
		if Economy.can_enhance(Catalog.item(id)) and id not in ids:
			ids.append(id)
	return ids


static func max_enhance_level(item_id: String) -> int:
	return Stones.WEAPON_MAX_LEVEL if Catalog.item(item_id).get("slot_type") == "weapon" else Stones.ARMOR_MAX_LEVEL


static func set_enhance_level(item_id: String, level: int) -> Error:
	var id := Catalog.weapon_base_id(item_id)
	if not Economy.can_enhance(Catalog.item(id)) or level < 0 or level > max_enhance_level(id):
		return ERR_INVALID_PARAMETER
	return Profile.update(func(profile: Dictionary) -> Error:
		var record := Profile.item_record(profile, id)
		if record.is_empty() or not Profile.is_active(record):
			return ERR_DOES_NOT_EXIST
		var before := int(record.get("enhance_level", 0))
		record.enhance_level = level
		record.enhance_xp = Stones.LEVEL_XP[level]
		_log(profile, "enhance:" + id, before, level)
		return OK)


## Every item the bag can hold, for the "send" list: equipment the shop and Sets define (Set pieces
## included) plus every stackable. Entry: id, name, group, kind ("gear" or "stack"), detail.
static func catalog_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var seen := {}
	for slot: String in Catalog.SLOTS:
		for definition: Dictionary in Catalog.options(slot):
			if not Catalog.can_equip(definition.item_id):
				continue
			var definitions: Array[Dictionary] = [definition]
			if slot == "outfit":
				definitions.append_array(Wardrobe.parts(definition))
			for entry: Dictionary in definitions:
				var id: String = entry.item_id
				if seen.has(id):
					continue
				seen[id] = true
				entries.append({"id": id, "name": str(entry.get("name", id)), "group": group_of(id), "kind": "gear",
					"detail": str(entry.get("description", ""))})
	for family: String in Stones.FAMILIES:
		for tier in range(1, Stones.MAX_TIER + 1):
			entries.append(_stack_entry(Stones.key(family, tier)))
	for id: String in supplies():
		entries.append(_stack_entry(id))
	return entries


static func _stack_entry(id: String) -> Dictionary:
	var info := Stones.item(id)
	return {"id": id, "name": str(info.name), "group": group_of(id), "kind": "stack", "detail": str(info.effect)}


## Filter group of an item id ("Mũ", "Đá", ...); "" when unknown.
static func group_of(id: String) -> String:
	var stack := Stones.item(id)
	if not stack.is_empty():
		return STACK_GROUPS.get(stack.family, "")
	return SLOT_GROUPS.get(str(Catalog.item(id).get("slot_type", "")), "")


## What the profile's bag holds right now: active equipment records first, then non-empty stacks.
## Entry: id, name, group, kind, count, level (enhancement, -1 when the item cannot be enhanced),
## max_level, equipped, locked (the profile grants it back on load, so it cannot be deleted), detail.
static func bag_entries(profile: Dictionary) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var worn: Array = Profile.loadout(profile).values()
	var seen := {}
	for record in profile.items:
		if record is not Dictionary or not Profile.is_active(record):
			continue
		var id := str(record.get("item_id", ""))
		var definition := Catalog.item(id)
		if definition.is_empty() or seen.has(id):
			continue
		seen[id] = true
		var base := Catalog.weapon_base_id(id)
		var can_enhance := Economy.can_enhance(Catalog.item(base)) and not Profile.item_record(profile, base).is_empty()
		entries.append({"id": id, "name": str(definition.get("name", id)), "group": group_of(id), "kind": "gear",
			"count": Profile.owned_count(profile, id), "equipped": id in worn, "locked": Profile.regranted(profile, id),
			"level": int(Profile.item_record(profile, base).get("enhance_level", 0)) if can_enhance else -1,
			"max_level": max_enhance_level(base) if can_enhance else 0, "detail": str(definition.get("description", ""))})
	for id: String in profile.get("stones", {}):
		var count := Stones.count(profile, id)
		var info := Stones.item(id)
		if count > 0 and not info.is_empty():
			entries.append({"id": id, "name": str(info.name), "group": group_of(id), "kind": "stack", "count": count,
				"equipped": false, "locked": false, "level": -1, "max_level": 0, "detail": str(info.effect)})
	return entries


## Sends an item to the bag. Stackables add `amount` (charms stop at MAX_CHARMS); equipment is one record
## per item, so `amount` is ignored and an item already owned is refused with ERR_ALREADY_EXISTS.
static func give_item(id: String, amount: int) -> Error:
	if not Stones.item(id).is_empty():
		return add_stones(id, amount)
	if Catalog.item(id).is_empty():
		return ERR_INVALID_PARAMETER
	return Profile.update(func(profile: Dictionary) -> Error:
		if Profile.owned_count(profile, id) > 0:
			return ERR_ALREADY_EXISTS
		profile.items.append(Profile.new_item(id))
		_log(profile, "give:" + id, 0, 1)
		return OK)


## Deletes from the bag. Stackables drop by `amount` (to 0 at most); equipment loses its record and
## any saved loadout slot that held it. Items the profile grants back on load return ERR_LOCKED.
static func remove_item(id: String, amount: int) -> Error:
	if not Stones.item(id).is_empty():
		if amount <= 0:
			return ERR_INVALID_PARAMETER
		return Profile.update(func(profile: Dictionary) -> Error:
			var before := Stones.count(profile, id)
			if before <= 0:
				return ERR_DOES_NOT_EXIST
			var after := maxi(before - amount, 0)
			profile.stones[id] = after
			_log(profile, id, before, after)
			return OK)
	if Catalog.item(id).is_empty():
		return ERR_INVALID_PARAMETER
	return Profile.update(func(profile: Dictionary) -> Error:
		if Profile.owned_count(profile, id) == 0:
			return ERR_DOES_NOT_EXIST
		if Profile.regranted(profile, id):
			return ERR_LOCKED
		var removed := []
		for index in range(profile.items.size() - 1, -1, -1):
			var record: Variant = profile.items[index]
			if record is Dictionary and record.get("item_id") == id:
				removed.append(record.get("instance_id"))
				profile.items.remove_at(index)
		for saved in profile.loadouts:
			if saved is Dictionary and saved.get("slots") is Dictionary:
				for slot: String in saved.slots.keys():
					if saved.slots[slot] in removed:
						saved.slots.erase(slot)
		_log(profile, "remove:" + id, removed.size(), 0)
		return OK)


## Moves an item's enhancement level by `delta`, stopping at 0 and its maximum.
static func step_enhance_level(item_id: String, delta: int) -> Error:
	var id := Catalog.weapon_base_id(item_id)
	var record := Profile.item_record(Profile.load_profile(), id)
	if record.is_empty():
		return ERR_DOES_NOT_EXIST
	var level := clampi(int(record.get("enhance_level", 0)) + delta, 0, max_enhance_level(id))
	if level == int(record.get("enhance_level", 0)):
		return ERR_PARAMETER_RANGE_ERROR
	return set_enhance_level(id, level)


static func _log(profile: Dictionary, field: String, before: Variant, after: Variant) -> void:
	profile.ledger.append({"operation": "admin_adjust", "field": field, "before": before, "after": after,
		"time": int(Time.get_unix_time_from_system())})
