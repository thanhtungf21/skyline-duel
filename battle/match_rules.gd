extends RefCounted

enum Phase { AIM, FLIGHT, FINISHED }
enum Skill { GUARD }
## Battle items. PLUS_ONE / PLUS_TWO / TRIPLE change how many bullets a shot fires.
## FREEZE and TELEPORT replace the bullet. TELEPORT recharges during the match.
## DAMAGE_30 / DAMAGE_50 add to the shot's damage multiplier and can be stacked (SD-12 GM-3).
## NUCLEAR replaces the bullet with a wide blast and a deep crater, once per match (SD-07 D7).
enum Item { PLUS_ONE, PLUS_TWO, TRIPLE, FREEZE, TELEPORT, DAMAGE_30, DAMAGE_50, NUCLEAR, DAMAGE_10, DAMAGE_20, DAMAGE_40, WIND, RAGE_UP }
enum Ammo { NORMAL, FREEZE, TELEPORT, NUCLEAR }

const Maps = preload("res://battle/duel_map.gd")

const TICKS_PER_SECOND := 60
const FLIGHT_STEPS_PER_SECOND := 25
const STEP := 1.0 / TICKS_PER_SECOND
const FLIGHT_STEP := 1.0 / FLIGHT_STEPS_PER_SECOND
const WIDTH := Maps.WIDTH
const FIGHTER_SIZE := Vector2(28, 42)
const HITBOX := Rect2(Vector2(-FIGHTER_SIZE.x / 2.0, -FIGHTER_SIZE.y), FIGHTER_SIZE)
## Slope pose after DDTank41 PhysicalObj.calcObjectAngle: probe the surface every 2 px up to 15 px each side,
## within CONTACT_SEARCH above or below the surface under the feet, and tilt along the best-fit line. A probe
## into a wall or over a hole is skipped, not fatal, so stepped stairs and 45° ramps still tilt the body.
## The search is centred on the surface under x (not on the feet, which sit on the highest column under the body).
const CONTACT_REACH := 16
const CONTACT_PROBE_STEP := 2
const CONTACT_SEARCH := 10.0
## Launch point of a weapon without its own "launch_point" (thrown kits, quiver, screen): fixed, whatever the aim.
const MUZZLE_OFFSET := Vector2(31, -17)
## The Bay plane leaves the throwing hand whatever weapon is equipped (SD-11), as DDTank41 throws ball 3
## with the throw action: the seat's "throw_launch_point", else this point of bodies without a kneel.
const THROW_LAUNCH_POINT := Vector2(21.4, -6.6)
## SD-09: the Freeze bullet still reaches this far from the edge of the body. It digs no hole.
const FREEZE_RADIUS := 82.0
## SD-09 (2026-12-16), like DDTank41 7fcb552 SimpleBomb.MakeDamage: a blast hurts within its damage radius only,
## and the radius follows the hole it digs. DDTank's crater masks (bomb/18–31.bomb) dig a half width of
## 0.75–1.0 × the ball's Radii, so the radius is the hole's half width (or half mouth) × DAMAGE_REACH_RATIO.
const DAMAGE_REACH_RATIO := 1.1
## Damage share at the edge of the radius: DDTank scales by 1 − distance / Radii / 4, and 0 outside.
const EDGE_DAMAGE_SHARE := 0.75
## Damage radius of a weapon that declares no crater (DDTank41's plain ball Radii).
const UNDUG_RADIUS := 55.0
## DDTank41 map 1021 and standard shell: map weight 10, shell weight 70.
const MAX_SPEED := 2000.0
const GRAVITY := 700.0
## DDTank41 uses integer tenths to choose the next wind and target.
const WIND_TENTHS := 10
const WIND_TARGET_MIN := -40
const WIND_TARGET_MAX := 39
const WIND_ROOKIE_MAX_LEVEL := 9
## Map 1021 and standard shell: wind coefficient 240, mass 10, drag 2.
const WIND_ACCELERATION := 24.0
const AIR_DRAG := 0.2
## Horizontal terrain buckets for the on-demand admin aim search.
const AIM_BUCKET_WIDTH := 64.0
## A direct hit takes 22% of a full health bar.
## HP of a seat whose config sets no max_hp: the Fair room value and the practice target (SD-13).
const MAX_HP := 1000
const BASE_DAMAGE := 220.0
const MIN_ANGLE := 15.0
const MAX_ANGLE := 80.0
const TELEPORT_MIN_ANGLE := 0.0
const TELEPORT_MAX_ANGLE := 90.0
## Stamina refills at the start of every turn and is the budget for skills and items.
## Base 240 plus one point per 30 agility (SD-12 GM-2).
const MAX_STAMINA := 240
const STAMINA_AGILITY_STEP := 30
const SKILL_COSTS := [85]
## WIND (SD-12 GM-8b) is Đổi gió: a bag item for 50 stamina that flips the wind, like DDTank41 VaneSpell.
## RAGE_UP (GM-8d) is Kích nộ: a bag item for 120 stamina that adds RAGE_UP_POINTS, like DDTank41 AttackUpSpell.
const ITEM_COSTS := [110, 110, 110, 150, 150, 70, 85, 150, 50, 60, 80, 50, 120]
const DAMAGE_BONUS := {Item.DAMAGE_10: 0.1, Item.DAMAGE_20: 0.2,
	Item.DAMAGE_30: 0.3, Item.DAMAGE_40: 0.4, Item.DAMAGE_50: 0.5}
const ITEM_CHARGES := {Item.FREEZE: 1, Item.NUCLEAR: 1}
const TELEPORT_RECHARGE_TURNS := 2
## Items that replace the bullet, and the ammo each one loads.
const AMMO_ITEMS := {Item.FREEZE: Ammo.FREEZE, Item.TELEPORT: Ammo.TELEPORT, Item.NUCLEAR: Ammo.NUCLEAR}
## SD-07 D7 Nuclear: the weapon's full damage at the centre and a 90 px crater; like every blast (SD-09)
## its damage radius is the crater × DAMAGE_REACH_RATIO (99 px).
const NUCLEAR_CRATER := 90.0
## Damage multiplier per bullet for +1, +2 and the three-way spread. Using both, or one twice (SD-07 D7),
## multiplies the per-item scales: +1 with +2 is 0.9 × 0.6 = 0.54.
const EXTRA_SHOT_SCALE := [1.0, 0.9, 0.6]
const EXTRA_SHOT_ITEM_SCALE := {Item.PLUS_ONE: 0.9, Item.PLUS_TWO: 0.6}
## +1/+2 rounds leave the muzzle on a fixed 1.0 s clock from the previous launch, even while
## earlier rounds are still flying, like Gunny 4.1's 1000 ms shoot timer (SD-12 GM-14).
const ROUND_INTERVAL_STEPS := FLIGHT_STEPS_PER_SECOND
const SPREAD_SCALE := 0.5
## Damage share of each bullet of a three-way Pow when the weapon's `pow_shot_scale` is absent.
## Pháo and Sấm Sét set 0.40 so a full Pow lands about 1.45× a Lựu Đạn Pow, close to DDTank's 1.38×.
## Giỏ Đồ sets 0.357 (× pow 1.4 = 0.5 a shell), DDTank41 Power 0.5 × 3 shells (bombconfig 7020, ball 411).
const POW_SHOT_SCALE := 0.52
## A one-shot Pow scales its crater by the weapon's `pow_crater` (default 1). Lựu Đạn sets 1.2,
## close to DDTank's Pow Radii 65 against 55. Three-way Pow and the spread item still cut 0.70.
## A weapon with `crater_depth` digs a trapezoid instead of a circle: `crater` is the half width of the
## mouth, the floor is TRAPEZOID_FLOOR of the mouth, and the hole is shallow (Lu Gạch: mouth 56, depth 24).
## The mouth sits a third of the depth above the blast point so it opens on the surface it hit.
## GM-16: a round hole is a half ellipse, as wide as before (2 × crater) but only this share of the radius deep,
## like DDTank41's flattened crater masks (Sấm Sét 103 × 85, Pow 92 × 68, Nuclear 245 × 195).
## Art layers read the same constant for every hole whose depth field is 0.
const CRATER_DEPTH_RATIO := 0.8
## A weapon's `pow_radius` scales the damage reach while Pow is armed (default 1). Sấm Sét sets 1.18
## (each 16.8 px Pow hole reaches 21.8 px), like DDTank41's Pow ball 151 with Radii 65 against 55.
const TRAPEZOID_FLOOR := 0.75
const TRAPEZOID_RISE := 1.0 / 3.0
const SPREAD_DEGREES := 6.0
## Largest speed change (fraction of the centre speed) a three-way side bullet may take to land with the centre one.
const SPREAD_SPEED_BUDGET := 0.17
const GUARD_MULTIPLIER := 0.5
const FREEZE_TURNS := 2
## Real turns a thawed player ignores Freeze (SD-12 GM-5.1). Kept at 0 with several Freeze bag slots
## (GM-8c, 2026-12-16): Freeze on a frozen player resets the ice to FREEZE_TURNS, like DDTank41.
const FREEZE_IMMUNE_TURNS := 0
const MAX_RAGE := 100
## Kích nộ (SD-12 GM-8d): half the bar, as DDTank41 template 10018 adds 100 dander on a 200 bar.
const RAGE_UP_POINTS := 50
## One rage point for every 4 HP lost to the opponent: about two direct hits fill the bar.
const RAGE_HP_PER_POINT := 4
const RAGE_DAMAGE_MULTIPLIER := 1.2
const MOVE_PER_STEP := 1.0
## Highest step a fighter walks up in one move (SD-09 terrain plan). Flat maps are unaffected.
## 7 px as DDTank41 Living.STEP_Y: Gunny maps have 7 px steps on 4 px columns (1026 Xe lửa cars).
const MAX_CLIMB := 7.0
## Fighters stand on the terrain under their centre, like DDTank41 (Map.FindYLineNotEmptyPointDown and
## GameLiving.canStand test x − 1 and x + 1), not under the whole 28 px body: a fighter sinks into a crater and
## drops into a pit once its centre is over it instead of hanging on the last column under its side.
## 2 px each side covers DDTank's 3 px probe on 4 px columns. Over a bottomless gap the whole body still bridges
## (Skytrain car gaps are 20–24 px, and walking never enters a bottomless gap).
const FOOT_HALF_WIDTH := 2.0
## Terrain this high above the feet ahead of the centre is walked onto: it is the slope the prone body tilts along
## (45° over the half width). Taller terrain ahead, or any terrain over the centre, blocks the step. Terrain behind
## never blocks, so walking down into a crater is not stopped by the wall left behind.
const WALL_CLEARANCE := FIGHTER_SIZE.x / 2.0 + 2.0
## SD-09: where a fighter who falls out of the bottom of the map ends up, below the field.
const FALL_OUT_DEPTH := 120.0
## Walking draws from the turn's stamina budget (SD-12 GM-7): one stamina per unit walked.
## Stamina spent walking never adds delay; only items and skills do.
const MOVE_STAMINA_PER_UNIT := 1.0
const AIM_TICKS := 20 * 60
const TELEPORT_SEARCH := 120.0
const TELEPORT_SEARCH_STEP := 2.0
const OPENING_SEED_SALT := 0x5455524E
const CRIT_SEED_SALT := 0x43524954
## SD-07 reward balloon (Q7, gate B approved 2026-12-14). After a turn that dealt damage, 35% to float one
## balloon on a point of that volley's path, as DDTank41 BaseGame.CreateBox does. At most one on the field;
## it stays still until a bullet flies through its 30×30 box (Box.cs Rectangle(-15,-15,30,30)).
const BALLOON_SEED_SALT := 0x42414C4E
const BALLOON_CHANCE := 0.35
const BALLOON_BOX := Rect2(-15, -15, 30, 30)
const BALLOON_FIGHTER_GAP := 120.0
const BALLOON_GROUND_GAP := 60.0
## Rewards drawn with equal weight; each is one stamina-free use of that item.
const BALLOON_REWARDS: Array[int] = [Item.PLUS_ONE, Item.PLUS_TWO, Item.TRIPLE, Item.DAMAGE_20, Item.DAMAGE_30]
## Critical hits (SD-12 GM-9): a plain random draw per bullet that hits the opponent, like Gunny.
## Chance 0.08 + (0.30 - 0.08) × luck / (luck + max(attack, CRIT_ATTACK_FLOOR)): every weapon crits at least 8%, and luck weighed against
## the shooter's own attack lifts it toward 30%, so a heavy hitter needs more luck for the same rate.
## Multiplier 1.5 + 0.3 × luck / (800 + luck). Luck has no cap; both curves saturate.
const CRIT_LUCK_K := 800.0
const CRIT_CHANCE_FLOOR := 0.08
const CRIT_CHANCE_SCALE := 0.30
const CRIT_ATTACK_FLOOR := 100
const CRIT_BASE_MULTIPLIER := 1.5
const CRIT_EXTRA_MULTIPLIER := 0.3
## Luck and attack of a seat whose config sets no crit fields (Fair room, bare configs), so luck stays part of every match (GM-9.5).
const FAIR_LUCK := 100
const FAIR_ATTACK := 100
## Turn order (SD-12 GM-1): every resolved volley adds delay to the shooter and the lower delay plays next.
## Base delay falls with agility like Gunny: 1600 at 0 agility toward 400.
const DELAY_BASE := 1600.0
const DELAY_AGILITY_GAIN := 1200.0
const DELAY_ATTACK_DIVISOR := 10.0
const DELAY_STAMINA_WEIGHT := 6.0
## Rage granted for passing the turn on purpose.
const PASS_RAGE := 20
## Rage granted to the shooter for every volley released, hit or miss (SD-12 GM-4).
const SHOT_RAGE := 10

## DDTank 4.1 armour layers (Living.MakeDamage): Hộ giáp uses K 500, Thủ uses K 600, each capped at 95%.
const ARMOR_LAYER_CAP := 0.95
const GUARD_K := 500.0
const DEFENCE_K := 600.0

var map_id: Maps.Id
var terrain: Array:
	set(value):
		terrain = value
		_contact_feet.fill(Vector2.INF)
var _contact_feet := PackedVector2Array([Vector2.INF, Vector2.INF])
## SD-09: shapes no crater cuts (Maps.indestructible), keyed by Rect2. Empty on the drawn maps.
var _indestructible := {}
var _contacts: Array[Transform2D] = [Transform2D.IDENTITY, Transform2D.IDENTITY]
## Every blast that cut terrain, as Vector4(x, y, radius, depth), oldest first. depth 0 is a circle; above 0 it is
## the trapezoid hole (radius = half mouth). Art layers draw holes from it.
var craters: Array[Vector4] = []
var feet := PackedVector2Array()
## Seats that fell out of the bottom of the map this match (SD-09). Their HP is 0.
var fallen := [false, false]
## Distance walked this turn and the whole stamina points already charged for it.
var walked := 0.0
var walk_spent := 0
## Max HP per seat from the seat config (level, Defence and gear, SD-13 LV-2), MAX_HP when unset.
var max_hp := PackedInt32Array([MAX_HP, MAX_HP])
var health := PackedInt32Array([MAX_HP, MAX_HP])
## Team of each seat (SD-12 GM-18): 0 Đội Xanh, 1 Đội Cam, from the seat config "team", else the seat
## index. The HP bars take their colour from it, as DDTank41 does (GameLiving.as: _HPStrip.setFrame(info.team)).
## Damage does not read it: in 1v1 the two seats are always on opposite teams.
var teams := PackedInt32Array([0, 1])
var stamina := PackedInt32Array([MAX_STAMINA, MAX_STAMINA])
var guarding := [false, false]
## Damage-percentage items selected for the shot being aimed.
var damage_items: Array[int] = []
var rage := PackedInt32Array([0, 0])
var rage_armed := false
## Buffs the last shot carried, locked when it is fired and cleared when the turn passes, so both seats
## can read them while the volley plays out (SD-11 HK-2). Item ids, plus BUFF_GUARD and BUFF_RAGE.
const BUFF_GUARD := -1
const BUFF_RAGE := -2
var shot_buffs: Array[int] = []
## Loadout of the shot being aimed: extra sequential rounds, three-way spread and ammo type.
## extra_items lists each +1/+2 used (two at most, a repeat allowed); extra_shots is their total rounds.
var extra_items: Array[int] = []
var extra_shots := 0
var spread := false
var ammo := Ammo.NORMAL
var frozen := PackedInt32Array([0, 0])
## Counts the frozen player's real turns after thawing; while above 0 a freeze shot has no effect.
var freeze_immune := PackedInt32Array([0, 0])
var item_charges := [{}, {}]
var purchased_items := false
## SD-02 4.3: the three carry slots each seat filled in the room, in order (-1 = empty). Each slot is one use;
## two of the same item are two slots. `bag_spent` marks used slots, `bag_turn` the slots used this turn.
const BAG_SLOTS := 3
var bags := [[-1, -1, -1], [-1, -1, -1]]
var bag_spent := [[false, false, false], [false, false, false]]
var bag_turn: Array[int] = []
## Match turn at which each seat can fire Bay again. Skipped turns use the same turn counter.
var teleport_ready_turn := PackedInt32Array([0, 0])
var flights: Array[Dictionary] = []
var rounds_left := 0
var active := 0
var facing := Vector2(1.0, -1.0)
var winner := -1
const MAX_TURNS := 30
var finish_reason := ""
var turn := 1
var aim_ticks := AIM_TICKS
## Signed field wind in HUD units, with a resolution of one tenth.
var wind := 0.0
## Đổi gió was used this turn (GM-8b): one flip per turn, since a second would only undo it.
var wind_flipped := false
## Wind from each seat's last playable turn. Frozen skips do not record a new sample.
var last_aim_wind := PackedFloat32Array([NAN, NAN])
var phase := Phase.AIM
var projectile := Vector2.ZERO
var impact := Vector2.ZERO
var has_impact := false
var practice := false
var skills_enabled := true
var items_enabled: bool
## HP each seat has taken off its opponent this match, for end-of-match experience (SD-13 LV-3).
var damage_dealt := PackedInt32Array([0, 0])
var shots := 0
var hits := 0
var shots_to_break := 0
## Things that happened since the last take_events(): blast, freeze, thaw, teleport, skip_turn, extra_turn, pass_turn, launch,
## terrain_changed and fall (a seat dropping to a lower surface, or out of the map when "out" is true).
var events: Array[Dictionary] = []
var _volley_angle := 0.0
var _volley_power := 0.0
var _volley_scale := 1.0
var _volley_ammo := Ammo.NORMAL
var _volley_round := 0
## Flight steps since the last round left the muzzle.
var _round_steps := 0
var _flight_step_progress := 0
var _volley_hit := false
var _rng := RandomNumberGenerator.new()
var _wind_target := 0
var _wind_locked := false
var _crit_rng := RandomNumberGenerator.new()
## Reward balloon centre, or Vector2.INF when none floats. Its own RNG keeps wind and crit draws unchanged.
var balloon := Vector2.INF
## Item each seat may use once without stamina (reward balloon), or -1. Held until used.
var free_item := PackedInt32Array([-1, -1])
var _balloon_rng := RandomNumberGenerator.new()
var _volley_path := PackedVector2Array()
var _volley_damage := 0
var weapons: Array[Dictionary] = [{}, {}]
var delay := PackedInt32Array([0, 0])
var _agility := PackedInt32Array([0, 0])
var _volley_spent := 0
var _volley_direction := 1.0
var _volley_shooter := 0


func _init(
	seed_value: int, selected_map := Maps.DEFAULT_MAP, practice_mode := false, allow_items := true,
	p1_agility := 0, p2_agility := 0, weapon_loadouts: Array[Dictionary] = [],
	seat_levels := PackedInt32Array()
) -> void:
	map_id = selected_map
	terrain = Maps.terrain(map_id)
	for shape: Rect2 in Maps.indestructible(map_id):
		_indestructible[shape] = true
	feet = PackedVector2Array([Maps.spawn(map_id, 0), Maps.spawn(map_id, 1)])
	practice = practice_mode
	if not practice:
		for level in seat_levels:
			_wind_locked = _wind_locked or (level > 0 and level <= WIND_ROOKIE_MAX_LEVEL)
	skills_enabled = not practice_mode
	items_enabled = allow_items
	for index in range(2):
		item_charges[index] = ITEM_CHARGES.duplicate()
	if weapon_loadouts.size() == weapons.size():
		weapons = weapon_loadouts.duplicate(true)
	for config in weapons:
		if not config.has("crit"):
			config.crit = crit_chance(FAIR_LUCK, FAIR_ATTACK)
			config.crit_mult = crit_multiplier(FAIR_LUCK)
	_agility = PackedInt32Array([p1_agility + int(weapons[0].get("agi", 0)), p2_agility + int(weapons[1].get("agi", 0))])
	for index in range(2):
		max_hp[index] = maxi(1, int(weapons[index].get("max_hp", MAX_HP)))
		teams[index] = int(weapons[index].get("team", index))
	health = max_hp.duplicate()
	stamina = PackedInt32Array([stamina_cap(0), stamina_cap(1)])
	if not practice:
		active = _opening_player(seed_value, _agility[0], _agility[1])
	_rng.seed = seed_value
	_crit_rng.seed = seed_value ^ CRIT_SEED_SALT
	_balloon_rng.seed = seed_value ^ BALLOON_SEED_SALT
	_roll_wind()


func _opening_player(seed_value: int, p1_agility: int, p2_agility: int) -> int:
	if p1_agility != p2_agility:
		return 0 if p1_agility > p2_agility else 1
	# Use a separate seeded draw so opening the match never consumes a wind sample.
	var opening_rng := RandomNumberGenerator.new()
	opening_rng.seed = seed_value ^ OPENING_SEED_SALT
	return opening_rng.randi_range(0, 1)


func fighter(index: int) -> Rect2:
	return _fighter_at(feet[index])


func _fighter_at(position: Vector2) -> Rect2:
	return Rect2(position + HITBOX.position, HITBOX.size)


## The prone pose and the damage hitbox share the same unmirrored ground transform.
## The upright movement footprint keeps ledge blocking predictable.
func ground_contact(index: int) -> Transform2D:
	var position := feet[index]
	if _contact_feet[index] != position:
		_contact_feet[index] = position
		_contacts[index] = _sample_contact(position)
	return _contacts[index]


func _sample_contact(position: Vector2) -> Transform2D:
	var flat := Transform2D(0.0, position)
	if position.x - CONTACT_REACH < 0.0 or position.x + CONTACT_REACH >= WIDTH:
		return flat
	var nearby: Array[Rect2] = []
	var reach := maxf(CONTACT_REACH, FIGHTER_SIZE.x)
	for shape: Rect2 in terrain:
		if (shape.end.x > position.x - reach and shape.position.x <= position.x + reach
				and shape.position.y <= position.y + FIGHTER_SIZE.y and shape.end.y > position.y - FIGHTER_SIZE.y):
			nearby.append(shape)
	var reference := _contact_surface(position.x, position.y, position.y + FIGHTER_SIZE.y, nearby)
	if not is_finite(reference):
		reference = position.y
	var points: Array[Vector2] = []
	for offset in range(-CONTACT_REACH + 1, CONTACT_REACH, CONTACT_PROBE_STEP):
		var x := position.x + offset
		var surface := _contact_surface(x, reference - CONTACT_SEARCH, reference + CONTACT_SEARCH, nearby)
		if is_finite(surface):
			points.append(Vector2(x, surface))
	if points.size() < 2:
		return flat
	# Least-squares line through the surface points.
	var mean := Vector2.ZERO
	for point in points:
		mean += point
	mean /= points.size()
	var spread := 0.0
	var covariance := 0.0
	for point in points:
		spread += (point.x - mean.x) * (point.x - mean.x)
		covariance += (point.x - mean.x) * (point.y - mean.y)
	if is_zero_approx(spread):
		return flat
	var slope := covariance / spread
	if is_zero_approx(slope):
		return flat
	# Rest the tilted bottom edge on the highest column under it so the body never sinks into a step.
	var rotation := atan(slope)
	var half_width := FIGHTER_SIZE.x * 0.5 * cos(rotation)
	var ceiling := position.y - half_width * absf(slope) - 1.0
	var y := INF
	for shape in nearby:
		if shape.position.y < ceiling:
			continue
		var low := maxf(-half_width, shape.position.x - position.x)
		var high := minf(half_width, shape.end.x - position.x)
		if low < high:
			y = minf(y, shape.position.y - maxf(low * slope, high * slope))
	if not is_finite(y):
		return flat
	return Transform2D(rotation, Vector2(position.x, y))


## Highest terrain top at x between top_limit and bottom_limit, or INF over a hole or when terrain
## still fills x at top_limit (a wall).
func _contact_surface(x: float, top_limit: float, bottom_limit: float, shapes: Array[Rect2]) -> float:
	var top := INF
	for shape in shapes:
		if x < shape.position.x or x >= shape.end.x:
			continue
		if shape.position.y < top_limit:
			if shape.end.y > top_limit:
				return INF
			continue
		if shape.position.y <= bottom_limit:
			top = minf(top, shape.position.y)
	return top


func take_events() -> Array[Dictionary]:
	var taken := events
	events = []
	return taken


## Units the active seat can still walk with the stamina left after the selected items.
func walk_left() -> float:
	return maxf(0.0, (stamina[active] + walk_spent) / MOVE_STAMINA_PER_UNIT - walked)


func can_move() -> bool:
	return not practice and phase == Phase.AIM and walk_left() > 0.0


func move_active(direction: int) -> void:
	if direction == 0 or practice or phase != Phase.AIM:
		return
	facing[active] = signf(direction)
	if not can_move():
		return
	var position := feet[active]
	var half_width := FIGHTER_SIZE.x / 2.0
	var distance := minf(MOVE_PER_STEP, walk_left()) * signi(direction)
	position.x = clampf(position.x + distance, half_width, WIDTH - half_width)
	if position.x == feet[active].x:
		return
	# Step onto ground up to MAX_CLIMB above the feet (slopes such as the Skytrain ramps); higher edges block.
	var ground := _ground_below(position.x, position.y - MAX_CLIMB)
	if not is_finite(ground):
		return
	position.y = ground
	if _body_blocked(position, signi(direction)):
		return
	# Fighters walk through each other like DDTank41 (GameLiving.getNextWalkPoint checks only terrain and map edges).
	walked += absf(position.x - feet[active].x)
	if position.y > feet[active].y + MAX_CLIMB:
		events.append({"type": "fall", "player": active, "from": feet[active], "to": position, "out": false})
	feet[active] = position
	var charge := ceili(walked * MOVE_STAMINA_PER_UNIT - 0.0001) - walk_spent
	stamina[active] -= charge
	walk_spent += charge


## Highest supporting surface at or below min_y under the centre of a fighter at x; under the whole body when
## nothing is below the centre down to the bottom of the field; or INF.
func _ground_below(x: float, min_y: float) -> float:
	var half_width := FIGHTER_SIZE.x / 2.0
	var centre := INF
	var body := INF
	for shape: Rect2 in terrain:
		if shape.position.y < min_y or x - half_width >= shape.end.x or x + half_width <= shape.position.x:
			continue
		body = minf(body, shape.position.y)
		if x - FOOT_HALF_WIDTH < shape.end.x and x + FOOT_HALF_WIDTH > shape.position.x:
			centre = minf(centre, shape.position.y)
	return centre if is_finite(centre) else body


## Whether terrain fills the head room over the centre, or rises more than WALL_CLEARANCE on the body's side
## toward direction (both sides when direction is 0).
func _body_blocked(position: Vector2, direction := 0) -> bool:
	var centre := Rect2(position.x - FOOT_HALF_WIDTH, position.y - FIGHTER_SIZE.y,
		FOOT_HALF_WIDTH * 2.0, FIGHTER_SIZE.y)
	var upper := Rect2(position + HITBOX.position, Vector2(FIGHTER_SIZE.x, FIGHTER_SIZE.y - WALL_CLEARANCE))
	if direction != 0:
		upper.size.x /= 2.0
		if direction > 0:
			upper.position.x = position.x
	for shape: Rect2 in terrain:
		if centre.intersects(shape) or upper.intersects(shape):
			return true
	return false


## Launch point of the active fighter.
func muzzle() -> Vector2:
	return muzzle_at(active, facing[active])


## World-space launch point for a given seat and facing. The offset is mirrored first, then rotated
## by the terrain angle for explicit launch points. The origin remains the rules' feet.
## `shot_ammo` names the shell when it is not the loaded `ammo` (a volley already under way).
func muzzle_at(index: int, direction: float, shot_ammo := -1) -> Vector2:
	var offset := muzzle_offset(index, shot_ammo) * Vector2(direction, 1.0)
	var point: Array = weapons[index].get("launch_point", [])
	if point.size() == 2 or (ammo if shot_ammo < 0 else shot_ammo) == Ammo.TELEPORT:
		offset = offset.rotated(ground_contact(index).get_rotation())
	return feet[index] + offset


## Flat, right-facing launch offset from combat loadout, including any vertical art compensation.
## Weapons without an explicit launch point use MUZZLE_OFFSET; the Bay plane uses THROW_LAUNCH_POINT.
func muzzle_offset(index: int, shot_ammo := -1) -> Vector2:
	if (ammo if shot_ammo < 0 else shot_ammo) == Ammo.TELEPORT:
		var throw: Array = weapons[index].get("throw_launch_point", [])
		return Vector2(throw[0], throw[1]) if throw.size() == 2 else THROW_LAUNCH_POINT
	var point: Array = weapons[index].get("launch_point", [])
	return Vector2(point[0], point[1]) if point.size() == 2 else MUZZLE_OFFSET


func min_angle() -> float:
	return TELEPORT_MIN_ANGLE if ammo == Ammo.TELEPORT else float(weapons[active].get("angles", [MIN_ANGLE, MAX_ANGLE])[0])


func max_angle() -> float:
	return TELEPORT_MAX_ANGLE if ammo == Ammo.TELEPORT else float(weapons[active].get("angles", [MIN_ANGLE, MAX_ANGLE])[1])


## Turn budget of a seat: 240 plus one point per 30 agility.
func stamina_cap(index: int) -> int:
	return stamina_for_agility(_agility[index])


## Turn budget for this much agility; the profile screens read it too (SD-15).
static func stamina_for_agility(agility: int) -> int:
	return MAX_STAMINA + floori(maxi(0, agility) / float(STAMINA_AGILITY_STEP))


static func _luck_share(luck: int) -> float:
	var positive := maxi(luck, 0)
	return positive / (CRIT_LUCK_K + positive)


## Chance that a bullet from a seat with this much luck and attack lands a critical hit.
static func crit_chance(luck: int, attack: int) -> float:
	var positive := maxi(luck, 0)
	return CRIT_CHANCE_FLOOR + (CRIT_CHANCE_SCALE - CRIT_CHANCE_FLOOR) * positive / (positive + maxi(attack, CRIT_ATTACK_FLOOR))


## One armour layer of DDTank 4.1 Living.MakeDamage: 0.95 * v / (k + v), nothing below zero.
static func armor_layer(value: float, k: float) -> float:
	return ARMOR_LAYER_CAP * value / (k + value) if value > 0.0 else 0.0


## Share of damage a target removes, after DDTank 4.1 Living.MakeDamage. The layers stack as
## 1 - (1 - g)(1 - d). Unlike 4.1, the shooter's level and luck do not strip armour (SD-11 E5).
static func damage_reduction(guard: float, defence: float) -> float:
	var g := armor_layer(guard, GUARD_K)
	var d := armor_layer(defence, DEFENCE_K)
	return g + d - g * d


## Damage multiplier of a critical hit for a seat with this much luck.
static func crit_multiplier(luck: int) -> float:
	return CRIT_BASE_MULTIPLIER + CRIT_EXTRA_MULTIPLIER * _luck_share(luck)


## Multiplier against the opponent for the active volley. Damage items add up ("1 + Σ items", as
## Gunny sums percentage bonuses) and Pow then multiplies that sum like DDTank41: AddWoudSpell adds to
## CurrentDamagePlus, StuntCommand does CurrentShootMinus *= Ball.Power. x3 and +1/+2 are per-bullet
## scales (_volley_scale), so the order the items are pressed never changes the result.
func damage_multiplier(weapon: Dictionary = {}) -> float:
	var total := 1.0
	for item in damage_items:
		total += DAMAGE_BONUS[item]
	if rage_armed:
		total *= float(weapon.get("pow", RAGE_DAMAGE_MULTIPLIER))
	return total


func can_use_skill(skill: int) -> bool:
	if not skills_enabled or phase != Phase.AIM or skill < 0 or skill >= SKILL_COSTS.size():
		return false
	if practice and skill == Skill.GUARD:
		return false
	if stamina[active] < SKILL_COSTS[skill]:
		return false
	return not guarding[active]


func use_skill(skill: int) -> bool:
	if not can_use_skill(skill):
		return false
	stamina[active] -= SKILL_COSTS[skill]
	guarding[active] = true
	return true


## Why an item or Pow cannot be used now. The HUD greys out CONFLICT with a lock and only fades the rest.
## CALM: Đổi gió with no wind to flip (wind 0, e.g. the rookie wind lock). FULL: Kích nộ on a full bar.
enum Block { NONE, PHASE, OFF, USED, CHARGES, CONFLICT, STAMINA, EMPTY, CALM, FULL }


## Pow (SD-07 D1–D2, like DDTank41 UseSpecialSkill): spends the whole bar at once and cannot be cancelled.
## x3 and the ammo items exclude it in either order; +1, +2 and damage items stay usable before or after.
func can_use_rage() -> bool:
	return rage_block() == Block.NONE


func rage_block() -> Block:
	if practice or phase != Phase.AIM:
		return Block.PHASE
	if rage_armed:
		return Block.USED
	if not rage_conflicts().is_empty():
		return Block.CONFLICT
	return Block.NONE if rage[active] == MAX_RAGE else Block.STAMINA


## Used items that keep Pow off: x3 and any ammo item.
func rage_conflicts() -> Array[int]:
	var found: Array[int] = []
	if spread:
		found.append(Item.TRIPLE)
	if ammo != Ammo.NORMAL:
		found.append(ammo_item())
	return found


func use_rage() -> bool:
	if not can_use_rage():
		return false
	rage_armed = true
	rage[active] = 0
	return true


## True once the active seat has used the item this turn.
func item_used(item: int) -> bool:
	match item:
		Item.PLUS_ONE, Item.PLUS_TWO:
			return item in extra_items
		Item.TRIPLE:
			return spread
		Item.WIND:
			return wind_flipped
	if AMMO_ITEMS.has(item):
		return ammo == AMMO_ITEMS[item]
	return item in damage_items


## Times the item was used this turn: +1 and +2 may be used twice (SD-07 D7b, like DDTank41).
func item_uses(item: int) -> int:
	if item == Item.PLUS_ONE or item == Item.PLUS_TWO:
		return extra_items.count(item)
	return int(item_used(item))


## Uses of the +1/+2/x3 group this turn; DDTank41 allows two (CheckCanUseItem, pushUseProp).
func extra_group_uses() -> int:
	return extra_items.size() + int(spread)


## The item that loaded the current ammo, or -1 for a normal bullet.
func ammo_item() -> int:
	return AMMO_ITEMS.find_key(ammo) if ammo != Ammo.NORMAL else -1


## Bay is a free built-in skill with a recharge (key F). A bought Bay is its own bag slot and never
## counts here, so using one leaves the built-in recharge alone (SD-02 4.3, 2026-12-15).
func charges_left(item: int) -> int:
	if purchased_items and AMMO_ITEMS.has(item) and item != Item.TELEPORT:
		return item_charges[active].get(item, 0)
	if item == Item.TELEPORT:
		return int(teleport_turns_left(active) == 0)
	return item_charges[active].get(item, -1)


func teleport_turns_left(seat: int) -> int:
	return maxi(0, teleport_ready_turn[seat] - turn)


## Stamina the active seat pays for an item: 0 for the free use a reward balloon gave.
func item_cost(item: int) -> int:
	return 0 if free_item[active] == item else ITEM_COSTS[item]


func has_balloon() -> bool:
	return balloon != Vector2.INF


## Pickup box of the floating balloon in field coordinates.
func balloon_box() -> Rect2:
	return Rect2(balloon + BALLOON_BOX.position, BALLOON_BOX.size)


## SD-07 (2026-12-15): using an item is final. Stamina goes at once, nothing is refunded, and an item that
## would undo or waste one already used is blocked (see docs/plan/sd-07-item-use-immediate.md).
func can_use_item(item: int) -> bool:
	return item_block(item) == Block.NONE


func item_block(item: int) -> Block:
	return _item_block(item, false)


func _item_block(item: int, from_bag: bool) -> Block:
	if phase != Phase.AIM or item < 0 or item >= ITEM_COSTS.size():
		return Block.PHASE
	# The room switch covers +1/+2/x3/Freeze/Teleport/Nuclear; damage items replace the old skill and stay on.
	if not items_enabled and not DAMAGE_BONUS.has(item):
		return Block.OFF
	if practice and (not skills_enabled or AMMO_ITEMS.has(item)):
		return Block.OFF
	var repeatable := item == Item.PLUS_ONE or item == Item.PLUS_TWO
	if item_used(item) and (not repeatable or extra_group_uses() >= 2):
		return Block.USED
	if not from_bag and charges_left(item) == 0:
		return Block.CHARGES
	if not item_conflicts(item).is_empty():
		return Block.CONFLICT
	if item == Item.WIND and roundi(wind * WIND_TENTHS) == 0:
		return Block.CALM
	if item == Item.RAGE_UP and rage[active] >= MAX_RAGE:
		return Block.FULL
	if stamina[active] < item_cost(item):
		return Block.STAMINA
	return Block.NONE


## Used items (and BUFF_RAGE for Pow) that keep this item off this turn. Freeze and Bay replace the shot,
## so they go alone; Nuclear goes with +1/+2/x3/damage like DDTank41's atom bomb but never with Pow.
func item_conflicts(item: int) -> Array[int]:
	var found: Array[int] = []
	var swaps_shot := ammo == Ammo.FREEZE or ammo == Ammo.TELEPORT
	match item:
		Item.PLUS_ONE, Item.PLUS_TWO, Item.TRIPLE:
			if extra_group_uses() >= 2:
				for used in extra_items:
					if not used in found:
						found.append(used)
				if spread:
					found.append(Item.TRIPLE)
			if item == Item.TRIPLE and rage_armed:
				found.append(BUFF_RAGE)
			if swaps_shot:
				found.append(ammo_item())
		Item.FREEZE, Item.TELEPORT:
			for used in extra_items:
				if not used in found:
					found.append(used)
			if spread:
				found.append(Item.TRIPLE)
			found.append_array(damage_items)
			if rage_armed:
				found.append(BUFF_RAGE)
			if ammo != Ammo.NORMAL and ammo != AMMO_ITEMS[item]:
				found.append(ammo_item())
		Item.NUCLEAR:
			if rage_armed:
				found.append(BUFF_RAGE)
			if swaps_shot:
				found.append(ammo_item())
		Item.WIND, Item.RAGE_UP:
			# Đổi gió changes the air and Kích nộ the bar, not the shot, so both go with every item and Pow.
			pass
		_:
			if swaps_shot:
				found.append(ammo_item())
	return found


## Fills the carry slots from the room's bags (one list of item ids per seat). Ammo items in the bags
## also set `item_charges`, which counts the unused slots of each.
func set_bags(loadouts: Array) -> void:
	purchased_items = true
	for seat in 2:
		var items: Array = loadouts[seat] if seat < loadouts.size() else []
		bags[seat] = []
		bag_spent[seat] = []
		item_charges[seat] = {}
		for slot in BAG_SLOTS:
			var item: int = items[slot] if slot < items.size() else -1
			bags[seat].append(item)
			bag_spent[seat].append(false)
			if item >= 0 and item != Item.TELEPORT and AMMO_ITEMS.has(item):
				item_charges[seat][item] = item_charges[seat].get(item, 0) + 1


## True when a bag slot holding `item` was used this turn (a bought Bay, not the built-in one).
func bag_used_item(item: int) -> bool:
	for slot in bag_turn:
		if bags[active][slot] == item:
			return true
	return false


func bag_item(slot: int) -> int:
	return bags[active][slot] if slot >= 0 and slot < BAG_SLOTS else -1


## Why the active seat's carry slot cannot be used now: EMPTY for an empty slot, CHARGES once spent, else
## the item's own block, without the built-in Bay recharge.
func bag_block(slot: int) -> Block:
	var item := bag_item(slot)
	if item < 0:
		return Block.EMPTY
	if bag_spent[active][slot]:
		return Block.USED if slot in bag_turn else Block.CHARGES
	return _item_block(item, true)


func use_bag(slot: int) -> bool:
	if bag_block(slot) != Block.NONE:
		return false
	var item := bag_item(slot)
	bag_spent[active][slot] = true
	bag_turn.append(slot)
	_apply_item(item, true)
	return true


## Spends the item for the shot being aimed. Charges, the Bay recharge and a balloon's free use go now too.
## With bags, Freeze and Nuclear spend the first unused slot that holds them; F is always the built-in Bay.
func use_item(item: int) -> bool:
	if not can_use_item(item):
		return false
	if purchased_items and AMMO_ITEMS.has(item) and item != Item.TELEPORT:
		for slot in BAG_SLOTS:
			if bags[active][slot] == item and not bag_spent[active][slot]:
				return use_bag(slot)
	_apply_item(item, false)
	return true


func _apply_item(item: int, from_bag: bool) -> void:
	stamina[active] -= item_cost(item)
	if free_item[active] == item:
		events.append({"type": "free_item_used", "player": active, "item": item})
		free_item[active] = -1
	match item:
		Item.PLUS_ONE, Item.PLUS_TWO:
			extra_items.append(item)
			extra_shots += 1 if item == Item.PLUS_ONE else 2
		Item.TRIPLE:
			spread = true
		Item.WIND:
			_flip_wind()
		Item.RAGE_UP:
			_boost_rage()
		Item.FREEZE, Item.TELEPORT, Item.NUCLEAR:
			ammo = AMMO_ITEMS[item]
			if item == Item.TELEPORT:
				# Only the built-in Bay restarts its recharge; a bought Bay leaves it as it is.
				if not from_bag:
					teleport_ready_turn[active] = turn + TELEPORT_RECHARGE_TURNS
			elif item_charges[active].has(item):
				item_charges[active][item] -= 1
		_:
			damage_items.append(item)


## Damage share of each bullet from the +1/+2 items used: 0.9 per +1 and 0.6 per +2, multiplied
## like DDTank41 AddAttackSpell's CurrentShootMinus.
func extra_shot_scale() -> float:
	var scale := 1.0
	for item in extra_items:
		scale *= EXTRA_SHOT_ITEM_SCALE[item]
	return scale


func pow_spread() -> bool:
	return rage_armed and int(weapons[active].get("shots", 1)) == 3


func fire(angle: float, power: float) -> void:
	if phase != Phase.AIM:
		return
	has_impact = false
	_volley_hit = false
	_volley_shooter = active
	_volley_direction = facing[active]
	_volley_angle = clampf(angle, min_angle(), max_angle())
	_volley_power = clampf(power, 0.0, 1.0)
	_volley_spent = item_spent()
	_volley_ammo = ammo
	_volley_path.clear()
	_volley_damage = 0
	_lock_shot_buffs()
	_volley_scale = extra_shot_scale() * (SPREAD_SCALE if spread else 1.0)
	_volley_round = 0
	_round_steps = 0
	_flight_step_progress = 0
	rounds_left = extra_shots
	if practice:
		shots += 1
	# Charges, the Bay recharge, the free item and a Pow's bar were all spent by use_item / use_rage.
	if not practice:
		rage[active] = mini(MAX_RAGE, rage[active] + SHOT_RAGE)
	phase = Phase.FLIGHT
	_launch_round()


func _lock_shot_buffs() -> void:
	shot_buffs.clear()
	shot_buffs.append_array(extra_items)
	if spread:
		shot_buffs.append(Item.TRIPLE)
	if ammo != Ammo.NORMAL:
		shot_buffs.append(ammo_item())
	shot_buffs.append_array(damage_items)
	if guarding[active]:
		shot_buffs.append(BUFF_GUARD)
	if rage_armed:
		shot_buffs.append(BUFF_RAGE)


func _launch_round() -> void:
	var direction := _volley_direction
	var speed := launch_speed(_volley_power)
	var three_way := pow_spread()
	var fan := spread or three_way
	var lanes := [-1, 0, 1] if fan else [0]
	var elevation := shot_angle(_volley_shooter, _volley_angle, direction)
	var multipliers := spread_speed_scales(elevation, speed) if fan else Vector3.ONE
	var pow_share := float(weapons[_volley_shooter].get("pow_shot_scale", POW_SHOT_SCALE))
	var bullet_scale := _volley_scale * (pow_share if three_way and not spread else 1.0)
	for lane: int in lanes:
		var angle := elevation + lane * SPREAD_DEGREES
		flights.append({
			"position": muzzle_at(_volley_shooter, direction, _volley_ammo),
			"velocity": _launch_velocity(angle, speed * multipliers[lane + 1], direction),
			"scale": bullet_scale,
			"ammo": _volley_ammo,
			"lane": lane,
			"round": _volley_round,
		})
	projectile = flights[0].position
	events.append({"type": "launch", "round": _volley_round, "angle": _volley_angle})
	_volley_round += 1


## Whether the shooter can still re-aim a round of this volley (SD-12 GM-14).
func next_round_pending() -> bool:
	return phase == Phase.FLIGHT and rounds_left > 0


## Seat number of the round that leaves the muzzle next, counted from 1.
func next_round_number() -> int:
	return _volley_round + 1


## Angle the next +1/+2 round will use.
func next_round_angle() -> float:
	return _volley_angle


## Re-aim the rounds still waiting in a +1/+2 volley (SD-12 GM-14). Power, facing, ammo and
## damage stay locked from the release, as in Gunny 4.1 where each timer tick reads the gun
## angle again but reuses the stored force. Returns whether the angle was accepted.
func aim_next_round(seat: int, angle: float) -> bool:
	if not next_round_pending() or seat != _volley_shooter:
		return false
	_volley_angle = clampf(angle, min_angle(), max_angle())
	return true


## SD-12 GM-17: shot elevation of a gun angle, as DDTank41 sends it. The gun angle is measured from the
## body, so the body tilt on a slope adds to it (`LocalPlayer.calcBombAngle`: `playerAngle − gunAngle`
## facing right, `playerAngle + gunAngle − 180` facing left, y down), and the client sends that world
## angle as an `int` (`GameInSocketOut.sendGameCMDShoot`), truncated toward zero. Returns the elevation
## above the horizontal in the facing direction, the convention `_launch_velocity` expects.
func shot_angle(index: int, gun_angle: float, direction: float) -> float:
	var tilt := rad_to_deg(ground_contact(index).get_rotation())
	if direction > 0.0:
		return -float(int(tilt - gun_angle))
	return float(int(tilt + gun_angle - 180.0)) + 180.0


## Launch force of the centre bullet in the same integer units as the reference.
static func launch_speed(power: float) -> float:
	return roundf(MAX_SPEED * clampf(power, 0.0, 1.0))


static func _launch_velocity(angle: float, speed: float, direction: float) -> Vector2:
	var radians := deg_to_rad(angle)
	return Vector2(int(direction * cos(radians) * speed), int(-sin(radians) * speed))


static func _flight_velocity(velocity: Vector2, acceleration: Vector2) -> Vector2:
	return velocity + (acceleration - velocity * AIR_DRAG) * FLIGHT_STEP


## Flat-ground range of a windless shot, for the power ↔ distance table and tests.
static func flat_range(angle: float, power: float) -> float:
	return _range_for_speed(angle, launch_speed(power))


static func _range_for_speed(angle: float, speed: float) -> float:
	var velocity := _launch_velocity(angle, speed, 1.0)
	var acceleration := Vector2(0.0, GRAVITY)
	var position := Vector2.ZERO
	while true:
		velocity = _flight_velocity(velocity, acceleration)
		var next := position + velocity * FLIGHT_STEP
		if next.y >= 0.0:
			return lerpf(position.x, next.x, -position.y / (next.y - position.y)) if position.y < 0.0 else 0.0
		position = next
	return 0.0


## Keep the Skyline three-way convergence rule with the drag-based flight model.
## Both side bullets keep the same share of the speed correction up to the shared cap.
static func spread_speed_scales(angle: float, speed: float) -> Vector3:
	var centre := _range_for_speed(angle, speed)
	if centre <= 0.0:
		return Vector3.ONE
	var flat := _spread_ratio(centre, angle - SPREAD_DEGREES, speed)
	var steep := _spread_ratio(centre, angle + SPREAD_DEGREES, speed)
	var need := maxf(absf(steep - 1.0), absf(flat - 1.0))
	var share := minf(1.0, SPREAD_SPEED_BUDGET / need) if need > 0.0 else 1.0
	return Vector3(1.0 + (flat - 1.0) * share, 1.0, 1.0 + (steep - 1.0) * share)


## Solve for the speed ratio that reaches the centre bullet's range in calm air.
static func _spread_ratio(target_range: float, side_angle: float, speed: float) -> float:
	var lower := 0.5
	var upper := 2.0
	for iteration in 11:
		var ratio := (lower + upper) * 0.5
		if _range_for_speed(side_angle, speed * ratio) < target_range:
			lower = ratio
		else:
			upper = ratio
	return (lower + upper) * 0.5


## Test the aim against the current battlefield without firing or drawing from either RNG.
func find_aim_solution(preferred_angle: float) -> Dictionary:
	if phase != Phase.AIM or ammo != Ammo.NORMAL or spread or pow_spread():
		return {}
	var angle_now := clampf(preferred_angle, min_angle(), max_angle())
	var angles: Array[float] = [angle_now]
	for degrees in range(ceili(min_angle()), floori(max_angle()) + 1):
		if not is_equal_approx(degrees, angle_now):
			angles.append(float(degrees))
	angles.sort_custom(func(a: float, b: float) -> bool:
		var difference := absf(a - angle_now) - absf(b - angle_now)
		return a < b if is_zero_approx(difference) else difference < 0.0)

	var terrain_buckets := _aim_terrain_buckets()
	var inverses := _fighter_inverses()
	var reach := _blast_radius(weapons[active], _blast_crater(weapons[active], false).x, false)
	var direction := facing[active]
	var acceleration := Vector2(wind * WIND_ACCELERATION, GRAVITY)
	var best := {}
	var best_score := 0.0
	for degrees in angles:
		var origin := muzzle()
		var elevation := shot_angle(active, degrees, direction)
		for percent in range(101):
			var launch := _launch_velocity(elevation, launch_speed(percent / 100.0), direction)
			var point := _aim_impact(origin, launch, acceleration, terrain_buckets, inverses)
			if not point.is_finite():
				continue
			var target_falloff := _body_falloff(inverses[1 - active] * point, reach)
			var self_falloff := 0.0 if practice else _body_falloff(inverses[active] * point, reach)
			if target_falloff > 0.0:
				var score := target_falloff * (1.0 - self_falloff * 0.5)
				if score > best_score:
					best_score = score
					best = {"angle": degrees, "power": percent, "point": point,
						"direct": _hitbox_falloff(inverses[1 - active] * point, FREEZE_RADIUS) == 1.0, "self_hit": self_falloff > 0.0}
				if best.direct and not best.self_hit:
					return best
	return best


func _aim_terrain_buckets() -> Array[Array]:
	var buckets: Array[Array] = []
	for index in ceili(WIDTH / AIM_BUCKET_WIDTH):
		buckets.append([])
	for shape: Rect2 in terrain:
		var left := clampi(floori(shape.position.x / AIM_BUCKET_WIDTH), 0, buckets.size() - 1)
		var right := clampi(floori(shape.end.x / AIM_BUCKET_WIDTH), 0, buckets.size() - 1)
		for index in range(left, right + 1):
			buckets[index].append(shape)
	return buckets


## Debug path of the centre bullet at this angle and power (0–1), for the admin preview (SD-14).
## Uses the same flight and collision as `find_aim_solution`, and leaves the match state and RNG untouched.
## Returns {"path": PackedVector2Array of field points, "impact": Vector2, INF when the shell leaves the field}.
func aim_path(angle_degrees: float, power: float) -> Dictionary:
	if phase != Phase.AIM:
		return {}
	var angle := clampf(angle_degrees, min_angle(), max_angle())
	var origin := muzzle()
	var launch := _launch_velocity(shot_angle(active, angle, facing[active]), launch_speed(power), facing[active])
	var points: Array[Vector2] = [origin]
	var impact := _aim_impact(origin, launch, Vector2(wind * WIND_ACCELERATION, GRAVITY),
		_aim_terrain_buckets(), _fighter_inverses(), points)
	if impact.is_finite():
		points.append(impact)
	return {"path": PackedVector2Array(points), "impact": impact}


## `trace`, when given, collects every flight step so a preview can draw the path.
func _aim_impact(position: Vector2, velocity: Vector2, acceleration: Vector2,
		terrain_buckets: Array[Array], inverses: Array[Transform2D], trace: Array[Vector2] = []) -> Vector2:
	var tracing := not trace.is_empty()
	while true:
		velocity = _flight_velocity(velocity, acceleration)
		var next_position := position + velocity * FLIGHT_STEP
		var from := Vector2(Vector2i(position))
		var next := Vector2(Vector2i(next_position))
		var left := clampi(floori(minf(from.x, next.x) / AIM_BUCKET_WIDTH), 0, terrain_buckets.size() - 1)
		var right := clampi(floori(maxf(from.x, next.x) / AIM_BUCKET_WIDTH), 0, terrain_buckets.size() - 1)
		var hit_distance := INF
		for index in range(left, right + 1):
			hit_distance = minf(hit_distance, _terrain_hit_distance(from, next, terrain_buckets[index]))
		hit_distance = minf(hit_distance, _fighter_hit_distance(from, next, inverses))
		if hit_distance <= 1.0:
			return from.lerp(next, hit_distance)
		if _outside_field(next):
			if tracing:
				trace.append(next_position)
			return Vector2.INF
		position = next_position
		if tracing:
			trace.append(position)
	return Vector2.INF


## Advance the launch clock one gameplay tick. Returns whether the 25 Hz flight step ran.
func advance_shot() -> bool:
	if phase != Phase.FLIGHT:
		return false
	_flight_step_progress += FLIGHT_STEPS_PER_SECOND
	if _flight_step_progress < TICKS_PER_SECOND:
		return false
	_flight_step_progress -= TICKS_PER_SECOND
	if rounds_left > 0 and _round_steps >= ROUND_INTERVAL_STEPS:
		rounds_left -= 1
		_round_steps = 0
		_launch_round()
	_round_steps += 1
	var acceleration := Vector2(wind * WIND_ACCELERATION, GRAVITY)
	var index := 0
	while index < flights.size():
		var flight := flights[index]
		var velocity := _flight_velocity(flight.velocity, acceleration)
		var next_position: Vector2 = flight.position + velocity * FLIGHT_STEP
		# Gunny keeps subpixel state for integration and samples integer points for collision.
		var from := Vector2(Vector2i(flight.position))
		var next := Vector2(Vector2i(next_position))
		flight.velocity = velocity
		var hit_distance := minf(_terrain_hit_distance(from, next, terrain),
			_fighter_hit_distance(from, next, _fighter_inverses()))
		_try_pick_balloon(from, next, hit_distance, flight.ammo)
		if hit_distance <= 1.0:
			flights.remove_at(index)
			_apply_blast(from.lerp(next, hit_distance), flight.scale, flight.ammo)
			if _someone_down():
				flights.clear()
				rounds_left = 0
				break
		elif _outside_field(next):
			flights.remove_at(index)
		else:
			flight.position = next_position
			_volley_path.append(next)
			index += 1
	if not flights.is_empty():
		projectile = flights[0].position
		return true
	if rounds_left > 0:
		return true
	_end_volley()
	return true


func _fighter_inverses() -> Array[Transform2D]:
	return [ground_contact(0).inverse(), ground_contact(1).inverse()]


func _terrain_hit_distance(from: Vector2, to: Vector2, shapes: Array) -> float:
	var minimum := from.min(to)
	var maximum := from.max(to)
	var hit_distance := INF
	for shape: Rect2 in shapes:
		if (shape.end.x < minimum.x or shape.position.x > maximum.x
				or shape.end.y < minimum.y or shape.position.y > maximum.y):
			continue
		hit_distance = minf(hit_distance, _segment_entry(from, to, shape))
	return hit_distance


func _fighter_hit_distance(from: Vector2, to: Vector2, inverses: Array[Transform2D]) -> float:
	var hit_distance := INF
	for inverse in inverses:
		hit_distance = minf(hit_distance, _segment_entry(inverse * from, inverse * to, HITBOX))
	return hit_distance


static func _outside_field(point: Vector2) -> bool:
	return point.x < 0.0 or point.x > WIDTH or point.y > Maps.HEIGHT


func _someone_down() -> bool:
	return not practice and (health[0] == 0 or health[1] == 0)


func _segment_entry(from: Vector2, to: Vector2, shape: Rect2) -> float:
	var motion := to - from
	var enter := 0.0
	var leave := 1.0
	for axis in range(2):
		if is_zero_approx(motion[axis]):
			if from[axis] < shape.position[axis] or from[axis] > shape.end[axis]:
				return INF
			continue
		var near := (shape.position[axis] - from[axis]) / motion[axis]
		var far := (shape.end[axis] - from[axis]) / motion[axis]
		enter = maxf(enter, minf(near, far))
		leave = minf(leave, maxf(near, far))
		if enter > leave:
			return INF
	return enter


## Damage share of a blast at `point` for seat `index` (SD-09): 1 on the body (a direct hit), else
## 1 − (1 − EDGE_DAMAGE_SHARE) × distance / radius out to `radius`, 0 beyond. Distance runs to the axis from the
## feet to the head, in the seat's tilted frame, so a ground blast reaches `radius` from the feet.
func _falloff(point: Vector2, index: int, radius: float) -> float:
	return _body_falloff(ground_contact(index).inverse() * point, radius)


static func _body_falloff(local: Vector2, radius: float) -> float:
	if radius > 0.0 and local.clamp(HITBOX.position, HITBOX.end).is_equal_approx(local):
		return 1.0
	var distance := local.distance_to(Vector2(0.0, clampf(local.y, -FIGHTER_SIZE.y, 0.0)))
	if radius <= 0.0 or distance >= radius:
		return 0.0
	return 1.0 - (1.0 - EDGE_DAMAGE_SHARE) * distance / radius


## Freeze reach: from the edge of the hitbox, 1 inside the body, falling to 0 at `radius`.
static func _hitbox_falloff(local: Vector2, radius := FREEZE_RADIUS) -> float:
	var closest := local.clamp(HITBOX.position, HITBOX.end)
	return maxf(0.0, 1.0 - local.distance_to(closest) / radius)


## Hole of this blast as Vector2(radius or half mouth, trapezoid depth; 0 for a round hole).
func _blast_crater(weapon: Dictionary, nuclear: bool) -> Vector2:
	if nuclear:
		return Vector2(NUCLEAR_CRATER, 0.0)
	var crater_scale := float(weapon.get("pow_crater", 1.0)) if rage_armed else 1.0
	if spread or pow_spread():
		crater_scale = 0.70
	return Vector2(float(weapon.get("crater", 0.0)), float(weapon.get("crater_depth", 0.0))) * crater_scale


## Damage radius of a blast that digs a hole of `crater` (SD-09).
func _blast_radius(weapon: Dictionary, crater: float, nuclear: bool) -> float:
	var radius := crater * DAMAGE_REACH_RATIO if crater > 0.0 else UNDUG_RADIUS
	if rage_armed and not nuclear:
		radius *= float(weapon.get("pow_radius", 1.0))
	return radius


func _apply_blast(point: Vector2, scale: float, kind: Ammo) -> void:
	impact = point
	has_impact = true
	if kind == Ammo.TELEPORT:
		_teleport_to(point)
		return
	if kind == Ammo.FREEZE:
		var target := 1 - active
		var froze := _hitbox_falloff(ground_contact(target).inverse() * point) > 0.0 and freeze_immune[target] == 0
		if froze:
			frozen[target] = FREEZE_TURNS
		events.append({"type": "freeze", "point": point, "target": target, "hit": froze})
		return
	var weapon := weapons[_volley_shooter]
	var nuclear := kind == Ammo.NUCLEAR
	var hole := _blast_crater(weapon, nuclear)
	var crater := hole.x
	var crater_depth := hole.y
	var radius := _blast_radius(weapon, crater, nuclear)
	var lost := PackedInt32Array([0, 0])
	var crit: Array[bool] = [false, false]
	for index in range(health.size()):
		if practice and index == active:
			continue
		var damage := float(weapon.get("damage", BASE_DAMAGE)) * scale * _falloff(point, index, radius)
		var multiplier := 1.0
		if index != active:
			damage *= float(weapon.get("attack_multiplier", 1.0))
			multiplier = damage_multiplier(weapon)
		var pierce: float = float(weapon.get("pierce", 0.0)) if rage_armed and index != active else 0.0
		# Armour piercing (rage armed) removes that share of the whole reduction; pierce 1.0 is 4.1's IgnoreArmor.
		var reduction := damage_reduction(float(weapons[index].get("guard", 0.0)), float(weapons[index].get("defence", 0.0)))
		damage *= 1.0 - reduction * (1.0 - pierce)
		# GM-9.5: every bullet that takes HP can land a critical hit with the shooter's luck, self-hits and practice included.
		var chance := float(weapon.get("crit", 0.0))
		if damage > 0.0 and chance > 0.0 and _crit_rng.randf() < chance:
			crit[index] = true
			multiplier *= float(weapon.get("crit_mult", CRIT_BASE_MULTIPLIER))
		# GM-9.2 (2026-12-16): items, Pow and the critical hit multiply with no cap, like DDTank41 Living.MakeDamage.
		damage *= multiplier
		if guarding[index]:
			damage *= GUARD_MULTIPLIER
		if practice and roundi(damage) > 0:
			_volley_hit = true
		var lost_hp := mini(health[index], roundi(damage))
		# Your own blast never kills you, like DDTank41 (Player.TakeDamage caps self-damage at blood − 1).
		if index == _volley_shooter and not practice:
			lost_hp = mini(lost_hp, maxi(health[index] - 1, 0))
		lost[index] = lost_hp
		_volley_damage += lost_hp
		health[index] -= lost_hp
		if index != _volley_shooter:
			damage_dealt[_volley_shooter] += lost_hp
		if not practice and index != active:
			rage[index] = mini(MAX_RAGE, rage[index] + floori(lost_hp / float(RAGE_HP_PER_POINT)))
		# Any damaging blast that reaches the body breaks the ice, even when it rounds to 0 HP (GM-5.2).
		if frozen[index] > 0 and _falloff(point, index, radius) > 0.0:
			frozen[index] = 0
			freeze_immune[index] = FREEZE_IMMUNE_TURNS
			events.append({"type": "thaw", "target": index})
	var terrain_hit := crater > 0.0 and _cut_platform(point, crater, crater_depth)
	events.append({"type": "blast", "point": point, "lost": lost, "crit": crit,
		"crater": crater, "crater_depth": crater_depth, "terrain_hit": terrain_hit, "nuclear": nuclear, "radius": radius})


func _cut_platform(point: Vector2, radius: float, depth := 0.0) -> bool:
	var updated: Array = []
	for shape: Rect2 in terrain:
		if shape in _indestructible or point.distance_to(point.clamp(shape.position, shape.end)) >= radius:
			updated.append(shape)
			continue
		var left := maxf(shape.position.x, floorf((point.x - radius) / 4.0) * 4.0)
		var right := minf(shape.end.x, ceilf((point.x + radius) / 4.0) * 4.0)
		if left > shape.position.x:
			updated.append(Rect2(shape.position, Vector2(left - shape.position.x, shape.size.y)))
		if right < shape.end.x:
			updated.append(Rect2(Vector2(right, shape.position.y), Vector2(shape.end.x - right, shape.size.y)))
		while left < right:
			var width := minf(4.0, right - left)
			var dx := left + width / 2.0 - point.x
			var cut_top := point.y
			var cut_base := point.y
			if depth > 0.0:
				cut_top = point.y - depth * TRAPEZOID_RISE
				var slope := radius * (1.0 - TRAPEZOID_FLOOR)
				cut_base = cut_top + depth * clampf((radius - absf(dx)) / slope, 0.0, 1.0)
			else:
				var height := sqrt(maxf(0.0, radius * radius - dx * dx)) * CRATER_DEPTH_RATIO
				cut_top = point.y - height
				cut_base = point.y + height
			var top := clampf(cut_top, shape.position.y, shape.end.y)
			var base := clampf(cut_base, shape.position.y, shape.end.y)
			if cut_base <= cut_top:
				updated.append(Rect2(Vector2(left, shape.position.y), Vector2(width, shape.size.y)))
			else:
				if top > shape.position.y:
					updated.append(Rect2(Vector2(left, shape.position.y), Vector2(width, top - shape.position.y)))
				if base < shape.end.y:
					updated.append(Rect2(Vector2(left, base), Vector2(width, shape.end.y - base)))
			left += width
	if updated == terrain:
		return false
	terrain = updated
	craters.append(Vector4(point.x, point.y, radius, depth))
	events.append({"type": "terrain_changed"})
	for index in 2:
		_settle(index)
	return true


## After a crater, put a seat on the next surface below its feet. Landing keeps HP; with nothing left
## below, the seat falls out of the map and its HP goes to 0 (SD-09, G14: falling always loses).
func _settle(index: int) -> void:
	if fallen[index]:
		return
	var from := feet[index]
	var ground := _ground_below(from.x, from.y)
	if is_finite(ground):
		if ground > from.y:
			feet[index].y = ground
			events.append({"type": "fall", "player": index, "from": from, "to": feet[index], "out": false})
		return
	var to := Vector2(from.x, Maps.HEIGHT + FALL_OUT_DEPTH)
	feet[index] = to
	fallen[index] = true
	var lost_hp := health[index]
	health[index] = 0
	if index != _volley_shooter:
		damage_dealt[_volley_shooter] += lost_hp
	frozen[index] = 0
	events.append({"type": "fall", "player": index, "from": from, "to": to, "out": true, "lost": lost_hp})


## Move the shooter to the first valid standing spot at the landing point,
## stepping back toward the shooter when the spot is inside a wall. The shooter may land on the opponent,
## like DDTank41 (SimpleBomb BombType.FLY sets the owner at the blast point).
func _teleport_to(point: Vector2) -> void:
	var half_width := FIGHTER_SIZE.x / 2.0
	var from := feet[active]
	var back := signf(from.x - point.x)
	if back == 0.0:
		back = -1.0 if active == 0 else 1.0
	var offset := 0.0
	while offset <= TELEPORT_SEARCH:
		var x := clampf(point.x + back * offset, half_width, WIDTH - half_width)
		offset += TELEPORT_SEARCH_STEP
		var min_y := point.y - 1.0
		var ground := _ground_below(x, min_y)
		if not is_finite(ground):
			continue
		var spot := Vector2(x, ground)
		if _body_blocked(spot):
			continue
		events.append({"type": "teleport", "from": from, "to": spot, "ok": true})
		feet[active] = spot
		return
	events.append({"type": "teleport", "from": from, "to": from, "ok": false})


func _end_volley() -> void:
	rage_armed = false
	_clear_loadout()
	if practice:
		if _volley_hit:
			hits += 1
		if health[1] == 0 and shots_to_break == 0:
			shots_to_break = shots
		stamina[active] = stamina_cap(active)
		phase = Phase.AIM
		return
	if health[0] == 0 or health[1] == 0:
		phase = Phase.FINISHED
		finish_reason = "fall" if true in fallen else "ko"
		# Both down in one volley (only a fall can take the shooter): the shooter wins, like DDTank41
		# (PVPGame.GameOver falls back to CurrentPlayer.Team when no one is left alive).
		if health[0] != health[1]:
			winner = 0 if health[0] > 0 else 1
		else:
			winner = _volley_shooter
		return
	_next_turn()


func _clear_loadout() -> void:
	extra_items.clear()
	bag_turn.clear()
	extra_shots = 0
	spread = false
	ammo = Ammo.NORMAL
	damage_items.clear()
	wind_flipped = false


## Practice: bring the target back to full HP, clear the counters and roll a new wind.
func reset_target() -> void:
	if not practice:
		return
	terrain = Maps.terrain(map_id)
	craters.clear()
	for index in 2:
		feet[index] = Maps.spawn(map_id, index)
	health[1] = max_hp[1]
	stamina[0] = stamina_cap(0)
	_clear_loadout()
	shots = 0
	hits = 0
	shots_to_break = 0
	has_impact = false
	_roll_wind()
	phase = Phase.AIM


## SD-12 GM-8b Đổi gió, like DDTank41 VaneSpell (`game.UpdateWind(0f - game.Wind)`): same strength, the other
## way, at once. The drift target flips too, so later turns keep drifting from the flipped wind. Draws no
## random number, so the wind sequence stays tied to the seed.
## Kích nộ fills the bar up to MAX_RAGE. Using it after Pow this turn refills the emptied bar, as in DDTank41.
func _boost_rage() -> void:
	var before := rage[active]
	rage[active] = mini(MAX_RAGE, before + RAGE_UP_POINTS)
	events.append({"type": "rage_boost", "player": active, "from": before, "to": rage[active]})


func _flip_wind() -> void:
	var before := wind
	wind = -wind
	_wind_target = -_wind_target
	wind_flipped = true
	events.append({"type": "wind_flip", "player": active, "from": before, "to": wind})


## Practice: roll a new wind between shots without touching the counters.
func reroll_wind() -> void:
	if practice and phase == Phase.AIM:
		_roll_wind()


## Practice: toggle skills. Changing the setting refills stamina and drops armed skills and items.
func set_skills_enabled(enabled: bool) -> void:
	if not practice or phase != Phase.AIM:
		return
	skills_enabled = enabled
	stamina[0] = stamina_cap(0)
	_clear_loadout()


func advance_aim_clock() -> bool:
	if practice or phase != Phase.AIM:
		return false
	aim_ticks -= 1
	return aim_ticks <= 0 and expire_aim()


## Lose the aim phase without a shot or the rage bonus for a voluntary pass.
func expire_aim() -> bool:
	if not can_pass_turn():
		return false
	_next_turn(true)
	return true


## Delay a seat gains for one turn: Gunny base from agility, plus attack / 10 and weighted stamina spent.
func turn_delay(index: int, spent_stamina: int) -> int:
	var agility := float(maxi(0, _agility[index]))
	var base := DELAY_BASE - DELAY_AGILITY_GAIN * agility / (agility + DELAY_AGILITY_GAIN)
	var attack := maxf(0.0, (float(weapons[index].get("attack_multiplier", 1.0)) - 1.0) * 1000.0)
	return roundi(base + attack / DELAY_ATTACK_DIVISOR + DELAY_STAMINA_WEIGHT * spent_stamina)


## Delay the active seat would gain by releasing the current loadout now.
func pending_delay() -> int:
	return turn_delay(active, item_spent())


## Stamina the active seat has put into items and skills this turn, leaving out walking.
func item_spent() -> int:
	return stamina_cap(active) - stamina[active] - walk_spent


## Seats expected to aim after the current one, assuming the active seat fires its loadout and
## everyone after plays a plain shot. Frozen turns are skipped as the rules would.
## spent_stamina < 0 uses the current loadout; 0 previews a plain shot.
func forecast(count := 2, spent_stamina := -1) -> Array[int]:
	var order: Array[int] = []
	if practice or phase == Phase.FINISHED:
		return order
	var delays := delay.duplicate()
	var ice := frozen.duplicate()
	delays[active] += pending_delay() if spent_stamina < 0 else turn_delay(active, spent_stamina)
	var previous := active
	var remaining := maxi(0, MAX_TURNS - turn)
	while order.size() < count and remaining > 0:
		var next := _lower_delay(delays, previous)
		remaining -= 1
		if ice[next] > 0:
			ice[next] -= 1
			delays[next] = maxi(delays[next] + turn_delay(next, 0), delays[1 - next])
		else:
			order.append(next)
			delays[next] += turn_delay(next, 0)
		previous = next
	return order


func can_pass_turn() -> bool:
	return not practice and phase == Phase.AIM


## Either seat may surrender while a duel is in progress, including during flight.
func surrender(player: int) -> bool:
	if practice or phase == Phase.FINISHED or player < 0 or player > 1:
		return false
	phase = Phase.FINISHED
	winner = 1 - player
	finish_reason = "surrender"
	flights.clear()
	return true


## Pass on purpose: refund selected items, keep an armed Guard, gain rage and add the base delay.
func pass_turn() -> bool:
	if not can_pass_turn():
		return false
	rage[active] = mini(MAX_RAGE, rage[active] + PASS_RAGE)
	events.append({"type": "pass_turn", "player": active, "turn": turn})
	_next_turn(true)
	return true


## timed_out covers both a missed deadline and a voluntary pass: nothing used is refunded (SD-07 D3).
func _next_turn(timed_out := false) -> void:
	last_aim_wind[active] = wind
	# Only the volley that ends this turn can float a balloon; a pass or a timeout deals nothing.
	var dealt := _volley_damage if not timed_out else 0
	_volley_damage = 0
	var spent := _volley_spent
	if timed_out:
		# SD-07 D3: items and Pow used before a pass or a timeout are lost, and their stamina still counts.
		spent = item_spent()
		_clear_loadout()
	delay[active] += turn_delay(active, spent)
	_volley_spent = 0
	if turn >= MAX_TURNS:
		_finish_turn_limit()
		return
	var shooter := active
	var previous := active
	var next := _lower_delay(delay, previous)
	_pass_turn(next)
	if next == shooter:
		events.append({"type": "extra_turn", "player": next})
	while frozen[next] > 0:
		frozen[next] -= 1
		events.append({"type": "skip_turn", "player": next, "turn": turn})
		if frozen[next] == 0:
			freeze_immune[next] = FREEZE_IMMUNE_TURNS
			events.append({"type": "thaw", "target": next})
		if turn >= MAX_TURNS:
			_finish_turn_limit()
			return
		# A skipped turn still costs delay and never lets the frozen seat leapfrog its opponent.
		delay[next] = maxi(delay[next] + turn_delay(next, 0), delay[1 - next])
		previous = next
		next = _lower_delay(delay, previous)
		_pass_turn(next)
	var floor_delay := mini(delay[0], delay[1])
	delay[0] -= floor_delay
	delay[1] -= floor_delay
	if freeze_immune[active] > 0:
		freeze_immune[active] -= 1
	guarding[active] = false
	stamina[active] = stamina_cap(active)
	phase = Phase.AIM
	_spawn_balloon(dealt)


func _finish_turn_limit() -> void:
	phase = Phase.FINISHED
	finish_reason = "turn_limit"
	var left: int = health[0] * max_hp[1]
	var right: int = health[1] * max_hp[0]
	winner = -1 if left == right else (0 if left > right else 1)


## Lower delay plays next; on a tie the seat picked last gives way.
func _lower_delay(delays: PackedInt32Array, previous: int) -> int:
	if delays[0] == delays[1]:
		return 1 - previous
	return 0 if delays[0] < delays[1] else 1


func _pass_turn(next: int) -> void:
	active = next
	walked = 0.0
	walk_spent = 0
	rage_armed = false
	shot_buffs.clear()
	_clear_loadout()
	turn += 1
	aim_ticks = AIM_TICKS
	_roll_wind()


func _roll_wind() -> void:
	if _wind_locked:
		wind = 0.0
		return
	if practice:
		wind = float(_rng.randi_range(WIND_TARGET_MIN, WIND_TARGET_MAX)) / WIND_TENTHS
		return
	var current := roundi(wind * WIND_TENTHS)
	var step := _rng.randi_range(0, WIND_TENTHS)
	if current > _wind_target:
		step = -step
	elif current == _wind_target:
		_wind_target = _rng.randi_range(WIND_TARGET_MIN, WIND_TARGET_MAX)
	wind = float(current + step) / WIND_TENTHS


## A bullet that flies through the balloon box before it stops gives the shooter a free item and flies on.
## Freeze and Teleport shells do not pick it (design doc: Đạn Bay và Băng không nhặt).
func _try_pick_balloon(from: Vector2, to: Vector2, stop: float, kind: Ammo) -> void:
	if not has_balloon() or kind == Ammo.FREEZE or kind == Ammo.TELEPORT:
		return
	var entry := _segment_entry(from, to, balloon_box())
	if entry > minf(stop, 1.0):
		return
	var item: int = BALLOON_REWARDS[_balloon_rng.randi_range(0, BALLOON_REWARDS.size() - 1)]
	free_item[_volley_shooter] = item
	events.append({"type": "balloon_pickup", "player": _volley_shooter, "item": item, "point": balloon})
	balloon = Vector2.INF


## Start of a turn: if the last volley dealt damage, 35% to float a balloon on a valid point of its path.
func _spawn_balloon(dealt: int) -> void:
	var path := _volley_path
	_volley_path = PackedVector2Array()
	if practice or not items_enabled or has_balloon() or dealt <= 0:
		return
	if _balloon_rng.randf() >= BALLOON_CHANCE:
		return
	var spots := PackedVector2Array()
	for point in path:
		if balloon_spot_ok(point):
			spots.append(point)
	if spots.is_empty():
		return
	balloon = spots[_balloon_rng.randi_range(0, spots.size() - 1)]
	events.append({"type": "balloon_spawn", "point": balloon})


## A balloon spot keeps its whole box on the field, 120 px from each fighter, 60 px above the ground
## under it and clear of solid terrain.
func balloon_spot_ok(point: Vector2) -> bool:
	var box := Rect2(point + BALLOON_BOX.position, BALLOON_BOX.size)
	if box.position.x < 0.0 or box.end.x > WIDTH or box.position.y < 0.0 or box.end.y > Maps.HEIGHT:
		return false
	for index in range(2):
		if fighter(index).get_center().distance_to(point) < BALLOON_FIGHTER_GAP:
			return false
	if _ground_below(point.x, point.y) - point.y < BALLOON_GROUND_GAP:
		return false
	for shape: Rect2 in terrain:
		if shape.intersects(box):
			return false
	return true
