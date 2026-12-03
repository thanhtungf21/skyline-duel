extends RefCounted

enum Phase { AIM, FLIGHT, FINISHED }
enum Skill { BOOST, GUARD }
## Battle items. PLUS_ONE / PLUS_TWO / TRIPLE change how many bullets a shot fires.
## FREEZE / TELEPORT replace the bullet and have limited charges per match.
enum Item { PLUS_ONE, PLUS_TWO, TRIPLE, FREEZE, TELEPORT }
enum Ammo { NORMAL, FREEZE, TELEPORT }

const Maps = preload("res://battle/duel_map.gd")

const STEP := 1.0 / 60.0
const WIDTH := Maps.WIDTH
const FIGHTER_SIZE := Vector2(28, 42)
const MUZZLE_OFFSET := Vector2(31, -17)
const BLAST_RADIUS := 82.0
## A direct hit takes 22% of a full health bar.
const MAX_HP := 1000
const BASE_DAMAGE := 220.0
const MIN_ANGLE := 15.0
const MAX_ANGLE := 80.0
const TELEPORT_MIN_ANGLE := 0.0
const TELEPORT_MAX_ANGLE := 90.0
## Stamina refills to the maximum at the start of every turn and is the budget for skills and items.
const MAX_STAMINA := 240
const SKILL_COSTS := [100, 85]
const ITEM_COSTS := [70, 130, 120, 150, 150]
const ITEM_CHARGES := {Item.FREEZE: 1, Item.TELEPORT: 1}
## Damage multiplier per bullet for +1, +2 and the three-way spread.
const EXTRA_SHOT_SCALE := [1.0, 0.9, 0.6]
const SPREAD_SCALE := 0.5
const SPREAD_DEGREES := 6.0
## Largest speed change (fraction of the centre speed) a three-way side bullet may take to land with the centre one.
const SPREAD_SPEED_BUDGET := 0.17
const BOOST_MULTIPLIER := 1.3
const GUARD_MULTIPLIER := 0.5
const FREEZE_TURNS := 2
const MAX_RAGE := 100
## One rage point for every 4 HP lost to the opponent: about two direct hits fill the bar.
const RAGE_HP_PER_POINT := 4
const RAGE_DAMAGE_MULTIPLIER := 1.2
const MOVE_PER_STEP := 1.5
const MOVE_PER_TURN := 180.0
const AIM_TICKS := 20 * 60
const TELEPORT_SEARCH := 120.0
const TELEPORT_SEARCH_STEP := 2.0
const OPENING_SEED_SALT := 0x5455524E
const CRIT_SEED_SALT := 0x43524954
const CRIT_MULTIPLIER := 1.4
const TEMPO_THRESHOLD := 12

var map_id: Maps.Id
var terrain: Array
var feet := PackedVector2Array()
var movement_left := MOVE_PER_TURN
var health := PackedInt32Array([MAX_HP, MAX_HP])
var stamina := PackedInt32Array([MAX_STAMINA, MAX_STAMINA])
var guarding := [false, false]
var boosted := false
var rage := PackedInt32Array([0, 0])
var rage_armed := false
## Loadout of the shot being aimed: extra sequential rounds (0-2), three-way spread and ammo type.
var extra_shots := 0
var spread := false
var ammo := Ammo.NORMAL
var frozen := PackedInt32Array([0, 0])
## Counts the frozen player's real turns after thawing; while above 0 a freeze shot has no effect.
var freeze_immune := PackedInt32Array([0, 0])
var item_charges := [{}, {}]
## Bullets in flight: {position, velocity, scale, ammo}.
var flights: Array[Dictionary] = []
var rounds_left := 0
var active := 0
var facing := Vector2(1.0, -1.0)
var winner := -1
var turn := 1
var aim_ticks := AIM_TICKS
var wind := 0.0
var phase := Phase.AIM
var projectile := Vector2.ZERO
var impact := Vector2.ZERO
var has_impact := false
var practice := false
var skills_enabled := true
var items_enabled: bool
var shots := 0
var hits := 0
var shots_to_break := 0
## Things that happened since the last take_events(): blast, freeze, thaw, teleport, skip_turn, launch.
var events: Array[Dictionary] = []
var _volley_angle := 0.0
var _volley_power := 0.0
var _volley_scale := 1.0
var _volley_ammo := Ammo.NORMAL
var _volley_round := 0
var _volley_hit := false
var _rng := RandomNumberGenerator.new()
var _crit_rng := RandomNumberGenerator.new()
var weapons: Array[Dictionary] = [{}, {}]
var _tempo := Vector2i.ZERO
var _volley_direction := 1.0
var _volley_shooter := 0


func _init(
	seed_value: int, selected_map := Maps.Id.ROOFTOP, practice_mode := false, allow_items := true,
	p1_agility := 0, p2_agility := 0, weapon_loadouts: Array[Dictionary] = []
) -> void:
	map_id = selected_map
	terrain = Maps.terrain(map_id)
	feet = PackedVector2Array([Maps.spawn(map_id, 0), Maps.spawn(map_id, 1)])
	practice = practice_mode
	skills_enabled = not practice_mode
	items_enabled = allow_items
	for index in range(2):
		item_charges[index] = ITEM_CHARGES.duplicate()
	if weapon_loadouts.size() == weapons.size():
		weapons = weapon_loadouts.duplicate(true)
	if not practice:
		active = _opening_player(seed_value, p1_agility + int(weapons[0].get("agi", 0)),
			p2_agility + int(weapons[1].get("agi", 0)))
	_rng.seed = seed_value
	_crit_rng.seed = seed_value ^ CRIT_SEED_SALT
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
	return Rect2(position - Vector2(FIGHTER_SIZE.x / 2.0, FIGHTER_SIZE.y), FIGHTER_SIZE)


func take_events() -> Array[Dictionary]:
	var taken := events
	events = []
	return taken


func move_active(direction: int) -> void:
	if practice or phase != Phase.AIM or direction == 0 or movement_left <= 0.0:
		return
	facing[active] = signf(direction)
	var position := feet[active]
	var half_width := FIGHTER_SIZE.x / 2.0
	var distance := minf(MOVE_PER_STEP, movement_left) * signi(direction)
	position.x = clampf(position.x + distance, half_width, WIDTH - half_width)
	if position.x == feet[active].x:
		return
	var body := _fighter_at(position)
	for shape: Rect2 in terrain:
		if body.intersects(shape):
			return
	var ground := _ground_below(position.x, position.y)
	if not is_finite(ground):
		return
	position.y = ground
	var opponent := fighter(1 - active)
	if body.merge(_fighter_at(position)).intersects(opponent):
		return
	movement_left = maxf(0.0, movement_left - absf(position.x - feet[active].x))
	feet[active] = position


## Highest supporting surface at or below min_y under a fighter centred on x, or INF.
func _ground_below(x: float, min_y: float) -> float:
	var half_width := FIGHTER_SIZE.x / 2.0
	var ground := INF
	for shape: Rect2 in terrain:
		if x - half_width < shape.end.x and x + half_width > shape.position.x and shape.position.y >= min_y:
			ground = minf(ground, shape.position.y)
	return ground


func muzzle() -> Vector2:
	var direction := facing[active]
	var bounds := fighter(active)
	return Vector2(bounds.get_center().x, bounds.end.y) + MUZZLE_OFFSET * Vector2(direction, 1.0)


func min_angle() -> float:
	return TELEPORT_MIN_ANGLE if ammo == Ammo.TELEPORT else float(weapons[active].get("angles", [MIN_ANGLE, MAX_ANGLE])[0])


func max_angle() -> float:
	return TELEPORT_MAX_ANGLE if ammo == Ammo.TELEPORT else float(weapons[active].get("angles", [MIN_ANGLE, MAX_ANGLE])[1])


func can_use_skill(skill: int) -> bool:
	if not skills_enabled or phase != Phase.AIM or skill < 0 or skill >= SKILL_COSTS.size():
		return false
	if practice and skill == Skill.GUARD:
		return false
	if stamina[active] < SKILL_COSTS[skill]:
		return false
	if skill == Skill.BOOST and (rage_armed or ammo != Ammo.NORMAL):
		return false
	return not (boosted if skill == Skill.BOOST else guarding[active])


func use_skill(skill: int) -> bool:
	if not can_use_skill(skill):
		return false
	stamina[active] -= SKILL_COSTS[skill]
	if skill == Skill.BOOST:
		boosted = true
	else:
		guarding[active] = true
	return true


func can_toggle_rage() -> bool:
	return not practice and phase == Phase.AIM and not boosted and ammo == Ammo.NORMAL and rage[active] == MAX_RAGE


func toggle_rage() -> bool:
	if not can_toggle_rage():
		return false
	rage_armed = not rage_armed
	return true


func item_selected(item: int) -> bool:
	match item:
		Item.PLUS_ONE:
			return extra_shots == 1
		Item.PLUS_TWO:
			return extra_shots == 2
		Item.TRIPLE:
			return spread
		Item.FREEZE:
			return ammo == Ammo.FREEZE
		Item.TELEPORT:
			return ammo == Ammo.TELEPORT
	return false


func charges_left(item: int) -> int:
	return item_charges[active].get(item, -1)


## Selecting an item spends its stamina at once; deselecting it while aiming refunds it.
## Picking +1 while +2 is selected (or Freeze while Teleport is) swaps them.
func can_toggle_item(item: int) -> bool:
	if not items_enabled or phase != Phase.AIM or item < 0 or item >= ITEM_COSTS.size():
		return false
	if item_selected(item):
		return true
	if practice and (not skills_enabled or item == Item.FREEZE or item == Item.TELEPORT):
		return false
	if charges_left(item) == 0:
		return false
	var refund := 0
	match item:
		Item.PLUS_ONE, Item.PLUS_TWO:
			if ammo != Ammo.NORMAL:
				return false
			if extra_shots > 0:
				refund = ITEM_COSTS[Item.PLUS_ONE if extra_shots == 1 else Item.PLUS_TWO]
		Item.TRIPLE:
			if ammo != Ammo.NORMAL:
				return false
		Item.FREEZE, Item.TELEPORT:
			if extra_shots > 0 or spread or boosted or rage_armed:
				return false
			if ammo != Ammo.NORMAL:
				refund = ITEM_COSTS[Item.FREEZE if ammo == Ammo.FREEZE else Item.TELEPORT]
	return stamina[active] + refund >= ITEM_COSTS[item]


func toggle_item(item: int) -> bool:
	if not can_toggle_item(item):
		return false
	if item_selected(item):
		stamina[active] += ITEM_COSTS[item]
		match item:
			Item.PLUS_ONE, Item.PLUS_TWO:
				extra_shots = 0
			Item.TRIPLE:
				spread = false
			_:
				ammo = Ammo.NORMAL
		return true
	match item:
		Item.PLUS_ONE, Item.PLUS_TWO:
			if extra_shots > 0:
				stamina[active] += ITEM_COSTS[Item.PLUS_ONE if extra_shots == 1 else Item.PLUS_TWO]
			extra_shots = 1 if item == Item.PLUS_ONE else 2
		Item.TRIPLE:
			spread = true
		Item.FREEZE, Item.TELEPORT:
			if ammo != Ammo.NORMAL:
				stamina[active] += ITEM_COSTS[Item.FREEZE if ammo == Ammo.FREEZE else Item.TELEPORT]
			ammo = Ammo.FREEZE if item == Item.FREEZE else Ammo.TELEPORT
	stamina[active] -= ITEM_COSTS[item]
	return true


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
	_volley_ammo = ammo
	_volley_scale = EXTRA_SHOT_SCALE[extra_shots] * (SPREAD_SCALE if spread else 1.0)
	_volley_round = 0
	rounds_left = extra_shots
	if ammo != Ammo.NORMAL:
		var item := Item.FREEZE if ammo == Ammo.FREEZE else Item.TELEPORT
		item_charges[active][item] -= 1
	if practice:
		shots += 1
	if rage_armed:
		rage[active] = 0
	phase = Phase.FLIGHT
	_launch_round()


func _launch_round() -> void:
	var direction := _volley_direction
	var speed := lerpf(170.0, 760.0, _volley_power)
	var three_way := pow_spread()
	var offsets := [-SPREAD_DEGREES, 0.0, SPREAD_DEGREES] if spread or three_way else [0.0]
	var bullet_scale := _volley_scale * (0.52 if three_way and not spread else 1.0)
	for offset: float in offsets:
		var radians := deg_to_rad(_volley_angle + offset)
		flights.append({
			"position": feet[_volley_shooter] + MUZZLE_OFFSET * Vector2(direction, 1.0),
			"velocity": Vector2(direction * cos(radians), -sin(radians)) * speed * spread_speed_scale(_volley_angle, offset),
			"scale": bullet_scale,
			"ammo": _volley_ammo,
			"lane": int(signf(offset)),
		})
	projectile = flights[0].position
	events.append({"type": "launch", "round": _volley_round})
	_volley_round += 1


## Speed multiplier for a side bullet of x3 or Pow three-way. Every bullet flies as a free projectile; the
## side bullets keep their ±SPREAD_DEGREES offset and change speed so that, on flat ground and without wind,
## they land where the centre bullet lands (range ∝ v²·sin 2θ). Each side bullet may move at most
## SPREAD_SPEED_BUDGET away from the centre speed. When the fan needs more than that, both side bullets keep
## the same share of their correction, so the fan only partly converges. The need is symmetric around 45°,
## which gives full convergence from about 20° to 70° and a fan that opens wider towards 15° and 80°.
static func spread_speed_scale(angle: float, offset: float) -> float:
	if is_zero_approx(offset):
		return 1.0
	var centre := sin(deg_to_rad(2.0 * angle))
	var steep := _spread_ratio(centre, angle + absf(offset))
	var flat := _spread_ratio(centre, angle - absf(offset))
	var need := maxf(absf(steep - 1.0), absf(flat - 1.0))
	var share := minf(1.0, SPREAD_SPEED_BUDGET / need) if need > 0.0 else 1.0
	var ratio := steep if offset > 0.0 else flat
	return 1.0 + (ratio - 1.0) * share


## Speed ratio that gives a bullet at side_angle the flat-ground range of the centre bullet.
static func _spread_ratio(centre_sin: float, side_angle: float) -> float:
	var side := sin(deg_to_rad(2.0 * side_angle))
	if side <= 0.0 or centre_sin <= 0.0:
		return 1.0 + 2.0 * SPREAD_SPEED_BUDGET
	return sqrt(centre_sin / side)


func advance_shot() -> void:
	if phase != Phase.FLIGHT:
		return
	var index := 0
	while index < flights.size():
		var flight := flights[index]
		var velocity: Vector2 = flight.velocity + Vector2(wind, 560.0) * STEP
		var from: Vector2 = flight.position
		var next := from + velocity * STEP
		flight.velocity = velocity
		var hit_distance := INF
		for shape: Rect2 in terrain:
			hit_distance = minf(hit_distance, _segment_entry(from, next, shape))
		for fighter_index in range(2):
			hit_distance = minf(hit_distance, _segment_entry(from, next, fighter(fighter_index)))
		if hit_distance <= 1.0:
			flights.remove_at(index)
			_apply_blast(from.lerp(next, hit_distance), flight.scale, flight.ammo)
			if _someone_down():
				flights.clear()
				rounds_left = 0
				break
		elif next.x < 0.0 or next.x > WIDTH or next.y > Maps.HEIGHT:
			flights.remove_at(index)
		else:
			flight.position = next
			index += 1
	if not flights.is_empty():
		projectile = flights[0].position
		return
	if rounds_left > 0:
		rounds_left -= 1
		_launch_round()
		return
	_end_volley()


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


func _falloff(point: Vector2, index: int) -> float:
	var bounds := fighter(index)
	var closest := point.clamp(bounds.position, bounds.end)
	return maxf(0.0, 1.0 - point.distance_to(closest) / BLAST_RADIUS)


func _apply_blast(point: Vector2, scale: float, kind: Ammo) -> void:
	impact = point
	has_impact = true
	if kind == Ammo.TELEPORT:
		_teleport_to(point)
		return
	if kind == Ammo.FREEZE:
		var target := 1 - active
		var froze := _falloff(point, target) > 0.0 and freeze_immune[target] == 0
		if froze:
			frozen[target] = FREEZE_TURNS
		events.append({"type": "freeze", "point": point, "target": target, "hit": froze})
		return
	var weapon := weapons[_volley_shooter]
	var lost := PackedInt32Array([0, 0])
	var critical := false
	for index in range(health.size()):
		if practice and index == active:
			continue
		var damage := float(weapon.get("damage", BASE_DAMAGE)) * scale * _falloff(point, index)
		if index != active:
			damage *= float(weapon.get("attack_multiplier", 1.0))
			if boosted:
				damage *= BOOST_MULTIPLIER
			if rage_armed:
				damage *= float(weapon.get("pow", RAGE_DAMAGE_MULTIPLIER))
		var pierce: float = float(weapon.get("pierce", 0.0)) if rage_armed and index != active else 0.0
		damage *= 1.0 - float(weapons[index].get("armor", 0.0)) * (1.0 - pierce)
		if index != active and damage > 0.0 and _crit_rng.randf() < float(weapon.get("crit", 0.0)):
			critical = true
			damage *= CRIT_MULTIPLIER
		if guarding[index]:
			damage *= GUARD_MULTIPLIER
		if practice and roundi(damage) > 0:
			_volley_hit = true
		var lost_hp := mini(health[index], roundi(damage))
		lost[index] = lost_hp
		health[index] -= lost_hp
		if not practice and index != active:
			rage[index] = mini(MAX_RAGE, rage[index] + floori(lost_hp / float(RAGE_HP_PER_POINT)))
		if lost_hp > 0 and frozen[index] > 0:
			frozen[index] = 0
			freeze_immune[index] = 2
			events.append({"type": "thaw", "target": index})
	var crater := float(weapon.get("crater", 0.0)) * (0.70 if spread or pow_spread() else 1.0)
	var terrain_hit := crater > 0.0 and _cut_platform(point, crater)
	events.append({"type": "blast", "point": point, "lost": lost, "critical": critical,
		"crater": crater, "terrain_hit": terrain_hit})


func _cut_platform(point: Vector2, radius: float) -> bool:
	var updated: Array = []
	var floor_shape := Maps.floor_bounds(map_id)
	for shape: Rect2 in terrain:
		if shape == floor_shape or point.distance_to(point.clamp(shape.position, shape.end)) >= radius:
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
			var height := sqrt(maxf(0.0, radius * radius - dx * dx))
			var top := clampf(point.y - height, shape.position.y, shape.end.y)
			var base := clampf(point.y + height, shape.position.y, shape.end.y)
			if height == 0.0:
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
	events.append({"type": "terrain_changed"})
	for index in 2:
		var ground := _ground_below(feet[index].x, feet[index].y)
		if is_finite(ground):
			feet[index].y = ground
	return true


## Move the shooter to the first valid standing spot at the landing point,
## stepping back toward the shooter when the spot is inside a wall or the opponent.
func _teleport_to(point: Vector2) -> void:
	var half_width := FIGHTER_SIZE.x / 2.0
	var back := signf(feet[active].x - point.x)
	if back == 0.0:
		back = -1.0 if active == 0 else 1.0
	var opponent := fighter(1 - active)
	var offset := 0.0
	while offset <= TELEPORT_SEARCH:
		var x := clampf(point.x + back * offset, half_width, WIDTH - half_width)
		offset += TELEPORT_SEARCH_STEP
		var ground := _ground_below(x, point.y - 1.0)
		if not is_finite(ground):
			continue
		var spot := Vector2(x, ground)
		var body := _fighter_at(spot)
		if body.intersects(opponent):
			continue
		var blocked := false
		for shape: Rect2 in terrain:
			if body.intersects(shape):
				blocked = true
				break
		if blocked:
			continue
		events.append({"type": "teleport", "from": feet[active], "to": spot})
		feet[active] = spot
		return
	events.append({"type": "teleport", "from": feet[active], "to": feet[active]})


func _end_volley() -> void:
	boosted = false
	rage_armed = false
	_clear_loadout()
	if practice:
		if _volley_hit:
			hits += 1
		if health[1] == 0 and shots_to_break == 0:
			shots_to_break = shots
		stamina[active] = MAX_STAMINA
		phase = Phase.AIM
		return
	if health[0] == 0 or health[1] == 0:
		phase = Phase.FINISHED
		if health[0] != health[1]:
			winner = 0 if health[0] > 0 else 1
		return
	_next_turn()


func _clear_loadout() -> void:
	extra_shots = 0
	spread = false
	ammo = Ammo.NORMAL


## Practice: bring the target back to full HP, clear the counters and roll a new wind.
func reset_target() -> void:
	if not practice:
		return
	terrain = Maps.terrain(map_id)
	for index in 2:
		feet[index] = Maps.spawn(map_id, index)
	health[1] = MAX_HP
	stamina[0] = MAX_STAMINA
	boosted = false
	_clear_loadout()
	shots = 0
	hits = 0
	shots_to_break = 0
	has_impact = false
	_roll_wind()
	phase = Phase.AIM


## Practice: roll a new wind between shots without touching the counters.
func reroll_wind() -> void:
	if practice and phase == Phase.AIM:
		_roll_wind()


## Practice: toggle skills. Changing the setting refills stamina and drops armed skills and items.
func set_skills_enabled(enabled: bool) -> void:
	if not practice or phase != Phase.AIM:
		return
	skills_enabled = enabled
	stamina[0] = MAX_STAMINA
	boosted = false
	_clear_loadout()


func advance_aim_clock() -> bool:
	if practice or phase != Phase.AIM:
		return false
	aim_ticks -= 1
	if aim_ticks > 0:
		return false
	_next_turn(true)
	return true


func _next_turn(timed_out := false) -> void:
	var difference := 0 if timed_out else int(weapons[active].get("tempo", 0)) - int(weapons[1 - active].get("tempo", 0))
	_tempo[active] = mini(TEMPO_THRESHOLD, _tempo[active] + maxi(difference, 0))
	var keep_turn := not timed_out and _tempo[active] >= TEMPO_THRESHOLD and frozen[1 - active] == 0
	if keep_turn:
		_tempo[active] -= TEMPO_THRESHOLD
	if keep_turn:
		events.append({"type": "extra_turn", "player": active})
	_pass_turn(keep_turn)
	while frozen[active] > 0:
		frozen[active] -= 1
		events.append({"type": "skip_turn", "player": active, "turn": turn})
		if frozen[active] == 0:
			freeze_immune[active] = 2
			events.append({"type": "thaw", "target": active})
		_pass_turn()
	if freeze_immune[active] > 0:
		freeze_immune[active] -= 1
	guarding[active] = false
	stamina[active] = MAX_STAMINA
	phase = Phase.AIM


func _pass_turn(keep_turn := false) -> void:
	if not keep_turn:
		active = 1 - active
	movement_left = MOVE_PER_TURN
	boosted = false
	rage_armed = false
	_clear_loadout()
	turn += 1
	aim_ticks = AIM_TICKS
	_roll_wind()


func _roll_wind() -> void:
	wind = _rng.randi_range(-3, 3) * 15.0
