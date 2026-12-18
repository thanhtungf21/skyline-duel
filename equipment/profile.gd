extends RefCounted

const Catalog = preload("res://equipment/catalog.gd")
const Wardrobe = preload("res://equipment/wardrobe_art.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Level = preload("res://equipment/character_level.gd")
const PATH := "user://profile.json"
const BACKUP := PATH + ".bak"
const VERSION := 3
const ACTIVE_LOADOUT := "default"
const STARTING_WALLET := {"gold": 300, "premium": 0, "bound": 100}
const MAX_BALANCE := 1_000_000_000


static func load_profile() -> Dictionary:
	var primary := _read(PATH)
	if _is_supported(primary):
		return _upgrade(primary)
	var backup := _read(BACKUP)
	if _is_supported(backup):
		return _upgrade(backup)
	return _starter_profile()


## Character level derived from the stored cumulative experience (SD-13).
static func character_level(profile: Dictionary) -> int:
	return Level.level_for_xp(int(profile.get("xp", 0)))


static func item_record(profile: Dictionary, item_id: String) -> Dictionary:
	for record in profile.items:
		if record is Dictionary and record.get("item_id") == item_id:
			return record
	return {}


static func owned_count(profile: Dictionary, item_id: String) -> int:
	var count := 0
	for record in profile.items:
		if record is Dictionary and record.get("item_id") == item_id and is_active(record):
			count += 1
	return count


static func is_active(record: Dictionary) -> bool:
	return not record.is_empty() and (not record.has("expires_at") \
		or int(record.expires_at) > int(Time.get_unix_time_from_system()))


static func remove_expired_items(gear: Dictionary) -> void:
	var profile := load_profile()
	for slot in gear.keys():
		var record := item_record(profile, gear[slot])
		if record.has("expires_at") and not is_active(record):
			gear.erase(slot)


static func loadout(profile: Dictionary) -> Dictionary:
	var owned := {}
	for record in profile.items:
		if record is Dictionary and record.get("instance_id") is String and record.get("item_id") is String and is_active(record):
			owned[record.instance_id] = record.item_id
	for saved in profile.loadouts:
		if saved is not Dictionary or saved.get("id") != profile.active_loadout_id or saved.get("slots") is not Dictionary:
			continue
		var result := {}
		for slot in Catalog.SLOTS:
			var instance_id: Variant = saved.slots.get(slot)
			if instance_id is String:
				var item_id: String = owned.get(instance_id, "")
				if Catalog.item(item_id).get("slot_type") == slot:
					result[slot] = item_id
		if saved.get("frame") in Wardrobe.MODELS:
			result.frame = saved.frame
			if not saved.get("set_overlay", false):
				result.erase("outfit")
		if not result.has("pants") and not result.has("boots") and Catalog.can_equip(result.get("shirt", "")):
			var kit := Catalog.clothing_parts(result.shirt)
			if kit.values().all(func(id: String) -> bool: return id in owned.values()):
				result.merge(kit)
		return Catalog.playable_loadout(result)
	return Catalog.profile_starter()


static func save_loadout(profile: Dictionary, draft: Dictionary) -> Error:
	return update(_set_loadout.bind(draft), profile)


## Apply wallet and inventory changes to the latest copy, then replace the file once.
static func update(change: Callable, initial := {}) -> Error:
	var primary := _read(PATH)
	var backup := {} if _is_supported(primary) else _read(BACKUP)
	if _version(primary) > VERSION or _version(backup) > VERSION:
		return ERR_UNAVAILABLE
	var data: Dictionary
	if _is_supported(primary):
		data = _upgrade(primary.duplicate(true))
	elif _is_supported(backup):
		data = _upgrade(backup)
	elif _is_supported(initial):
		data = _upgrade(initial.duplicate(true))
	else:
		data = _starter_profile()
	var result: Error = change.call(data)
	return _write(data, primary) if result == OK else result


static func _set_loadout(profile: Dictionary, draft: Dictionary) -> Error:
	if Catalog.playable_loadout(draft) != draft:
		return ERR_INVALID_DATA
	var ownership := {}
	for record in profile.items:
		if record is Dictionary and record.get("instance_id") is String and record.get("item_id") is String and is_active(record):
			ownership[record.item_id] = record.instance_id
	var slots := {}
	for slot: String in draft:
		if slot == "frame":
			if draft.frame not in Wardrobe.MODELS:
				return ERR_INVALID_DATA
			continue
		var item_id: String = draft[slot]
		if not ownership.has(item_id) or Catalog.item(item_id).get("slot_type") != slot:
			return ERR_INVALID_DATA
		slots[slot] = ownership[item_id]
	for saved in profile.loadouts:
		if saved is Dictionary and saved.get("id") == profile.active_loadout_id:
			saved.slots = slots
			saved.set_overlay = draft.has("outfit")
			saved.erase("frame")
			if draft.has("frame"):
				saved.frame = draft.frame
			return OK
	profile.active_loadout_id = ACTIVE_LOADOUT
	profile.loadouts.append({"id": ACTIVE_LOADOUT, "slots": slots, "set_overlay": draft.has("outfit")})
	if draft.has("frame"):
		profile.loadouts.back().frame = draft.frame
	return OK


static func _starter_profile() -> Dictionary:
	var items: Array[Dictionary] = []
	for slot in Catalog.SLOTS:
		for definition: Dictionary in Catalog.options(slot):
			var offer := Catalog.offer(definition.item_id)
			# Shop offers start unowned, except the demo weapons (SD-16) that every guest keeps.
			if not Catalog.can_equip(definition.item_id) or definition.has("acquisition") \
					or not (offer.is_empty() or offer.get("starter", false)):
				continue
			items.append(new_item(definition.item_id))
	var data := _upgrade({
		"schema_version": 1,
		"active_loadout_id": ACTIVE_LOADOUT,
		"items": items,
		"loadouts": [],
		"outfits_granted": true,
		"basic_weapons_granted": true,
		# Q5 (2026-12-18): new profiles no longer get the NV1 pieces; they are bought in the shop.
		"nv1_granted": true,
	})
	_set_loadout(data, Catalog.profile_starter())
	return data


static func _upgrade(data: Dictionary) -> Dictionary:
	if _version(data) == 1:
		data.schema_version = VERSION
		data.wallet = STARTING_WALLET.duplicate()
		data.glass_shards = 2
		data.ledger = [{"operation": "opening", "delta": STARTING_WALLET.duplicate()}]
	if not data.get("outfits_granted", false):
		for definition: Dictionary in Catalog.options("outfit"):
			if Catalog.can_equip(definition.item_id) and item_record(data, definition.item_id).is_empty():
				data.items.append(new_item(definition.item_id))
		data.outfits_granted = true
	if not data.get("basic_weapons_granted", false):
		for definition: Dictionary in Catalog.options("weapon"):
			if definition.has("combat") and not definition.get("special", false) \
					and item_record(data, definition.item_id).is_empty():
				data.items.append({"instance_id": "basic-" + definition.item_id, "item_id": definition.item_id})
		data.basic_weapons_granted = true
	_grant_wardrobe(data)
	_grant_nv1(data)
	_retire_blowpipes(data)
	if not data.has("stones"):
		data.stones = Stones.starter()
	# v3 (SD-13): cumulative character experience; the level is derived from it.
	if _version(data) == 2:
		data.schema_version = VERSION
	if not data.has("xp"):
		data.xp = 0
	return data


## One grant for local profiles made before 2026-12-18, using stable instance IDs until the upgrade is
## saved. New profiles start with nv1_granted set and get nothing (Q5).
static func _grant_nv1(data: Dictionary) -> void:
	if data.get("nv1_granted", false):
		return
	for slot: String in Catalog.SLOTS:
		for definition: Dictionary in Catalog.options(slot):
			if definition.get("avatar_only", false) and item_record(data, definition.item_id).is_empty():
				data.items.append({"instance_id": definition.item_id, "item_id": definition.item_id})
	data.nv1_granted = true


## 2026-12-11: the five Ống gió (the old "standard weapon") left the game and Sấm Sét took their place as
## the default weapon. The best upgrade any of them carried moves onto Sấm Sét (never lowering what it
## already has), their records go and a saved loadout that wore one wears Sấm Sét.
const RETIRED_BLOWPIPES := ["weapon_standard", "weapon_brass", "weapon_clay", "weapon_silver", "weapon_coil"]


static func _retire_blowpipes(data: Dictionary) -> void:
	if data.get("blowpipes_retired", false):
		return
	var xp := 0
	var ranks := {}
	for record in data.items:
		if record is not Dictionary or not record.get("item_id", "") in RETIRED_BLOWPIPES:
			continue
		xp = maxi(xp, Stones.enhancement_xp(record, Stones.WEAPON_MAX_LEVEL))
		var composition: Variant = record.get("composition", {})
		if composition is Dictionary:
			for family in ["attack", "defence", "agility", "luck"]:
				var rank := clampi(int(composition.get(family, 0)), 0, Stones.MAX_TIER)
				if rank > 0:
					ranks[family] = maxi(int(ranks.get(family, 0)), rank)
	if xp > 0 or not ranks.is_empty():
		var heir := item_record(data, Catalog.DEMO_DEFAULT_WEAPON)
		if heir.is_empty():
			heir = {"instance_id": "basic-" + Catalog.DEMO_DEFAULT_WEAPON, "item_id": Catalog.DEMO_DEFAULT_WEAPON}
			data.items.append(heir)
		xp = maxi(xp, Stones.enhancement_xp(heir, Stones.WEAPON_MAX_LEVEL))
		heir.enhance_xp = xp
		heir.enhance_level = Stones.level_for_xp(xp, Stones.WEAPON_MAX_LEVEL)
		# Start from what Sấm Sét already carries so a family only it has (or none from the Ống gió) survives.
		var kept: Variant = heir.get("composition", {})
		var merged: Dictionary = (kept as Dictionary).duplicate() if kept is Dictionary else {}
		for family: String in ranks:
			merged[family] = maxi(int(ranks[family]), int(merged.get(family, 0)))
		heir.composition = merged
	data.items = data.items.filter(func(record: Variant) -> bool:
		return record is not Dictionary or not record.get("item_id", "") in RETIRED_BLOWPIPES)
	for saved in data.get("loadouts", []):
		if saved is Dictionary and saved.get("slots") is Dictionary \
				and saved.slots.get("weapon", "") in RETIRED_BLOWPIPES:
			saved.slots.weapon = Catalog.DEMO_DEFAULT_WEAPON
	data.blowpipes_retired = true


static func _grant_wardrobe(data: Dictionary) -> void:
	var owned := {}
	for record in data.items:
		if record is Dictionary:
			owned[record.get("item_id", "")] = true
	# The Captain and Courier Set hat pieces left this list when their Sets were archived (SD-11 MB-22 A3).
	# Records already granted stay in the profile and are simply not shown or worn.
	for id: String in ["piece_outfit_male_pilot_hat", "hair_bob", "hair_tousled", "hat_chieftain", "hat_cloud_cap"]:
		if not owned.has(id):
			data.items.append({"instance_id": id, "item_id": id})
			owned[id] = true
	for outfit: Dictionary in Catalog.options("outfit"):
		if not owned.has(outfit.item_id) or not Catalog.can_equip(outfit.item_id):
			continue
		for part in Wardrobe.parts(outfit):
			if not owned.has(part.item_id):
				data.items.append({"instance_id": part.item_id, "item_id": part.item_id})
				owned[part.item_id] = true
	for id: String in owned.keys():
		if not Catalog.can_equip(id) or Catalog.item(id).slot_type != "shirt":
			continue
		var kit := Catalog.clothing_parts(id)
		for slot: String in ["pants", "boots"]:
			if not kit.has(slot):
				continue
			var part: String = kit[slot]
			if not owned.has(part):
				data.items.append({"instance_id": part, "item_id": part})
				owned[part] = true


## Whether `_grant_wardrobe` would hand this item back on the next load if it were deleted
## (default hair and hats, Set pieces of an owned Set, pants and boots of an owned shirt). The admin
## bag refuses to delete these, because the delete would not last.
static func regranted(profile: Dictionary, item_id: String) -> bool:
	var probe := {"items": profile.get("items", []).duplicate(true)}
	for index in range(probe.items.size() - 1, -1, -1):
		if probe.items[index] is Dictionary and probe.items[index].get("item_id") == item_id:
			probe.items.remove_at(index)
	_grant_wardrobe(probe)
	return not item_record(probe, item_id).is_empty()


static func save_reduced_motion(enabled: bool) -> Error:
	return update(_set_reduced_motion.bind(enabled))


static func _set_reduced_motion(profile: Dictionary, enabled: bool) -> Error:
	profile.reduced_motion = enabled
	return OK


## Slots the player hides on the figure (SD-11, Túi): the gear stays worn and keeps its stats, only the
## look changes. Kept even while the slot is empty, so gear put on later is hidden at once.
const HIDEABLE_SLOTS := ["hat", "glasses", "outfit", "wing"]


static func hidden_slots(profile: Dictionary) -> PackedStringArray:
	var hidden := PackedStringArray()
	for slot: Variant in profile.get("hidden_slots", []):
		if slot is String and slot in HIDEABLE_SLOTS and not hidden.has(slot):
			hidden.append(slot)
	return hidden


static func save_hidden_slots(hidden: PackedStringArray) -> Error:
	return update(_set_hidden_slots.bind(hidden))


static func _set_hidden_slots(profile: Dictionary, hidden: PackedStringArray) -> Error:
	var kept: Array[String] = []
	for slot in HIDEABLE_SLOTS:
		if hidden.has(slot):
			kept.append(slot)
	profile.hidden_slots = kept
	return OK


static func new_item(item_id: String) -> Dictionary:
	return {"instance_id": new_id(), "item_id": item_id}


static func new_id() -> String:
	var bytes := Crypto.new().generate_random_bytes(16)
	bytes[6] = (bytes[6] & 0x0f) | 0x40
	bytes[8] = (bytes[8] & 0x3f) | 0x80
	var hex := bytes.hex_encode()
	return "%s-%s-%s-%s-%s" % [hex.substr(0, 8), hex.substr(8, 4), hex.substr(12, 4), hex.substr(16, 4), hex.substr(20)]


static func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK or parser.data is not Dictionary:
		return {}
	return parser.data


static func _version(data: Dictionary) -> int:
	var value: Variant = data.get("schema_version")
	return int(value) if value is int or value is float else -1


static func _is_supported(data: Dictionary) -> bool:
	var version := _version(data)
	if data.get("items") is not Array or data.get("loadouts") is not Array or data.get("active_loadout_id") is not String:
		return false
	if version == 1:
		return true
	if version not in [2, VERSION] or data.get("wallet") is not Dictionary or data.get("ledger") is not Array:
		return false
	if version == VERSION and not _is_balance(data.get("xp")):
		return false
	if not _is_balance(data.get("glass_shards")):
		return false
	for currency in STARTING_WALLET:
		if not _is_balance(data.wallet.get(currency)):
			return false
	var stacks: Variant = data.get("stones", {})
	if stacks is not Dictionary:
		return false
	for id in stacks:
		if id is not String or Stones.item(id).is_empty() or not _is_balance(stacks[id]):
			return false
	return true


static func _is_balance(value: Variant) -> bool:
	return (value is int or value is float) and value >= 0 and value <= MAX_BALANCE and value == int(value)


static func _write(data: Dictionary, primary: Dictionary) -> Error:
	if _is_supported(primary):
		var backup_result := _replace(BACKUP, primary)
		if backup_result != OK:
			return backup_result
	return _replace(PATH, data)


static func _replace(path: String, data: Dictionary) -> Error:
	var temporary := "%s.%s.tmp" % [path, new_id()]
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	var result := file.get_error()
	file.close()
	if result == OK:
		result = DirAccess.rename_absolute(temporary, path)
	if result != OK:
		DirAccess.remove_absolute(temporary)
	return result
