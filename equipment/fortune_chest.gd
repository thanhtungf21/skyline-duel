extends RefCounted
## Fortune chest (SD-18, Rương Thần Tài). Bought with its keys in the shop's Đạo cụ section.
##
## After DDTank 4.1 (pnkl1999/DDTank41 @ 7fcb552):
## - Game.Server/Packets/Client/LotteryOpenBoxHandler.cs AlternateLotteryOpen: opening one chest draws
##   `slots` (18) distinct reward lines at random (ItemBoxMgr.FindLotteryItemBoxByRand).
## - Game.Server/Packets/Client/LotteryRandomSelectHandler.cs: at most `spins` (8) spins, spin k needs and
##   spends k keys, one remaining slot wins (ItemBoxMgr.CreateItemBox) and leaves the ring.
## Skyline additions: a ring holds at least `min_rare` rare lines, every slot shows its weight-based chance
## of the next spin, and each step is one profile write keyed by a receipt so a replay never pays twice.
## The open ring lives in profile.fortune, so a player can leave and keep spinning later.
## No UI here.

const DATA = preload("res://equipment/catalog.json")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const LootBox = preload("res://equipment/loot_box.gd")

const CHEST := "chest_fortune"
const RARE := "rare"
## Times a ring is redrawn for `min_rare` before the last draw is topped up with rare lines.
const MAX_REDRAWS := 50


static func is_chest(id: String) -> bool:
	return not table(id).is_empty()


static func table(chest_id: String) -> Dictionary:
	var value: Variant = DATA.data.get("fortune_chests", {}).get(chest_id, {})
	return value if value is Dictionary else {}


static func rewards(chest_id: String) -> Array:
	return table(chest_id).get("rewards", [])


static func key_of(chest_id: String) -> String:
	return str(table(chest_id).get("key", ""))


static func max_spins(chest_id: String) -> int:
	return int(table(chest_id).get("spins", 0))


static func is_rare(line: Dictionary) -> bool:
	return line.get("tier", "") == RARE


## The chest being spun: {chest, ring: [line index], won: [slot index], spins}, or {} when none is open.
## A malformed save reads as no open chest.
static func state(profile: Dictionary) -> Dictionary:
	var value: Variant = profile.get("fortune", {})
	if value is not Dictionary or value.is_empty():
		return {}
	var lines := rewards(str(value.get("chest", "")))
	var ring: Variant = value.get("ring")
	var won: Variant = value.get("won")
	if lines.is_empty() or ring is not Array or won is not Array or ring.is_empty():
		return {}
	for index: Variant in ring:
		if (index is not int and index is not float) or int(index) < 0 or int(index) >= lines.size():
			return {}
	for slot: Variant in won:
		if (slot is not int and slot is not float) or int(slot) < 0 or int(slot) >= ring.size():
			return {}
	return value


## True while the open chest still has spins left.
static func is_active(profile: Dictionary) -> bool:
	var current := state(profile)
	return not current.is_empty() and int(current.get("spins", 0)) < max_spins(current.chest)


## Keys the next spin needs: spin k costs k. 0 when no spin is left.
static func next_cost(profile: Dictionary) -> int:
	return int(state(profile).spins) + 1 if is_active(profile) else 0


## Ring slots still in play.
static func remaining(profile: Dictionary) -> Array[int]:
	var current := state(profile)
	var slots: Array[int] = []
	if current.is_empty():
		return slots
	for slot in range(current.ring.size()):
		if not current.won.has(slot) and not current.won.has(float(slot)):
			slots.append(slot)
	return slots


## Chance in percent that the next spin lands on ring `slot`: its weight over the weight still in play.
static func chance(profile: Dictionary, slot: int) -> float:
	var current := state(profile)
	var left := remaining(profile)
	if not is_active(profile) or slot not in left:
		return 0.0
	var lines := rewards(current.chest)
	var total := 0
	for index in left:
		total += int(lines[int(current.ring[index])].weight)
	return 100.0 * int(lines[int(current.ring[slot])].weight) / total if total > 0 else 0.0


## Reward line on ring `slot` of the open chest.
static func line_at(profile: Dictionary, slot: int) -> Dictionary:
	var current := state(profile)
	if current.is_empty() or slot < 0 or slot >= current.ring.size():
		return {}
	return rewards(current.chest)[int(current.ring[slot])]


## Draws `slots` distinct line indices. Redraws until the ring holds `min_rare` rare lines; if that keeps
## failing, swaps rare lines in for the last common slots.
static func draw_ring(chest_id: String, rng: RandomNumberGenerator) -> Array[int]:
	var lines := rewards(chest_id)
	var size := mini(int(table(chest_id).get("slots", 0)), lines.size())
	var wanted := int(table(chest_id).get("min_rare", 0))
	var ring: Array[int] = []
	for attempt in MAX_REDRAWS:
		ring = _sample(lines.size(), size, rng)
		if _rare_count(lines, ring) >= wanted:
			return ring
	var spare: Array[int] = []
	for index in range(lines.size()):
		if is_rare(lines[index]) and index not in ring:
			spare.append(index)
	for slot in range(ring.size() - 1, -1, -1):
		if _rare_count(lines, ring) >= wanted or spare.is_empty():
			break
		if not is_rare(lines[ring[slot]]):
			ring[slot] = spare.pop_at(rng.randi_range(0, spare.size() - 1))
	return ring


static func _sample(total: int, size: int, rng: RandomNumberGenerator) -> Array[int]:
	var pool: Array[int] = []
	for index in total:
		pool.append(index)
	var picked: Array[int] = []
	for count in size:
		picked.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	return picked


static func _rare_count(lines: Array, ring: Array[int]) -> int:
	var count := 0
	for index in ring:
		if is_rare(lines[index]):
			count += 1
	return count


## Which remaining slot `value` in [0, 1) lands on, by weight.
static func pick_slot(profile: Dictionary, value: float) -> int:
	var current := state(profile)
	var left := remaining(profile)
	if left.is_empty():
		return -1
	var lines := rewards(current.chest)
	var total := 0
	for slot in left:
		total += int(lines[int(current.ring[slot])].weight)
	var target := value * total
	for slot in left:
		target -= int(lines[int(current.ring[slot])].weight)
		if target < 0.0:
			return slot
	return left.back()


## Why a chest cannot be opened now, or "".
static func open_problem(profile: Dictionary, chest_id: String) -> String:
	if not is_chest(chest_id):
		return "Rương này chưa mở được"
	if is_active(profile):
		return "Rương đang quay. Quay hết lượt hoặc kết thúc trước."
	if Stones.count(profile, chest_id) < 1:
		return "Chưa có %s. Mua ở Đạo cụ." % Stones.item(chest_id).name
	return ""


## Why the next spin cannot happen now, or "".
static func spin_problem(profile: Dictionary) -> String:
	var current := state(profile)
	if current.is_empty():
		return "Chưa mở rương"
	if not is_active(profile):
		return "Đã hết lượt quay"
	var key := key_of(current.chest)
	var have := Stones.count(profile, key)
	if have < next_cost(profile):
		return "Lượt %d cần %d %s, đang có %d" % [int(current.spins) + 1, next_cost(profile), Stones.item(key).name, have]
	return ""


## Opens one chest: spends it and draws a new ring.
static func open(chest_id: String, receipt: String) -> Error:
	if receipt.is_empty():
		return ERR_INVALID_PARAMETER
	return Profile.update(_open.bind(chest_id, receipt, randi()))


static func _open(profile: Dictionary, chest_id: String, receipt: String, seed: int) -> Error:
	if not Economy.stone_receipt(profile, receipt).is_empty():
		return ERR_ALREADY_EXISTS
	if not open_problem(profile, chest_id).is_empty():
		return ERR_CANT_ACQUIRE_RESOURCE
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var ring := draw_ring(chest_id, rng)
	var now := int(Time.get_unix_time_from_system())
	profile.fortune = {"chest": chest_id, "ring": ring, "won": [], "spins": 0, "receipt": receipt}
	LootBox.settle(profile, "fortune_open", {}, {chest_id: -1}, now).merge({"receipt": receipt,
		"item_id": chest_id, "ring": ring.duplicate()})
	return OK


## Spins once: spends next_cost keys and pays the slot it lands on. Read the drop back with `spun`.
static func spin(receipt: String) -> Error:
	if receipt.is_empty():
		return ERR_INVALID_PARAMETER
	return Profile.update(_spin.bind(receipt, randf()))


static func _spin(profile: Dictionary, receipt: String, value: float) -> Error:
	if not Economy.stone_receipt(profile, receipt).is_empty():
		return ERR_ALREADY_EXISTS
	if not spin_problem(profile).is_empty():
		return ERR_CANT_ACQUIRE_RESOURCE
	var current := state(profile)
	var cost := next_cost(profile)
	var slot := pick_slot(profile, value)
	var line := line_at(profile, slot)
	var now := int(Time.get_unix_time_from_system())
	var money := {}
	var stones := {key_of(current.chest): -cost}
	var drop := LootBox.pay(profile, line, int(table(current.chest).get("refund_gold", 0)), now, money, stones)
	drop.slot = slot
	drop.tier = str(line.get("tier", ""))
	current.won.append(slot)
	current.spins = int(current.spins) + 1
	profile.fortune = current
	LootBox.settle(profile, "fortune_spin", money, stones, now).merge({"receipt": receipt,
		"item_id": current.chest, "spin": int(current.spins), "count": cost, "drops": [drop]})
	return OK


## Ends the open chest early. Spins not taken are lost, as in DDTank.
static func close() -> Error:
	return Profile.update(_close)


static func _close(profile: Dictionary) -> Error:
	if state(profile).is_empty():
		return ERR_DOES_NOT_EXIST
	profile.erase("fortune")
	return OK


## Drop of a finished spin: {id, count, slot, tier, refund?}, or {}.
static func spun(profile: Dictionary, receipt: String) -> Dictionary:
	var drops: Array = Economy.stone_receipt(profile, receipt).get("drops", [])
	return drops[0] if not drops.is_empty() else {}
