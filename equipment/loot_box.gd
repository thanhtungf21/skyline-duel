extends RefCounted
## Loot boxes (SD-17, hòm may mắn). Bought in the shop's Đạo cụ section, opened one to ten at a time.
##
## Each box gives one weighted roll from catalog.json "loot_boxes", after DDTank 4.1
## (pnkl1999/DDTank41 @ 7fcb552) Bussiness/Managers/ItemBoxMgr.cs CreateItemBox: one drop per box.
## Like gunny-online-main (@ 65a65c7) CloudStore.giftOpen, the roll happens in one profile write
## keyed by a receipt, so replaying the same receipt never pays twice. Unlike both, a pity counter
## guarantees a rare line on every `pity`-th open without one.
## No UI here: the shop panel draws the box and the reveal.

const DATA = preload("res://equipment/catalog.json")
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Shop = preload("res://equipment/shop.gd")

## Most boxes one press opens.
const MAX_OPEN := 10
const GOLD := "gold"
## Reward lines that pay Xu khóa or character experience instead of an item (SD-18).
const BOUND := "bound"
const XP := "xp"


## A box opened from its own view, one roll per box. The fortune chest and its key (SD-18) are stacks
## in Stones.BOXES too but have no loot table here.
static func is_box(id: String) -> bool:
	return Stones.BOXES.has(id) and not table(id).is_empty()


static func table(box_id: String) -> Dictionary:
	var value: Variant = DATA.data.get("loot_boxes", {}).get(box_id, {})
	return value if value is Dictionary else {}


static func rewards(box_id: String) -> Array:
	return table(box_id).get("rewards", [])


static func pity(box_id: String) -> int:
	return int(table(box_id).get("pity", 0))


## Chance of one reward line in percent, before pity.
static func chance(box_id: String, index: int) -> float:
	var lines := rewards(box_id)
	var total := 0
	for line: Dictionary in lines:
		total += int(line.weight)
	return 100.0 * int(lines[index].weight) / total if total > 0 else 0.0


## Opens since the last rare line.
static func misses(profile: Dictionary, box_id: String) -> int:
	return int(profile.get("box_pity", {}).get(box_id, 0))


static func count(profile: Dictionary, box_id: String) -> int:
	return Stones.count(profile, box_id)


## Which reward line `value` in [0, 1) lands on. `forced` rolls only the rare lines.
static func roll_index(lines: Array, value: float, forced: bool) -> int:
	var total := 0
	for line: Dictionary in lines:
		if not forced or line.get("rare", false):
			total += int(line.weight)
	var target := value * total
	for index in range(lines.size()):
		var line: Dictionary = lines[index]
		if forced and not line.get("rare", false):
			continue
		target -= int(line.weight)
		if target < 0.0:
			return index
	return lines.size() - 1


static func problem(profile: Dictionary, box_id: String, amount: int) -> String:
	if rewards(box_id).is_empty():
		return "Hòm này chưa mở được"
	if amount < 1 or amount > MAX_OPEN:
		return "Mỗi lần mở 1–%d hòm" % MAX_OPEN
	if count(profile, box_id) < amount:
		return "Chưa có %s. Mua ở Đạo cụ." % Stones.item(box_id).name if count(profile, box_id) == 0 \
			else "Chỉ còn %d hòm" % count(profile, box_id)
	return ""


## Opens `amount` boxes in one profile write. Read the drops back with `opened(receipt)`.
static func open(box_id: String, amount: int, receipt: String) -> Error:
	if receipt.is_empty():
		return ERR_INVALID_PARAMETER
	var rolls: Array[float] = []
	for index in amount:
		rolls.append(randf())
	return Profile.update(_open.bind(box_id, amount, receipt, rolls))


static func _open(profile: Dictionary, box_id: String, amount: int, receipt: String, rolls: Array[float]) -> Error:
	if not Economy.stone_receipt(profile, receipt).is_empty():
		return ERR_ALREADY_EXISTS
	if not problem(profile, box_id, amount).is_empty() or rolls.size() != amount:
		return ERR_CANT_ACQUIRE_RESOURCE
	var lines := rewards(box_id)
	var limit := pity(box_id)
	var refund := int(table(box_id).get("refund_gold", 0))
	var now := int(Time.get_unix_time_from_system())
	var miss := misses(profile, box_id)
	var money := {}
	var stones := {box_id: -amount}
	var drops: Array = []
	for value in rolls:
		var forced := limit > 0 and miss >= limit - 1
		var line: Dictionary = lines[roll_index(lines, value, forced)]
		var drop := pay(profile, line, refund, now, money, stones)
		drop.rare = bool(line.get("rare", false))
		drop.pity = forced
		miss = 0 if drop.rare else miss + 1
		drops.append(drop)
	var pity_book: Dictionary = profile.get("box_pity", {})
	pity_book[box_id] = miss
	profile.box_pity = pity_book
	settle(profile, "box_open", money, stones, now).merge({"receipt": receipt, "item_id": box_id, "count": amount,
		"drops": drops})
	return OK


## Grants one reward line {id, count} and returns its drop {id, count, refund?}. Currency and experience
## add up in `money`, stacks in `stones`; `settle` writes both. A wearable the player already owns pays
## `refund` Gold instead of a second copy. Shared by loot boxes and the fortune chest (SD-18).
static func pay(profile: Dictionary, line: Dictionary, refund: int, now: int, money: Dictionary,
		stones: Dictionary) -> Dictionary:
	var id: String = line.id
	var drop := {"id": id, "count": int(line.count)}
	if id in [GOLD, BOUND, XP]:
		money[id] = int(money.get(id, 0)) + int(line.count)
	elif not Stones.item(id).is_empty():
		stones[id] = int(stones.get(id, 0)) + int(line.count)
	elif Shop.owned(profile, id):
		drop.refund = refund
		money[GOLD] = int(money.get(GOLD, 0)) + refund
	else:
		Shop._grant(profile, id, 1, now)
	return drop


## Applies what `pay` gathered and writes one ledger line; returns it so the caller can add its receipt.
## A stack that `stones` spends down to 0 leaves the profile.
static func settle(profile: Dictionary, operation: String, money: Dictionary, stones: Dictionary,
		now: int) -> Dictionary:
	if not profile.has("stones"):
		profile.stones = {}
	for id: String in stones:
		profile.stones[id] = clampi(Stones.count(profile, id) + int(stones[id]), 0, Profile.MAX_BALANCE)
		if int(stones[id]) < 0 and int(profile.stones[id]) == 0:
			profile.stones.erase(id)
	var delta := {}
	for currency: String in [GOLD, BOUND]:
		var paid := mini(int(money.get(currency, 0)), Profile.MAX_BALANCE - Economy.balance(profile, currency))
		if paid > 0:
			delta[currency] = paid
	Economy._record(profile, operation, delta, now)
	var entry: Dictionary = profile.ledger.back()
	entry.stones = stones
	if int(money.get(XP, 0)) > 0:
		var xp := mini(int(money[XP]), Profile.MAX_BALANCE - int(profile.get("xp", 0)))
		profile.xp = int(profile.get("xp", 0)) + xp
		entry.xp = xp
	return entry


## Drops of a finished open, in order: [{id, count, rare, pity, refund?}].
static func opened(profile: Dictionary, receipt: String) -> Array:
	return Economy.stone_receipt(profile, receipt).get("drops", [])
