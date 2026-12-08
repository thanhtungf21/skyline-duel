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


static func is_box(id: String) -> bool:
	return Stones.BOXES.has(id)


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
	var gold := 0
	var stones := {box_id: -amount}
	var drops: Array = []
	for value in rolls:
		var forced := limit > 0 and miss >= limit - 1
		var line: Dictionary = lines[roll_index(lines, value, forced)]
		var id: String = line.id
		var drop := {"id": id, "count": int(line.count), "rare": bool(line.get("rare", false)), "pity": forced}
		if id == GOLD:
			gold += int(line.count)
		elif not Stones.item(id).is_empty():
			stones[id] = int(stones.get(id, 0)) + int(line.count)
		elif Shop.owned(profile, id):
			drop.refund = refund
			gold += refund
		else:
			Shop._grant(profile, id, 1, now)
		miss = 0 if drop.rare else miss + 1
		drops.append(drop)
	if not profile.has("stones"):
		profile.stones = {}
	for id: String in stones:
		profile.stones[id] = clampi(Stones.count(profile, id) + int(stones[id]), 0, Profile.MAX_BALANCE)
	if count(profile, box_id) == 0:
		profile.stones.erase(box_id)
	var pity_book: Dictionary = profile.get("box_pity", {})
	pity_book[box_id] = miss
	profile.box_pity = pity_book
	var paid := mini(gold, Profile.MAX_BALANCE - Economy.balance(profile, GOLD))
	Economy._record(profile, "box_open", {GOLD: paid} if paid > 0 else {}, now)
	profile.ledger.back().merge({"receipt": receipt, "item_id": box_id, "count": amount, "stones": stones,
		"drops": drops})
	return OK


## Drops of a finished open, in order: [{id, count, rare, pity, refund?}].
static func opened(profile: Dictionary, receipt: String) -> Array:
	return Economy.stone_receipt(profile, receipt).get("drops", [])
