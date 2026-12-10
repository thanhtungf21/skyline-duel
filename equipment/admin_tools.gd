extends RefCounted

## Local admin edits for the debug build (SD-14). Every change goes through Profile.update and leaves an
## "admin_adjust" ledger entry. This only touches the profile on this device: online accounts must be
## edited on the server with authentication, never from the client.

const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Level = preload("res://equipment/character_level.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Catalog = preload("res://equipment/catalog.gd")

## Wallet currencies plus the glass shard counter.
const BALANCES := ["gold", "premium", "bound", "glass_shards"]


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


static func _log(profile: Dictionary, field: String, before: Variant, after: Variant) -> void:
	profile.ledger.append({"operation": "admin_adjust", "field": field, "before": before, "after": after,
		"time": int(Time.get_unix_time_from_system())})
