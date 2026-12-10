extends RefCounted

## Cửa hàng SD-16: khu hàng, Nổi bật xoay theo ngày, giá và một giao dịch cho cả giỏ.
## No UI here, so a server can run the same rules later. Offers live in catalog.json `offers`.

const DATA = preload("res://equipment/catalog.json")
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Wardrobe = preload("res://equipment/wardrobe_art.gd")

const SECTIONS := ["featured", "apparel", "weapon", "items"]
const CURRENCY_NAMES := {"gold": "Vàng", "premium": "Xu", "bound": "Xu khóa"}
## Featured deals cost this much less for the whole local day.
const DISCOUNT_PERCENT := 20
const DEAL_COUNT := 3
## Most of one stone or charm a single cart line may hold.
const MAX_STACK := 999
const DAY := 86400


## Local calendar day, so the rotation turns at the player's midnight.
static func day_index(now: int) -> int:
	return floori(float(now + _bias()) / DAY)


static func seconds_to_rotation(now: int) -> int:
	return DAY - posmod(now + _bias(), DAY)


static func _bias() -> int:
	return int(Time.get_time_zone_from_system().get("bias", 0)) * 60


static func now() -> int:
	return int(Time.get_unix_time_from_system())


## The raw offer of a sellable item, or {} when the shop does not sell it.
static func offer(item_id: String) -> Dictionary:
	for entry: Dictionary in DATA.data.offers:
		if entry.item_id == item_id:
			return entry if _sellable(item_id) else {}
	return {}


static func _sellable(item_id: String) -> bool:
	# MB-12: the gender card is sold only once a second body is playable (MB-6).
	if Stones.CARDS.has(item_id):
		return Catalog.PLAYABLE_FRAMES.size() > 1
	if is_stack(item_id):
		return true
	if not Catalog.can_equip(item_id):
		return false
	return Catalog.item(item_id).slot_type != "weapon" or item_id in Catalog.DEMO_WEAPONS


## Stones and charms stack in profile.stones; everything else is one owned record.
static func is_stack(item_id: String) -> bool:
	return not Stones.item(item_id).is_empty()


static func section_of(item_id: String) -> String:
	var entry := offer(item_id)
	if entry.has("section"):
		return entry.section
	if is_stack(item_id):
		return "items"
	return "weapon" if Catalog.item(item_id).get("slot_type") == "weapon" else "apparel"


## Item IDs of one section in catalog order. "featured" lists the hero first, then the deals.
static func items(section: String, day: int) -> PackedStringArray:
	var result := PackedStringArray()
	if section == "featured":
		var today := featured(day)
		if not today.hero.is_empty():
			result.append(today.hero)
		result.append_array(today.deals)
		return result
	for entry: Dictionary in DATA.data.offers:
		var id: String = entry.item_id
		if not offer(id).is_empty() and section_of(id) == section:
			result.append(id)
	return result


## Today's hero set and discounted deals, the same for every player on the same local day.
static func featured(day: int) -> Dictionary:
	var sets := PackedStringArray()
	var pool := PackedStringArray()
	for id in items("apparel", day):
		if Catalog.item(id).slot_type == "outfit":
			sets.append(id)
		else:
			pool.append(id)
	var hero := sets[posmod(day, sets.size())] if not sets.is_empty() else ""
	for id in sets:
		if id != hero:
			pool.append(id)
	var random := RandomNumberGenerator.new()
	random.seed = hash("skyline-shop-%d" % day)
	for index in range(pool.size() - 1, 0, -1):
		var other := random.randi_range(0, index)
		var held := pool[index]
		pool[index] = pool[other]
		pool[other] = held
	return {"hero": hero, "deals": pool.slice(0, mini(DEAL_COUNT, pool.size()))}


static func currency(item_id: String) -> String:
	return offer(item_id).get("currency", "bound")


static func list_price(item_id: String) -> int:
	return int(offer(item_id).get("price", 0))


static func is_deal(item_id: String, day: int) -> bool:
	return featured(day).deals.has(item_id)


static func price(item_id: String, day: int) -> int:
	var full := list_price(item_id)
	return roundi(full * (100 - DISCOUNT_PERCENT) / 100.0) if is_deal(item_id, day) else full


static func owned(profile: Dictionary, item_id: String) -> bool:
	return not is_stack(item_id) and not Profile.item_record(profile, item_id).is_empty()


## What the cart costs per currency on that day: {"gold": 120, "bound": 330}.
static func quote(cart: Dictionary, day: int) -> Dictionary:
	var totals := {}
	for id: String in cart:
		var money := currency(id)
		totals[money] = int(totals.get(money, 0)) + price(id, day) * int(cart[id])
	return totals


## Most of one stack the player may still put on `id`'s cart line: capped by MAX_STACK, by room in
## the stone store and by the currency left after paying for every other line. 0 when none fits.
static func max_count(profile: Dictionary, cart: Dictionary, id: String, day: int) -> int:
	if not is_stack(id) or offer(id).is_empty():
		return 0
	var others := cart.duplicate()
	others.erase(id)
	var money := currency(id)
	var left := Economy.balance(profile, money) - int(quote(others, day).get(money, 0))
	var unit := price(id, day)
	var affordable := MAX_STACK if unit <= 0 else floori(float(maxi(left, 0)) / unit)
	var room := Profile.MAX_BALANCE - Stones.count(profile, id)
	return maxi(mini(mini(affordable, room), MAX_STACK), 0)


## Why the cart cannot be bought, or "" when it can.
static func problem(profile: Dictionary, cart: Dictionary, day: int) -> String:
	if cart.is_empty():
		return "Giỏ hàng trống"
	for id: String in cart:
		var count := int(cart[id])
		if offer(id).is_empty():
			return "Món này chưa bán"
		if is_stack(id):
			if count < 1 or count > MAX_STACK:
				return "Số lượng không hợp lệ"
			if Stones.count(profile, id) + count > Profile.MAX_BALANCE:
				return "Kho đá đã đầy"
		elif count != 1:
			return "Số lượng không hợp lệ"
		elif owned(profile, id):
			return "Đã có %s" % Catalog.item(id).name
	var totals := quote(cart, day)
	for money: String in totals:
		var missing := int(totals[money]) - Economy.balance(profile, money)
		if missing > 0:
			return "Thiếu %d %s" % [missing, CURRENCY_NAMES[money]]
	return ""


## Buy the whole cart in one profile write. `quoted` is the total the player confirmed; a new
## day that changes a price rejects the cart with ERR_INVALID_DATA instead of charging more.
static func buy(cart: Dictionary, quoted: Dictionary, at := 0) -> Error:
	return Profile.update(_buy.bind(cart.duplicate(), quoted, at if at > 0 else now()))


static func _buy(profile: Dictionary, cart: Dictionary, quoted: Dictionary, at: int) -> Error:
	var day := day_index(at)
	if quote(cart, day) != quoted:
		return ERR_INVALID_DATA
	if not problem(profile, cart, day).is_empty():
		return ERR_CANT_ACQUIRE_RESOURCE
	for id: String in cart:
		_grant(profile, id, int(cart[id]), at)
	var delta := {}
	for money: String in quoted:
		delta[money] = -int(quoted[money])
	Economy._record(profile, "shop", delta, at)
	profile.ledger.back().items = cart
	return OK


static func _grant(profile: Dictionary, id: String, count: int, at: int) -> void:
	if is_stack(id):
		if not profile.has("stones"):
			profile.stones = {}
		profile.stones[id] = Stones.count(profile, id) + count
		return
	var record := Profile.new_item(id)
	var days := int(offer(id).get("days", 0))
	if days > 0:
		record.expires_at = at + days * DAY
	profile.items.append(record)
	var parts: Array = []
	var definition := Catalog.item(id)
	if definition.slot_type == "outfit":
		for part: Dictionary in Wardrobe.parts(definition):
			parts.append(part.item_id)
	else:
		var kit := Catalog.clothing_parts(id)
		for slot in ["pants", "boots"]:
			if kit.has(slot):
				parts.append(kit[slot])
	for part: String in parts:
		if Profile.item_record(profile, part).is_empty():
			profile.items.append(Profile.new_item(part))
