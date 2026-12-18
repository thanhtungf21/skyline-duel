extends RefCounted
## Stone IDs are stable stack keys in the local profile.
## LEVEL_XP is kept so profiles saved by the old XP forge read back at the same level.
const MAX_TIER := 5
## Công, Thủ, Nhanh or May a Hợp thành stone adds per tier: +10, +20 … +50. The stat of an unstoned piece is its base (5).
const COMPOSE_PER_TIER := 10
## Hats and shirts share the weapon cap since 2026-12-08 (gunny-online lets armour reach +15).
const ARMOR_MAX_LEVEL := 12
const WEAPON_MAX_LEVEL := 12
const LEVEL_XP := [0, 5, 17, 41, 83, 153, 237, 335, 447, 573, 713, 867, 1035]
## Hợp thành and Dung luyện chances follow DDTank41 (commit 7fcb552): ItemComposeHandler.composeRate for
## stone levels 1–5, and FusionMgr.Fusion with the stones' FusionRate for merging from levels 1–4.
const CHANCES := [80, 50, 30, 10, 5]
const MERGE_CHANCES := [100, 100, 100, 70]
const ENHANCE_MERGE_CHANCES := [100, 100, 90, 70]
const FAMILIES := ["enhance", "attack", "defence", "agility", "luck"]
const NAMES := ["Đá cường hóa", "Đá Chu Tước", "Đá Huyền Vũ", "Đá Thanh Long", "Đá Bạch Hổ"]
const EFFECTS := ["Kinh nghiệm cường hóa", "Công", "Thủ", "Nhanh", "May mắn"]
## Bạch Hổ is yellow as in Gunny (user, 2026-12-08), matching the approved Hợp thành concept.
const COLORS := [Color("#159d8b"), Color("#d96752"), Color("#6885c5"), Color("#6b9b45"), Color("#f2d582")]
const MERGE_COUNT := 4
const MAX_ENHANCE_STONES := 3
## Enhancement follows gunny-online-main (Gunny Java 7.9.22, commit 65a65c7) client/src/ForgeRules.java:
## chance = BASE_CHANCE[current level] × 2^(tier − 1) × stones, × the luck charm's multiplier, capped at 100%.
## Values are percent for reaching +1…+12 with one tier-I stone.
const BASE_CHANCE := [80.0, 60.0, 40.0, 25.0, 15.0, 9.0, 5.0, 2.5, 1.2, 0.6, 0.3, 0.15]
## A miss from this level or higher drops the item one level unless the protection charm is used.
const DROP_FROM_LEVEL := 5
## Three luck charms as in Gunny (user, 2026-12-08): 15%, 25% and 50%. One attempt takes at most one of them.
## charm_lucky keeps its old id for the 25% charm so saved stacks stay valid.
const LUCKY_15 := "charm_lucky_15"
const LUCKY := "charm_lucky"
const LUCKY_50 := "charm_lucky_50"
const LUCKY_CHARMS := [LUCKY_15, LUCKY, LUCKY_50]
const PROTECT := "charm_protect"
const CHARMS := {
	LUCKY_15: {"name": "Bùa may mắn 15%", "effect": "Tỷ lệ cường hóa, hợp thành ×1,15", "color": Color("#d9473a"),
		"price": 120, "multiplier": 1.15, "caption": "May 15%"},
	LUCKY: {"name": "Bùa may mắn 25%", "effect": "Tỷ lệ cường hóa, hợp thành ×1,25", "color": Color("#d9a42c"),
		"price": 200, "multiplier": 1.25, "caption": "May 25%"},
	LUCKY_50: {"name": "Bùa may mắn 50%", "effect": "Tỷ lệ cường hóa, hợp thành ×1,5", "color": Color("#8a5cd6"),
		"price": 600, "multiplier": 1.5, "caption": "May 50%"},
	PROTECT: {"name": "Bùa bảo vệ", "effect": "Thất bại không tụt cấp", "color": Color("#4f86c6"), "price": 300,
		"caption": "Bảo vệ"},
}
## Loot boxes (SD-17) stack beside stones so the shop cart, the profile check and the ledger
## treat them like any other consumable. Their drop tables live in catalog.json "loot_boxes".
const BOXES := {
	"box_lucky": {"name": "Hòm may mắn", "effect": "Mở ra 1 món ngẫu nhiên", "color": Color("#c4411b")},
	# SD-18: the fortune chest and its key, after DDTank 4.1 Rương Thần Tài and Chìa Vạn Phúc.
	"chest_fortune": {"name": "Rương Thần Tài", "effect": "Mở ra vòng 18 ô, quay tối đa 8 lượt",
		"color": Color("#d9a42c")},
	"key_fortune": {"name": "Chìa Thần Tài", "effect": "Lượt quay thứ k cần k chìa", "color": Color("#b8862b")},
}
## SD-11 MB-12: service cards used from the bag, after DDTank 4.1 card 11569 (đổi giới). The rule
## lives in gender_change.gd.
const CARDS := {
	"card_gender": {"name": "Thẻ đổi giới", "effect": "Đổi giới tính nhân vật. Đồ đang mặc giữ nguyên; sang nữ thì tóc về Túi để hiện tóc nữ mặc định.",
		"color": Color("#b0549b")},
}
## Most charms of one kind a player may hold, the same as one shop cart line (SD-16).
const MAX_CHARMS := 99


static func key(family: String, tier: int) -> String:
	return "stone_%s_%d" % [family, tier]


static func item(id: String) -> Dictionary:
	if CHARMS.has(id):
		var charm: Dictionary = CHARMS[id]
		return {"name": charm.name, "family": "charm", "tier": 0, "effect": charm.effect, "color": charm.color,
			"kind": "material", "slot_type": "material"}
	if BOXES.has(id):
		var box: Dictionary = BOXES[id]
		return {"name": box.name, "family": "box", "tier": 0, "effect": box.effect, "color": box.color,
			"kind": "material", "slot_type": "material"}
	if CARDS.has(id):
		var card: Dictionary = CARDS[id]
		return {"name": card.name, "family": "card", "tier": 0, "effect": card.effect, "color": card.color,
			"kind": "material", "slot_type": "material"}
	if not id.begins_with("stone_"):
		return {}
	var family := id.get_slice("_", 1)
	var tier := id.get_slice("_", 2).to_int()
	var index := FAMILIES.find(family)
	if index < 0 or tier < 1 or tier > MAX_TIER or id != key(family, tier):
		return {}
	var effect := "Cường hóa theo tỷ lệ" if index == 0 else "+%d %s" % [tier * COMPOSE_PER_TIER, EFFECTS[index]]
	return {"name": "%s cấp %d" % [NAMES[index], tier], "family": family, "tier": tier,
		"effect": effect, "color": COLORS[index], "kind": "material", "slot_type": "material"}


static func count(profile: Dictionary, id: String) -> int:
	return int(profile.get("stones", {}).get(id, 0))


static func starter() -> Dictionary:
	var stacks := {}
	for family: String in FAMILIES:
		stacks[key(family, 1)] = 8 if family == "enhance" else 4
	for tier in range(2, MAX_TIER + 1):
		stacks[key("enhance", tier)] = 1
	stacks[LUCKY] = 2
	stacks[PROTECT] = 2
	return stacks


static func enhancement_xp(record: Dictionary, max_level: int) -> int:
	var saved_level := clampi(int(record.get("enhance_level", 0)), 0, max_level)
	return clampi(int(record.get("enhance_xp", LEVEL_XP[saved_level])), 0, LEVEL_XP[max_level])


static func level_for_xp(xp: int, max_level: int) -> int:
	var level := 0
	while level < max_level and xp >= LEVEL_XP[level + 1]:
		level += 1
	return level


## Saved enhancement level of a record, read through the XP field so profiles from the XP forge keep their level.
static func enhance_level(record: Dictionary, max_level: int) -> int:
	return level_for_xp(enhancement_xp(record, max_level), max_level)


## Luck charm id named by an enhancement request, or "" for none. `true` still means the 25% charm.
static func luck_charm(value: Variant) -> String:
	if value is bool:
		return LUCKY if value else ""
	return str(value) if str(value) in LUCKY_CHARMS else ""


## Success chance in percent for reaching `next_level` with `quantity` enhancement stones of one tier,
## multiplied by the luck charm `lucky` names (a charm id, or true for the 25% charm).
static func enhance_chance(next_level: int, tier: int, quantity: int, lucky: Variant = "") -> float:
	if next_level < 1 or next_level > BASE_CHANCE.size() or tier < 1 or tier > MAX_TIER \
			or quantity < 1 or quantity > MAX_ENHANCE_STONES:
		return 0.0
	var chance: float = BASE_CHANCE[next_level - 1] * pow(2, tier - 1) * quantity
	var charm := luck_charm(lucky)
	return minf(100.0, chance * float(CHARMS[charm].multiplier) if not charm.is_empty() else chance)


## Hợp thành chance in percent for a stone of `tier`, times the luck charm `lucky` names, capped at 100% (XR-N1).
static func compose_chance(tier: int, lucky: Variant = "") -> float:
	if tier < 1 or tier > MAX_TIER:
		return 0.0
	var chance := float(CHANCES[tier - 1])
	var charm := luck_charm(lucky)
	return minf(100.0, chance * float(CHARMS[charm].multiplier) if not charm.is_empty() else chance)


## Dung luyện chance in percent for four stones of `family` and `tier`; 0 at the top tier.
static func merge_chance(family: String, tier: int) -> float:
	if tier < 1 or tier >= MAX_TIER:
		return 0.0
	return float((ENHANCE_MERGE_CHANCES if family == "enhance" else MERGE_CHANCES)[tier - 1])


## Level after one attempt from `level`.
static func enhance_result(level: int, success: bool, protect: bool) -> int:
	if success:
		return level + 1
	return level - 1 if level >= DROP_FROM_LEVEL and not protect else level
