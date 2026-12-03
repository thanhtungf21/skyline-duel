extends RefCounted

## Character level, experience and base HP (SD-13). Pure data and formulas: the profile stores only the
## cumulative experience, and the match rules receive a ready max HP per seat.

const MAX_LEVEL := 50
## Base HP per level 1–50, copied from the DDTank level table (SD-13 L1).
const BASE_HP: Array[int] = [
	500, 600, 700, 800, 900, 1000, 1200, 1300, 1400, 1450,
	1530, 1610, 1690, 1770, 1850, 1970, 2090, 2210, 2330, 2450,
	2620, 2790, 2960, 3130, 3300, 3380, 3460, 3540, 3620, 3700,
	3870, 4040, 4210, 4380, 4550, 4670, 4790, 4910, 5030, 5150,
	5200, 5250, 5300, 5350, 5400, 5450, 5500, 5550, 5600, 5650,
]
## One max HP per this much Defence, as in DDTank.
const DEFENCE_PER_HP := 10
## Experience bonus per level the opponent is above the player, from 5 levels up (SD-13 L7).
const UPSET_GAP := 5
const UPSET_XP_PER_LEVEL := 20


static func clamp_level(level: int) -> int:
	return clampi(level, 1, MAX_LEVEL)


## Experience needed to go from level to level + 1 (SD-13 L2). 0 at the cap.
static func xp_to_next(level: int) -> int:
	if level >= MAX_LEVEL:
		return 0
	var at := clamp_level(level)
	return roundi(3.6 * at + 0.72 * at * at)


## Cumulative experience at which a level starts.
static func xp_for_level(level: int) -> int:
	var total := 0
	for at in range(1, clamp_level(level)):
		total += xp_to_next(at)
	return total


static func level_for_xp(xp: int) -> int:
	var level := 1
	while level < MAX_LEVEL and xp >= xp_for_level(level + 1):
		level += 1
	return level


## Experience earned inside the current level and the amount the level needs, for a progress bar.
static func progress(xp: int) -> Vector2i:
	var level := level_for_xp(xp)
	return Vector2i(xp - xp_for_level(level), xp_to_next(level))


static func base_hp(level: int) -> int:
	return BASE_HP[clamp_level(level) - 1]


static func max_hp(level: int, defence: int) -> int:
	return base_hp(level) + floori(maxi(0, defence) / float(DEFENCE_PER_HP))


## Experience for one finished 1v1 (SD-13): the DDTank PvP formula scaled by the opponent's level,
## plus a bonus for beating the odds against an opponent at least UPSET_GAP levels higher.
static func duel_xp(won: bool, damage: int, knockouts: int, level: int, opponent_level: int) -> int:
	var opponent := clamp_level(opponent_level)
	if damage <= 0 and not won:
		return 1
	var counted := mini(maxi(0, damage), 300 * opponent)
	# The small epsilon keeps float noise such as 63.0000001 from rounding up a whole point.
	var xp := ceili(((2.0 if won else 0.0) + counted * 0.001 + knockouts * 0.5) * opponent * 0.9 - 0.000001)
	var gap := opponent - clamp_level(level)
	if gap >= UPSET_GAP:
		xp += UPSET_XP_PER_LEVEL * gap
	return maxi(1, xp)
