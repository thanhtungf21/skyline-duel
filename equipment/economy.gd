extends RefCounted

const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")

enum Action { FORGE, CRAFT, TOP_UP, EXCHANGE, BUY, RENEW }

const FORGE_ITEM := "hat_scout"
const CRAFT_ITEM := "glasses_lam"
const SHOP_ITEM := "glasses_mist"
const MAX_ENHANCE := 5
const DEFENCE_PER_LEVEL := 2
const SHARDS_PER_CRAFT := 2
const TOP_UP_VND := 20000
const REWARD_GOLD := 40
const REWARD_SHARDS := 1
const REWARD_GOLD_BONUSES := [0, 10, 20]
const CHANGES := {
	Action.FORGE: {"gold": -60},
	Action.CRAFT: {"gold": -100},
	Action.TOP_UP: {"premium": 100},
	Action.EXCHANGE: {"premium": -50, "bound": 50},
}


static func balance(profile: Dictionary, currency: String) -> int:
	return int(profile.wallet[currency])


static func level(profile: Dictionary) -> int:
	return int(Profile.item_record(profile, FORGE_ITEM).get("enhance_level", 0))


static func gear_stats(profile: Dictionary, loadout: Dictionary) -> Dictionary:
	var stats := Catalog.stats(loadout)
	if loadout.get("hat") == FORGE_ITEM:
		stats.defence += level(profile) * DEFENCE_PER_LEVEL
	return stats


static func price(action: Action, item_id := SHOP_ITEM) -> int:
	var offer := Catalog.offer(item_id)
	return int(offer.get("renew_price" if action == Action.RENEW else "price", 0))


static func problem(profile: Dictionary, action: Action, item_id := SHOP_ITEM) -> String:
	match action:
		Action.FORGE:
			if not Profile.is_active(Profile.item_record(profile, FORGE_ITEM)):
				return "Cần Mũ Trinh sát"
			if level(profile) >= MAX_ENHANCE:
				return "Đã rèn tối đa"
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
		Action.FORGE:
			Profile.item_record(profile, FORGE_ITEM).enhance_level = level(profile) + 1
		Action.CRAFT:
			profile.glass_shards = int(profile.glass_shards) - SHARDS_PER_CRAFT
			profile.items.append(Profile.new_item(CRAFT_ITEM))
		Action.BUY:
			var record := Profile.new_item(item_id)
			var days := int(Catalog.offer(item_id).get("days", 0))
			if days > 0:
				record.expires_at = now + days * 86400
			profile.items.append(record)
		Action.RENEW:
			var record := Profile.item_record(profile, item_id)
			record.expires_at = maxi(now, int(record.expires_at)) + int(Catalog.offer(item_id).days) * 86400
	var operation: String = Action.keys()[action].to_lower()
	_record(profile, operation, _delta(action, item_id), now)
	if action in [Action.BUY, Action.RENEW]:
		profile.ledger.back().item_id = item_id
	return OK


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
	_record(profile, "duel_reward", {"gold": gold}, int(Time.get_unix_time_from_system()), match_id)
	return OK


static func paid_duel_gold(match_id: String) -> int:
	var receipt := _duel_receipt(Profile.load_profile(), match_id)
	return int(receipt.get("delta", {}).get("gold", 0))


static func _duel_receipt(profile: Dictionary, match_id: String) -> Dictionary:
	for entry in profile.ledger:
		if entry is Dictionary and entry.get("match_id") == match_id:
			return entry
	return {}


static func _record(profile: Dictionary, operation: String, delta: Dictionary, now: int, match_id := "") -> void:
	for currency in delta:
		profile.wallet[currency] = balance(profile, currency) + int(delta[currency])
	var entry := {"operation": operation, "delta": delta, "time": now}
	if not match_id.is_empty():
		entry.match_id = match_id
	profile.ledger.append(entry)
