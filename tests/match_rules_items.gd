extends SceneTree

## Rule tests for SD-07 battle items: stamina budget, combinations, +1 / +2 / x3 volleys,
## Teleport and Freeze. Run with:
## godot --headless --path . --script res://tests/match_rules_items.gd

const Maps = preload("res://battle/duel_map.gd")
const Rules = preload("res://battle/match_rules.gd")
const Item = Rules.Item
const Catalog = preload("res://equipment/catalog.gd")
const Economy = preload("res://equipment/economy.gd")
const P1_OPENING_SEED := 2
const P2_OPENING_SEED := 1
## Flat floor under the temple plateau spawns (y 470), for shot-shape tests that need no terrain features.
const TEST_FLOOR := Rect2(0, 470.0, Maps.WIDTH, Maps.HEIGHT - 470.0)
## Parabola arch in 4 px columns (the shape of the archived Cầu Vồng). The image maps spawn on flat plateaus, so the
## slope code (tilted hitbox, climbing, Bay landing, sloped muzzle) runs on this synthetic terrain.
const ARCH_APEX_Y := 405.0
const ARCH_EDGE_Y := 525.0
const ARCH_FLOOR_Y := 630.0
const ARCH_SPAWN_X := 225.0
## On the temple with no wind, 45° at 48% hits the opponent; 20° at 75% hits the tower.
const HIT := [45.0, 0.48]
const TOWER := [20.0, 0.75]
## Full power at 45° flies past the opponent and out of the field.
const MISS := [45.0, 1.0]
## Flight steps `_steps_to_next_launch` reports for a +1/+2 round on the 1.0 s clock. `fire()` launches
## the first round before any step, so the second round leaves on step 26; later rounds 25 steps apart.
const FIRST_ROUND_GAP := Rules.ROUND_INTERVAL_STEPS + 1
const ROUND_GAP := Rules.ROUND_INTERVAL_STEPS

var failed := false


func _initialize() -> void:
	_check_opening_turn()
	_check_wind()
	_check_aim_clock()
	_check_turn_limit()
	_check_budget()
	_check_combinations()
	_check_damage_ladder()
	_check_volleys()
	_check_spread_convergence()
	_check_volley_end()
	_check_round_aim()
	_check_teleport()
	_check_purchased_ammo()
	_check_wind_flip()
	_check_bag_rejects()
	_check_rage_up()
	_check_freeze()
	_check_practice()
	_check_basic_weapons()
	_check_delay()
	_check_rage()
	_check_walking_stamina()
	_check_ground_contact()
	_check_sloped_launch_point()
	_check_slope_shot_angle()
	_check_launch_clears_own_hitbox()
	_check_seat_hp()
	_check_crit()
	_check_power_formula()
	_check_admin_aim()
	_check_terrain_falls()
	_check_walk_through()
	_check_walk_over_holes()
	_check_nuclear()
	_check_shot_buffs()
	_check_reward_balloon()
	if not failed:
		print("PASS: power formula, opening turn, wind, item budget, combinations, +1/+2/x3 volleys, x3 convergence, per-round aim, early finish, teleport, freeze, practice items, delay, rage, walking stamina, ground contact, seat HP, critical hits, terrain falls, nuclear, shot buffs, reward balloon, wind flip, bag rejects, rage up")
	quit(int(failed))


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)


func _check_turn_limit() -> void:
	var draw := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	draw.turn = 30
	draw.pass_turn()
	_check(draw.phase == Rules.Phase.FINISHED and draw.winner == -1 and draw.finish_reason == "turn_limit", "30 turns without damage draw")
	var unequal := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	unequal.max_hp = PackedInt32Array([1000, 2000])
	unequal.health = PackedInt32Array([500, 1200])
	unequal.turn = 30
	unequal.expire_aim()
	_check(unequal.winner == 1 and unequal.turn == 30, "Compare remaining HP percentages at turn limit")
	var equal := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	equal.health = PackedInt32Array([900, 900])
	equal.turn = 30
	equal.pass_turn()
	_check(equal.winner == -1, "Equal remaining HP percentages draw after damage")
	var frozen := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	frozen.turn = 29
	frozen.frozen[1 - frozen.active] = 1
	frozen.pass_turn()
	_check(frozen.phase == Rules.Phase.FINISHED and frozen.turn == 30, "Frozen turn 30 ends the match")
	var volley := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	volley.turn = 30
	volley.wind = 0.0
	volley.fire(MISS[0], MISS[1])
	_check(volley.phase == Rules.Phase.FLIGHT, "Turn 30 resolves its projectile before deciding")
	for step in 2000:
		if volley.phase != Rules.Phase.FLIGHT:
			break
		volley.advance_shot()
	_check(volley.phase == Rules.Phase.FINISHED and volley.winner == -1, "Turn 30 missed shot draws after flight")
	var ko := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	ko.turn = 30
	ko.health[1] = 0
	ko._end_volley()
	_check(ko.winner == 0 and ko.finish_reason == "ko", "Knockout takes priority on turn 30")
	var surrender := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	surrender.fire(MISS[0], MISS[1])
	_check(surrender.surrender(0) and surrender.winner == 1 and surrender.flights.is_empty()
		and surrender.finish_reason == "surrender", "Surrender during flight cancels the volley")
	_check(not surrender.surrender(1), "A finished match cannot surrender again")


func _check_power_formula() -> void:
	_check(Rules.launch_speed(0.0) == 0.0 and Rules.launch_speed(0.5) == 1000.0
		and Rules.launch_speed(1.0) == 2000.0, "Launch force covers Gunny's 0–2000 scale")
	_check(Maps.WIDTH == Maps.VIEW_SIZE.x * Maps.ART_SCALE and Maps.HEIGHT == Maps.VIEW_SIZE.y * Maps.ART_SCALE,
		"The field is the view times the art scale")
	var state := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	state.wind = 0.0
	state.fire(45.0, 0.0)
	_check(state.flights[0].velocity.is_zero_approx(), "A 0% release has no launch speed")
	# DDTank41 7fcb552, map 1021 and ball 6. Range is interpolated at muzzle height.
	for sample in [[25.0, 0.5, 0.0, 901.03], [45.0, 0.5, -1.0, 1050.56], [45.0, 0.5, 0.0, 1087.86],
			[45.0, 0.5, 1.0, 1125.16], [65.0, 0.44, -3.2, 479.29], [75.0, 0.5, 1.0, 567.84]]:
		var expected: float = sample[3]
		for seat in 2:
			var measured := _range_at_muzzle_height(sample[0], sample[1], sample[2], seat)
			_check(absf(measured - expected) < 1.0, "Gunny reference range %s, seat %d: got %.2f" % [str(sample), seat, measured])
		if sample[2] == 0.0:
			_check(absf(Rules.flat_range(sample[0], sample[1]) - expected) < 1.0, "The calm-air range table uses actual ballistics")


func _range_at_muzzle_height(angle: float, power: float, relative_wind: float, seat: int) -> float:
	var state := _duel()
	var direction := state.facing[seat]
	state.active = seat
	state.wind = relative_wind * direction
	state.terrain = []
	state.feet = PackedVector2Array([Vector2(100, 500), Vector2(1340, 500)])
	state.fire(angle, power)
	var origin := state.projectile
	var previous := origin
	var step_count := 0
	for tick in 300:
		if state.advance_shot():
			step_count += 1
		if tick == 59:
			_check(step_count == 25, "A second of gameplay integrates exactly 25 flight steps")
		var point := state.projectile
		if previous.y < origin.y and point.y >= origin.y:
			var weight := inverse_lerp(previous.y, point.y, origin.y)
			return (lerpf(previous.x, point.x, weight) - origin.x) * direction
		previous = point
	return INF


func _arch_column_top(x: float) -> float:
	var left := floorf(clampf(x, 0.0, Maps.WIDTH - 0.001) / 4.0) * 4.0
	var t := (left + 2.0 - Maps.WIDTH / 2.0) / (Maps.WIDTH / 2.0)
	return roundf(ARCH_APEX_Y + (ARCH_EDGE_Y - ARCH_APEX_Y) * t * t)


## Standing height for a foot of the given half width centred on x: the highest column under it.
func _arch_ground(x: float, half_width: float) -> float:
	var ground := INF
	var column := floorf((x - half_width) / 4.0) * 4.0
	while column < x + half_width:
		ground = minf(ground, _arch_column_top(column + 2.0))
		column += 4.0
	return ground


func _arch_terrain() -> Array:
	var shapes := [Rect2(0, ARCH_FLOOR_Y, Maps.WIDTH, Maps.HEIGHT - ARCH_FLOOR_Y)]
	var x := 0.0
	while x < Maps.WIDTH:
		var top := _arch_column_top(x + 2.0)
		shapes.append(Rect2(x, top, 4.0, ARCH_FLOOR_Y - top))
		x += 4.0
	return shapes


## A duel whose seats stand on the arch slopes.
func _arch_duel(seed_value: int, practice := false, loadouts: Array[Dictionary] = []) -> Rules:
	var state := Rules.new(seed_value, Maps.DEFAULT_MAP, practice, true, 0, 0, loadouts)
	state.terrain = _arch_terrain()
	state.feet = PackedVector2Array([Vector2(ARCH_SPAWN_X, _arch_ground(ARCH_SPAWN_X, Rules.FOOT_HALF_WIDTH)),
		Vector2(Maps.WIDTH - ARCH_SPAWN_X, _arch_ground(Maps.WIDTH - ARCH_SPAWN_X, Rules.FOOT_HALF_WIDTH))])
	return state



func _duel() -> Rules:
	var state := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	state.wind = 0.0
	for config in state.weapons:
		config.crit = 0.0
	return state


func _check_aim_clock() -> void:
	var state := _duel()
	var opener := state.active
	state.use_item(Item.PLUS_ONE)
	state.aim_ticks = 2
	_check(not state.advance_aim_clock() and state.active == opener, "Aim countdown keeps control until the deadline")
	_check(state.advance_aim_clock() and state.active != opener and state.turn == 2,
		"Aim timeout passes the turn without firing")
	_check(state.aim_ticks == Rules.AIM_TICKS and not state.item_used(Item.PLUS_ONE),
		"The next shooter gets a full clock without the previous shot's assistance")
	state.fire(45.0, 0.45)
	state.aim_ticks = 1
	_check(not state.advance_aim_clock() and state.aim_ticks == 1, "A projectile in flight cannot time out")


func _resolve(state: Rules, shot: Array) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	state.wind = 0.0
	state.fire(shot[0], shot[1])
	for step in range(1200):
		events.append_array(state.take_events())
		if state.phase != Rules.Phase.FLIGHT:
			events.append_array(state.take_events())
			return events
		state.advance_shot()
	_check(false, "Volley should resolve within 1200 simulation steps")
	return events


func _count(events: Array[Dictionary], type: String) -> int:
	return events.filter(func(event: Dictionary) -> bool: return event.type == type).size()


func _check_opening_turn() -> void:
	var seeds := [P1_OPENING_SEED, P2_OPENING_SEED]
	for seat in range(seeds.size()):
		var seed_value: int = seeds[seat]
		var duel := Rules.new(seed_value, Maps.DEFAULT_MAP)
		var same_seed := Rules.new(seed_value, Maps.DEFAULT_MAP)
		var p1_faster := Rules.new(seed_value, Maps.DEFAULT_MAP, false, true, 180, 0)
		var p2_faster := Rules.new(seed_value, Maps.DEFAULT_MAP, false, true, 0, 180)
		var drill := Rules.new(seed_value, Maps.DEFAULT_MAP, true)
		_check(duel.active == seat and same_seed.active == seat and duel.turn == 1,
			"Each seat can open a tied duel, reproducibly from its seed")
		_check(p1_faster.active == 0 and p2_faster.active == 1 and drill.active == 0,
			"Higher agility wins initiative in a duel and practice starts with the trainee")
		_check(duel.wind == same_seed.wind and p1_faster.wind == duel.wind and p2_faster.wind == duel.wind,
			"Neither the opening draw nor agility changes the wind sequence")
		_resolve(duel, HIT)
		_check(duel.health[1 - seat] == Rules.MAX_HP - roundi(Rules.BASE_DAMAGE) and duel.active == 1 - seat,
			"A direct opening shot does full damage from either seat and then passes the turn")


func _check_wind() -> void:
	var state := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	var same_seed := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	var rookie := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, [], PackedInt32Array([10, 9]))
	var ranked := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, [], PackedInt32Array([10, 10]))
	var saw_fraction := false
	var saw_left := false
	var saw_right := false
	for turn_index in 80:
		_check(state.wind == same_seed.wind and state.wind == ranked.wind, "Wind follows the match seed")
		_check(rookie.wind == 0.0, "A seat at level 9 keeps the duel calm")
		_check(is_equal_approx(state.wind * 10.0, roundf(state.wind * 10.0)), "Wind uses decimal tenths")
		saw_fraction = saw_fraction or not is_equal_approx(state.wind, roundf(state.wind))
		saw_left = saw_left or state.wind < 0.0
		saw_right = saw_right or state.wind > 0.0
		var previous := state.wind
		for duel: Rules in [state, same_seed, rookie, ranked]:
			duel.pass_turn()
		_check(absf(state.wind - previous) <= 1.00001, "Adjacent turns change by at most one unit of wind")
	_check(saw_fraction and saw_left and saw_right, "Seeded wind varies through fractional values in both directions")

	var base := _duel()
	var right := _duel()
	var left := _duel()
	right.wind = 1.2
	left.wind = -1.2
	for duel: Rules in [base, right, left]:
		duel.fire(65.0, 0.65)
		for step in 60:
			duel.advance_shot()
	var drift := right.projectile.x - base.projectile.x
	_check(drift > 14.0 and drift < 14.1, "One second of fractional wind adds the expected drift with drag")
	_check(absf(base.projectile.x - left.projectile.x - drift) < 0.01, "Opposite wind mirrors the drift")
	_check(is_equal_approx(left.projectile.y, right.projectile.y), "Wind acts horizontally")


func _check_admin_aim() -> void:
	var duel := _duel()
	var calm := duel.find_aim_solution(45.0)
	# 48% from the fixed launch point of a weapon without its own pose.
	_check(calm.get("angle") == 45.0 and calm.get("power") == 48 and calm.get("direct", false),
		"Admin aim keeps the preferred angle when it has a direct hit")
	var trace := duel.aim_path(45.0, 0.48)
	var path: PackedVector2Array = trace.get("path", PackedVector2Array())
	_check(path.size() > 2 and path[0] == duel.muzzle() and path[path.size() - 1] == trace.impact
		and trace.impact.distance_to(calm.point) < 0.01 and duel.flights.is_empty() and duel.phase == Rules.Phase.AIM,
		"The admin path starts at the muzzle and ends at the solver's impact without firing")

	duel.active = 1
	duel.wind = -3.4
	var stamina_before := duel.stamina.duplicate()
	var winds_before := duel._rng.state
	var criticals_before := duel._crit_rng.state
	var around_tower := duel.find_aim_solution(10.0)
	_check(not around_tower.is_empty() and around_tower.angle > 10.0 and around_tower.direct,
		"Admin aim finds a higher angle past the gate from the other side in wind")
	_check(duel.turn == 1 and duel.active == 1 and duel.wind == -3.4 and duel.flights.is_empty()
		and duel.health[0] == Rules.MAX_HP and duel.events.is_empty() and duel.stamina == stamina_before
		and duel._rng.state == winds_before and duel._crit_rng.state == criticals_before,
		"Calculating a shot keeps the turn, wind, health, stamina, events and RNG intact")
	if not around_tower.is_empty():
		var points := _blast_points(duel, [around_tower.angle, float(around_tower.power) / 100.0], duel.wind)
		_check(points.size() == 1 and points[0].is_equal_approx(around_tower.point)
			and duel.health[0] < Rules.MAX_HP, "The real shot lands at the predicted point")

	var rainbow := _arch_duel(P1_OPENING_SEED, true)
	rainbow.wind = 2.3
	_check(rainbow._cut_platform(Vector2(720.0, ARCH_APEX_Y), 42.0), "The aim test uses a cratered arch slope")
	var cratered := rainbow.find_aim_solution(20.0)
	_check(not cratered.is_empty(), "Admin aim can solve a shot on cratered terrain")
	if not cratered.is_empty():
		var points := _blast_points(rainbow, [cratered.angle, float(cratered.power) / 100.0], rainbow.wind)
		_check(points.size() == 1 and points[0].is_equal_approx(cratered.point)
			and rainbow.hits == 1, "The calculation and practice shot agree on cratered terrain")

	var blocked := _duel()
	blocked.terrain = blocked.terrain + [Rect2(600, -4200, 180, 5010)]
	_check(blocked.find_aim_solution(45.0).is_empty(), "A barrier reaching above the entire flight has no aim solution")
	blocked.use_item(Item.FREEZE)
	_check(blocked.find_aim_solution(45.0).is_empty(), "Admin aim accepts normal single bullets only")


func _check_budget() -> void:
	var state := _duel()
	_check(state.stamina[0] == Rules.MAX_STAMINA, "Stamina starts full")
	_check(Rules.ITEM_COSTS.slice(0, 3) == [110, 110, 110], "+1, +2 and x3 all cost 110 like Gunny")
	_check(state.use_item(Item.PLUS_TWO), "+2 fits the budget")
	_check(state.can_use_item(Item.TRIPLE), "+2 with x3 fits the 240 budget at 220")
	_check(state.use_item(Item.TRIPLE), "+2 with x3 is used")
	_check(state.stamina[0] == Rules.MAX_STAMINA - Rules.ITEM_COSTS[Item.PLUS_TWO] - Rules.ITEM_COSTS[Item.TRIPLE],
		"Used items spend their cost")
	_check(not state.use_item(Item.TRIPLE) and not state.use_item(Item.PLUS_TWO)
		and state.stamina[0] == Rules.MAX_STAMINA - 220, "SD-07: pressing a used item again neither cancels nor refunds it")
	_check(not state.can_use_item(Item.DAMAGE_30), "A damage item needs stamina left after items")
	_resolve(state, TOWER)
	_check(state.active == 1 and state.stamina[1] == Rules.MAX_STAMINA and state.extra_shots == 0,
		"The next player starts with a full budget and an empty loadout")
	while state.active == 1:
		_resolve(state, TOWER)
	_check(state.stamina[0] == Rules.MAX_STAMINA, "Stamina refills every turn instead of accumulating")


func _check_combinations() -> void:
	var state := _duel()
	state.use_item(Item.PLUS_ONE)
	_check(not state.can_use_item(Item.FREEZE) and not state.can_use_item(Item.TELEPORT),
		"Special ammo cannot carry extra shots")
	_check(state.item_block(Item.FREEZE) == Rules.Block.CONFLICT and state.item_conflicts(Item.FREEZE) == [Item.PLUS_ONE],
		"Freeze reports +1 as the item locking it")
	state = _duel()
	_check(state.use_item(Item.FREEZE), "Freeze can be used alone")
	_check(not state.can_use_item(Item.PLUS_ONE) and not state.can_use_item(Item.TRIPLE),
		"Freeze blocks +1 and x3")
	_check(not state.can_use_item(Item.DAMAGE_30) and not state.can_use_item(Item.DAMAGE_50),
		"Freeze blocks damage items")
	state.rage[0] = Rules.MAX_RAGE
	_check(not state.can_use_rage(), "Freeze blocks rage")
	_check(state.use_skill(Rules.Skill.GUARD), "Freeze can be combined with a shield")
	_check(not state.use_item(Item.TELEPORT) and state.ammo == Rules.Ammo.FREEZE
		and state.stamina[0] == Rules.MAX_STAMINA - Rules.SKILL_COSTS[Rules.Skill.GUARD] - Rules.ITEM_COSTS[Item.FREEZE],
		"SD-07: Bay no longer swaps a used Freeze out")
	var boosted := _duel()
	boosted.use_item(Item.DAMAGE_30)
	_check(not boosted.can_use_item(Item.FREEZE), "A boosted shot cannot switch to special ammo")
	_check(boosted.use_item(Item.DAMAGE_50) and boosted.damage_items.size() == 2
		and boosted.stamina[0] == Rules.MAX_STAMINA - 155 and is_equal_approx(boosted.damage_multiplier(), 1.8),
		"+30% and +50% stack additively for 155 stamina")
	boosted.rage[0] = Rules.MAX_RAGE
	_check(boosted.use_rage() and is_equal_approx(boosted.damage_multiplier(), 1.8 * Rules.RAGE_DAMAGE_MULTIPLIER),
		"Pow multiplies the summed damage items like DDTank41 (1.8 x 1.2)")
	_check(not boosted.use_item(Item.DAMAGE_30) and boosted.stamina[0] == Rules.MAX_STAMINA - 155,
		"A used damage item cannot be cancelled")
	# x3 and +% never depend on the order they are pressed (DDTank41's DamagePlus does: x3 first then +50% is 1.0 per bullet).
	var triple_first := _duel()
	triple_first.use_item(Item.TRIPLE)
	triple_first.use_item(Item.DAMAGE_50)
	var boost_first := _duel()
	boost_first.use_item(Item.DAMAGE_50)
	boost_first.use_item(Item.TRIPLE)
	_resolve(triple_first, HIT)
	_resolve(boost_first, HIT)
	_check(triple_first.health == boost_first.health and triple_first.health[1] < Rules.MAX_HP,
		"x3 then +50% and +50% then x3 deal the same damage")
	var pow_boost := _duel()
	pow_boost.use_item(Item.DAMAGE_50)
	pow_boost.rage[0] = Rules.MAX_RAGE
	_check(pow_boost.use_rage() and is_equal_approx(pow_boost.damage_multiplier(), 1.5 * Rules.RAGE_DAMAGE_MULTIPLIER),
		"+50% and Pow multiply to 1.8, not add to 1.7")
	var paced := _duel()
	paced.use_item(Item.DAMAGE_50)
	var paced_delay := paced.turn_delay(0, Rules.ITEM_COSTS[Item.DAMAGE_50])
	_check(paced.pass_turn() and paced.delay[0] == paced_delay and paced_delay > 1600,
		"SD-07 D3: passing keeps a used damage item's stamina in the delay")
	# SD-07 D7/D7b: two uses of the +1/+2/x3 group, a repeat of +1 or +2 allowed, like DDTank41.
	var pair := _duel()
	_check(pair.use_item(Item.PLUS_ONE) and pair.can_use_item(Item.PLUS_ONE) and pair.use_item(Item.PLUS_TWO),
		"D7: +1 and +2 can be used in one turn")
	_check(pair.extra_shots == 3 and is_equal_approx(pair.extra_shot_scale(), 0.54),
		"+1 with +2 fires four rounds at 0.9 × 0.6 each")
	_check(pair.item_block(Item.TRIPLE) == Rules.Block.CONFLICT
		and pair.item_conflicts(Item.TRIPLE) == [Item.PLUS_ONE, Item.PLUS_TWO], "A third use of the group is locked")
	_check(pair.item_block(Item.PLUS_ONE) == Rules.Block.USED, "A used +1 reads as used once the group is full")
	var twice := _duel()
	_check(twice.use_item(Item.PLUS_ONE) and twice.use_item(Item.PLUS_ONE) and twice.extra_shots == 2
		and twice.item_uses(Item.PLUS_ONE) == 2 and is_equal_approx(twice.extra_shot_scale(), 0.81),
		"D7b: +1 used twice fires two extra rounds at 0.9 × 0.9")
	var volley := _duel()
	volley.use_item(Item.PLUS_ONE)
	volley.use_item(Item.PLUS_TWO)
	volley.wind = 0.0
	volley.fire(MISS[0], MISS[1])
	var launches := 0
	for step in range(4000):
		if volley.phase != Rules.Phase.FLIGHT:
			break
		launches += _count(volley.take_events(), "launch")
		volley.advance_shot()
	_check(launches == 4, "+1 with +2 launches four rounds")
	var after_pow := _duel()
	after_pow.rage[0] = Rules.MAX_RAGE
	after_pow.use_item(Item.PLUS_ONE)
	_check(after_pow.use_rage() and after_pow.use_item(Item.PLUS_TWO), "+1 before Pow and +2 after it both go")
	var quick: Array[Dictionary] = [{"agi": 275}, {}]
	var agile := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, quick)
	_check(agile.stamina_cap(0) == 249 and agile.stamina[0] == 249 and agile.stamina_cap(1) == 240,
		"Agility adds one stamina per 30 points")


func _check_damage_ladder() -> void:
	var state := _duel()
	var items := [Item.DAMAGE_10, Item.DAMAGE_20, Item.DAMAGE_40]
	var costs := [50, 60, 80]
	var total := 0
	for index in items.size():
		var item: int = items[index]
		_check(state.use_item(item) and state.item_used(item)
			and state.stamina[0] == Rules.MAX_STAMINA - total - costs[index], "A new damage item charges its stamina cost")
		_check(not state.use_item(item) and state.item_block(item) == Rules.Block.USED
			and state.stamina[0] == Rules.MAX_STAMINA - total - costs[index], "Each damage item is used once a turn")
		total += costs[index]
	_check(not state.can_use_item(Item.TELEPORT) and not state.can_use_item(Item.DAMAGE_50),
		"Stacked boosts respect the ammo conflict and remaining stamina")
	_check(is_equal_approx(state.damage_multiplier(state.weapons[0]), 1.7), "The new bonuses add to 70 percent")
	_resolve(state, HIT)
	_check(state.health[1] == Rules.MAX_HP - roundi(Rules.BASE_DAMAGE * 1.7) and state.damage_items.is_empty(),
		"The new boosts apply to the actual shot and clear afterward")


func _check_volleys() -> void:
	var baseline := _duel()
	_resolve(baseline, HIT)
	var direct := Rules.MAX_HP - baseline.health[1]
	_check(direct == roundi(Rules.BASE_DAMAGE), "A plain direct hit deals the base damage")

	var plus_one := _duel()
	plus_one.use_item(Item.PLUS_ONE)
	var events := _resolve(plus_one, HIT)
	var per_bullet := roundi(Rules.BASE_DAMAGE * Rules.EXTRA_SHOT_SCALE[1])
	_check(_count(events, "blast") == 2 and _count(events, "launch") == 2, "+1 fires two rounds")
	_check(plus_one.health[1] == Rules.MAX_HP - 2 * per_bullet, "+1 applies 90% to each bullet")
	_check(plus_one.active == 1 and plus_one.turn == 2, "The turn passes once after the whole volley")
	_check(plus_one.rage[1] == 2 * (per_bullet / Rules.RAGE_HP_PER_POINT), "Rage builds from every blast")

	var plus_two := _duel()
	plus_two.use_item(Item.PLUS_TWO)
	events = _resolve(plus_two, HIT)
	per_bullet = roundi(Rules.BASE_DAMAGE * Rules.EXTRA_SHOT_SCALE[2])
	_check(_count(events, "blast") == 3 and plus_two.health[1] == Rules.MAX_HP - 3 * per_bullet,
		"+2 fires three rounds at 60% each")

	var triple := _duel()
	triple.use_item(Item.TRIPLE)
	events = _resolve(triple, HIT)
	var points := events.filter(func(event: Dictionary) -> bool: return event.type == "blast").map(
		func(event: Dictionary) -> Vector2: return event.point)
	_check(points.size() == 3 and points[0] != points[1] and points[1] != points[2] and points[0] != points[2],
		"x3 lands three bullets at different points")
	_check(triple.health[1] < Rules.MAX_HP and Rules.MAX_HP - triple.health[1] <= 3 * roundi(Rules.BASE_DAMAGE * Rules.SPREAD_SCALE),
		"x3 bullets deal at most 50% each")

	var boosted := _duel()
	boosted.use_item(Item.PLUS_ONE)
	boosted.use_item(Item.DAMAGE_50)
	_resolve(boosted, HIT)
	var boosted_bullet := roundi(Rules.BASE_DAMAGE * Rules.EXTRA_SHOT_SCALE[1] * 1.5)
	_check(boosted.health[1] == Rules.MAX_HP - 2 * boosted_bullet, "+50% applies to every bullet of the volley")
	_check(boosted.damage_items.is_empty(), "Damage items clear when the volley ends")


## Launch a volley in the given wind and return the blast points in order.
func _blast_points(state: Rules, shot: Array, wind: float) -> Array:
	state.wind = wind
	state.fire(shot[0], shot[1])
	var points := []
	for step in range(2000):
		for event: Dictionary in state.take_events():
			if event.type == "blast":
				points.append(event.point)
		if state.phase != Rules.Phase.FLIGHT:
			return points
		state.advance_shot()
	_check(false, "Volley should resolve within 2000 simulation steps")
	return points


func _x_spread(points: Array) -> float:
	var xs := points.map(func(point: Vector2) -> float: return point.x)
	return xs.max() - xs.min()


func _check_spread_convergence() -> void:
	var budget := Rules.SPREAD_SPEED_BUDGET + 0.0001
	var speed := Rules.launch_speed(0.45)
	for angle in [15.0, 20.0, 30.0, 45.0, 65.0, 70.0, 80.0]:
		var scales := Rules.spread_speed_scales(angle, speed)
		for index in [0, 2]:
			_check(absf(scales[index] - 1.0) <= budget,
				"x3 side bullets stay within the speed budget at %d°" % angle)
	for angle in [25.0, 45.0, 65.0, 68.0]:
		var centre := Rules._range_for_speed(angle, speed)
		var scales := Rules.spread_speed_scales(angle, speed)
		for lane in [-1, 1]:
			var side := Rules._range_for_speed(angle + lane * Rules.SPREAD_DEGREES, speed * scales[lane + 1])
			_check(absf(side - centre) < 5.0,
				"x3 converges on flat ground at %d°" % angle)
	var shallow := Rules.spread_speed_scales(22.0, speed)
	var high_angle := Rules.spread_speed_scales(65.0, speed)
	_check(shallow.x > 1.0 and shallow.z < 1.0,
		"Low-angle x3 speeds up the flatter bullet and slows the steeper one")
	_check(high_angle.z > 1.0 and high_angle.x < 1.0,
		"High-angle x3 speeds up the steeper bullet and slows the flatter one")

	# Near-vertical fans run out of budget and split: wide at high power, tight at low power.
	var strong := _duel()
	strong.terrain = [TEST_FLOOR]
	strong.use_item(Item.TRIPLE)
	var strong_points := _blast_points(strong, [78.0, 0.65], 0.0)
	var weak := _duel()
	weak.terrain = [TEST_FLOOR]
	weak.use_item(Item.TRIPLE)
	var weak_points := _blast_points(weak, [78.0, 0.18], 0.0)
	_check(strong_points.size() == 3 and _x_spread(strong_points) > 120.0, "A strong near-vertical x3 fans out")
	_check(weak_points.size() == 3 and _x_spread(weak_points) < _x_spread(strong_points) / 3.0, "A weak near-vertical x3 stays tight")

	# A flat floor: a long 22° x3 onto P2 lands its three bullets together.
	var flat := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	flat.terrain = [TEST_FLOOR]
	flat.active = 0
	flat.use_item(Item.TRIPLE)
	var flat_points := _blast_points(flat, [22.0, 0.55], 0.0)
	_check(flat_points.size() == 3 and _x_spread(flat_points) < 20.0, "Low-angle x3 converges along a flat flight")

	# Temple, no wind: 65° at 58% puts the centre bullet on P2.
	var high := _duel()
	high.use_item(Item.TRIPLE)
	var points := _blast_points(high, [65.0, 0.58], 0.0)
	_check(points.size() == 3 and _x_spread(points) < 20.0, "High-angle x3 lands its three bullets together")
	_check(high.health[1] == Rules.MAX_HP - 3 * roundi(Rules.BASE_DAMAGE * Rules.SPREAD_SCALE),
		"All three high-angle x3 bullets hit for full spread damage")

	var windy := _duel()
	windy.use_item(Item.TRIPLE)
	points = _blast_points(windy, [65.0, 0.47], 3.0)
	_check(points.size() == 3 and _x_spread(points) > 40.0, "Wind pulls high-angle x3 bullets apart")

	var fruit := Catalog.weapon({"weapon": "weapon_fruit"}).combat as Dictionary
	var pow_loadout: Array[Dictionary] = [fruit, {}]
	var pow_state := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, pow_loadout)
	_check(pow_state.active == 0, "Giỏ Đồ opens the Pow three-way test")
	pow_state.rage[0] = Rules.MAX_RAGE
	pow_state.use_rage()
	_check(pow_state.pow_spread(), "Giỏ Đồ Pow is armed")
	points = _blast_points(pow_state, [65.0, 0.58], 0.0)
	_check(points.size() == 3 and _x_spread(points) < 20.0, "High-angle Pow three-way lands together")


func _check_volley_end() -> void:
	var state := _duel()
	state.health[1] = 100
	state.use_item(Item.PLUS_TWO)
	var events := _resolve(state, HIT)
	_check(_count(events, "blast") == 1 and state.phase == Rules.Phase.FINISHED and state.winner == 0,
		"A knockout cancels the rest of the volley")
	_check(state.flights.is_empty() and state.rounds_left == 0, "No bullets remain after a knockout")


## Step a volley until its next round leaves the muzzle. Returns the number of flight steps taken,
## counting the step that launches the round, or -1 when the volley ended first.
func _steps_to_next_launch(state: Rules) -> int:
	state.take_events()
	var steps := 0
	while state.phase == Rules.Phase.FLIGHT and steps < 2000:
		if state.advance_shot():
			steps += 1
		for event: Dictionary in state.take_events():
			if event.type == "launch":
				return steps
	return -1


## Velocity of a fresh bullet after its first 25 Hz step, matching what advance_shot leaves behind.
func _first_step_velocity(state: Rules, angle: float, speed: float) -> Vector2:
	var launch := Rules._launch_velocity(angle, speed, state.facing[state.active])
	return Rules._flight_velocity(launch, Vector2(state.wind * Rules.WIND_ACCELERATION, Rules.GRAVITY))


## SD-12 GM-14: +1/+2 rounds keep power and facing but read the angle again, on a 1.0 s clock.
func _check_round_aim() -> void:
	var state := _duel()
	var shooter := state.active
	_check(not state.aim_next_round(shooter, 40.0), "Re-aiming is refused while aiming")
	state.use_item(Item.PLUS_TWO)
	state.fire(30.0, 0.5)
	var speed := Rules.launch_speed(0.5)
	var opening := state.take_events().filter(func(event: Dictionary) -> bool: return event.type == "launch")
	_check(opening.size() == 1 and is_equal_approx(opening[0].angle, 30.0), "The first round records its angle")
	_check(state.next_round_pending() and state.next_round_number() == 2, "+2 has a round waiting after the release")
	_check(not state.aim_next_round(1 - shooter, 40.0), "Only the shooter can re-aim the volley")
	_check(state.aim_next_round(shooter, 32.0), "The shooter re-aims the second round")
	var feet_before := state.feet[shooter]
	var facing := state.facing[shooter]
	state.move_active(-int(facing))
	_check(state.feet[shooter] == feet_before and state.facing[shooter] == facing,
		"Walking and turning stay locked while rounds wait")
	var power_before := state._volley_power
	var facing_before := state._volley_direction
	_check(_steps_to_next_launch(state) == FIRST_ROUND_GAP, "The second round leaves 1.0 s after the first")
	_check(state.flights[-1].velocity.is_equal_approx(_first_step_velocity(state, 32.0, speed)),
		"The second round flies at the new angle with the locked power")
	_check(state.aim_next_round(shooter, 34.0), "The third round can be re-aimed again")
	_check(_steps_to_next_launch(state) == ROUND_GAP, "The third round keeps the 1.0 s clock")
	_check(state.flights[-1].velocity.is_equal_approx(_first_step_velocity(state, 34.0, speed)),
		"The third round flies at its own angle")
	_check(state._volley_power == power_before and state._volley_direction == facing_before,
		"Re-aiming leaves power and facing locked")
	_check(not state.next_round_pending() and not state.aim_next_round(shooter, 40.0),
		"Nothing is left to re-aim after the last round")


	var lob := _duel()
	lob.use_item(Item.PLUS_ONE)
	lob.fire(75.0, 0.6)
	_check(_steps_to_next_launch(lob) == FIRST_ROUND_GAP and lob.flights.size() == 2,
		"The next round launches while the previous one is still airborne")
	var events: Array[Dictionary] = []
	for step in range(2000):
		events.append_array(lob.take_events())
		if lob.phase != Rules.Phase.FLIGHT:
			break
		lob.advance_shot()
	events.append_array(lob.take_events())
	_check(lob.phase == Rules.Phase.AIM and lob.turn == 2 and _count(events, "launch") == 0,
		"Overlapping rounds end the volley once, after every round has resolved")

	var steady := _duel()
	steady.use_item(Item.PLUS_TWO)
	var launches := _resolve(steady, MISS).filter(func(event: Dictionary) -> bool: return event.type == "launch")
	_check(launches.size() == 3 and launches.all(func(event: Dictionary) -> bool: return is_equal_approx(event.angle, MISS[0])),
		"Without re-aiming every round keeps the release angle")

	var fan := _duel()
	fan.use_item(Item.PLUS_ONE)
	fan.use_item(Item.TRIPLE)
	fan.fire(40.0, 0.5)
	fan.aim_next_round(fan.active, 45.0)
	_check(_steps_to_next_launch(fan) == FIRST_ROUND_GAP, "+1 with x3 keeps the 1.0 s clock")
	var scales := Rules.spread_speed_scales(45.0, speed)
	var fanned := fan.flights.slice(fan.flights.size() - 3)
	for lane in [-1, 0, 1]:
		var expected := _first_step_velocity(fan, 45.0 + lane * Rules.SPREAD_DEGREES, speed * scales[lane + 1])
		_check(fanned[lane + 1].lane == lane and fanned[lane + 1].velocity.is_equal_approx(expected),
			"+1 with x3 fans the re-aimed round at 39°, 45° and 51°")

	var clamp := _duel()
	clamp.use_item(Item.PLUS_ONE)
	clamp.fire(45.0, 0.5)
	clamp.aim_next_round(clamp.active, 5.0)
	_check(clamp.next_round_angle() == clamp.min_angle(), "Re-aiming clamps to the weapon's lowest angle")
	clamp.aim_next_round(clamp.active, 95.0)
	_check(clamp.next_round_angle() == clamp.max_angle(), "Re-aiming clamps to the weapon's highest angle")

	var single := _duel()
	single.fire(45.0, 0.5)
	_check(not single.aim_next_round(single.active, 50.0), "A single-round shot cannot be re-aimed")

	var knockout := _duel()
	knockout.health[1] = 100
	knockout.use_item(Item.PLUS_TWO)
	_resolve(knockout, HIT)
	_check(knockout.phase == Rules.Phase.FINISHED and not knockout.aim_next_round(0, 50.0),
		"Re-aiming is refused once a knockout cancels the volley")


func _check_purchased_ammo() -> void:
	for item in [Item.FREEZE, Item.NUCLEAR]:
		var state := _duel()
		state.purchased_items = true
		state.item_charges = [{item: 1}, {}]
		_check(state.use_item(item) and state.charges_left(item) == 0, "SD-07 D4: using purchased ammo spends its charge at once")
		_check(not state.use_item(item) and state.item_charges[0].get(item, -1) == 0, "Used ammo cannot be cancelled or reused")
		state.fire(45.0, 0.5)
		_check(state.item_charges[0].get(item, -1) == 0, "Firing does not spend a second charge")
	_check_purchased_teleport()


## Built-in Bay is free with a 2-turn recharge; a bought Bay is a separate bag slot (SD-02 4.3).
## SD-12 GM-8b Đổi gió: a bag item for 50 stamina that flips the wind like DDTank41 VaneSpell
## (`UpdateWind(0f - game.Wind)`), once a turn, never in calm air, and without drawing a random number.
func _check_wind_flip() -> void:
	var state := _duel()
	state.set_bags([[Item.WIND, Item.WIND, -1], []])
	state.delay[1] = 10000
	state.wind = 2.3
	var target: int = state._wind_target
	var rng_state: int = state._rng.state
	var stamina: int = state.stamina[0]
	_check(Rules.ITEM_COSTS[Item.WIND] == 50 and state.bag_block(0) == Rules.Block.NONE, "Đổi gió costs 50 and is usable with wind")
	_check(state.use_bag(0) and is_equal_approx(state.wind, -2.3) and state._wind_target == -target
		and state.stamina[0] == stamina - 50, "Đổi gió flips the wind and its drift target and spends 50 stamina")
	_check(state._rng.state == rng_state, "Đổi gió draws no random number, so the wind stays tied to the seed")
	var flip_events := state.events.filter(func(event: Dictionary) -> bool: return event.type == "wind_flip")
	_check(flip_events.size() == 1 and is_equal_approx(flip_events[0].from, 2.3) and is_equal_approx(flip_events[0].to, -2.3),
		"Đổi gió reports the wind before and after")
	_check(state.bag_block(1) == Rules.Block.USED, "A second Đổi gió in the same turn is blocked (it would undo the first)")
	state.use_item(Item.DAMAGE_50)
	_check(state.item_conflicts(Item.WIND).is_empty() and state.ammo == Rules.Ammo.NORMAL
		and state.damage_items == [Item.DAMAGE_50], "Đổi gió goes with other items and does not change the shot")
	_resolve(state, HIT)
	_resolve(state, HIT)
	_check(state.active == 0 and not state.wind_flipped, "The once-a-turn mark clears on the next turn")
	state.wind = 0.0
	_check(state.bag_block(1) == Rules.Block.CALM and not state.use_bag(1), "Đổi gió is blocked in calm air")


## SD-12 GM-8c (SD-07 D1): a bag slot refused for stamina or phase keeps its item and the stamina.
## A second Băng on a frozen player resets the ice to 2 turns with no immunity, like DDTank41.
func _check_bag_rejects() -> void:
	var state := _duel()
	state.set_bags([[Item.FREEZE, Item.FREEZE, Item.WIND], []])
	state.stamina[0] = Rules.ITEM_COSTS[Item.FREEZE] - 1
	var before := state.stamina.duplicate()
	_check(state.bag_block(0) == Rules.Block.STAMINA and not state.use_bag(0) and not state.bag_spent[0][0]
		and state.stamina == before and state.ammo == Rules.Ammo.NORMAL,
		"A bag slot short of stamina is refused and keeps its item and the stamina")
	state.stamina[0] = Rules.MAX_STAMINA
	state.wind = 1.5
	state.fire(HIT[0], HIT[1])
	before = state.stamina.duplicate()
	_check(state.phase == Rules.Phase.FLIGHT and state.bag_block(2) == Rules.Block.PHASE and not state.use_bag(2)
		and not state.bag_spent[0][2] and state.stamina == before and is_equal_approx(state.wind, 1.5),
		"A bag slot is refused in flight and keeps its item, the stamina and the wind")

	var chain := _duel()
	chain.set_bags([[Item.FREEZE, Item.FREEZE, -1], []])
	_check(chain.use_bag(0), "The first Băng slot is used")
	_resolve(chain, HIT)
	_check(chain.active == 0 and chain.frozen[1] == 1, "The frozen opponent skipped one turn")
	_check(Rules.FREEZE_IMMUNE_TURNS == 0 and chain.bag_block(1) == Rules.Block.NONE and chain.use_bag(1),
		"A second Băng slot is usable on the next turn")
	var events := _resolve(chain, HIT)
	_check(events.filter(func(event: Dictionary) -> bool: return event.type == "freeze")[0].hit
		and chain.active == 0 and chain.frozen[1] == 1 and _count(events, "thaw") == 0,
		"Băng on a frozen player resets the ice to 2 turns with no immunity (DDTank41)")


## SD-12 GM-8d Kích nộ: a bag item for 120 stamina that adds 50 to the 100 bar, like DDTank41 AttackUpSpell
## (template 10018 adds 100 on a 200 bar). It goes with every item and Pow and is refused on a full bar.
func _check_rage_up() -> void:
	var state := _duel()
	state.set_bags([[Item.RAGE_UP, Item.RAGE_UP, Item.RAGE_UP], []])
	var stamina := state.stamina[0]
	var rng: int = state._rng.state
	_check(Rules.ITEM_COSTS[Item.RAGE_UP] == 120 and state.rage[0] == 0 and state.bag_block(0) == Rules.Block.NONE,
		"Kích nộ costs 120 and is usable on an empty bar")
	_check(state.use_bag(0) and state.rage[0] == Rules.RAGE_UP_POINTS and state.stamina[0] == stamina - 120
		and state._rng.state == rng and state.ammo == Rules.Ammo.NORMAL and state.item_conflicts(Item.RAGE_UP).is_empty(),
		"Kích nộ adds 50 rage, spends 120 stamina and leaves the shot and the RNG alone")
	var boost := state.take_events().filter(func(event: Dictionary) -> bool: return event.type == "rage_boost")
	_check(boost.size() == 1 and boost[0].from == 0 and boost[0].to == 50, "Kích nộ reports the bar before and after")
	if state.stamina[0] >= 120:
		_check(state.use_bag(1) and state.rage[0] == Rules.MAX_RAGE and state.can_use_rage(),
			"A second Kích nộ in the same turn fills the bar and Pow is ready at once")
	else:
		state.rage[0] = Rules.MAX_RAGE
	_check(state.bag_block(2) == Rules.Block.FULL and not state.use_bag(2) and not state.bag_spent[0][2],
		"Kích nộ is refused on a full bar and keeps the slot")

	var capped := _duel()
	capped.set_bags([[Item.RAGE_UP, -1, -1], []])
	capped.rage[0] = 80
	_check(capped.use_bag(0) and capped.rage[0] == Rules.MAX_RAGE, "Kích nộ stops at the 100 cap")
	var after_pow := _duel()
	after_pow.set_bags([[Item.RAGE_UP, -1, -1], []])
	after_pow.rage[0] = Rules.MAX_RAGE
	_check(after_pow.use_rage() and after_pow.use_bag(0) and after_pow.rage_armed
		and after_pow.rage[0] == Rules.RAGE_UP_POINTS, "Kích nộ after Pow refills the emptied bar and keeps Pow armed")


func _check_purchased_teleport() -> void:
	var free := _duel()
	free.purchased_items = true
	free.item_charges = [{}, {}]
	free.delay[1] = 10000
	_check(free.charges_left(Item.TELEPORT) == 1 and free.can_use_item(Item.TELEPORT),
		"Bay is available at the start without buying it")
	free.use_item(Item.TELEPORT)
	var throw_point: Array = free.weapons[0].get("throw_launch_point", [Rules.THROW_LAUNCH_POINT.x, Rules.THROW_LAUNCH_POINT.y])
	_check(free.muzzle_offset(0) == Vector2(throw_point[0], throw_point[1])
		and free.muzzle_offset(0, Rules.Ammo.NORMAL) != free.muzzle_offset(0),
		"SD-11: the Bay plane leaves the throwing hand, not the equipped gun's muzzle")
	_resolve(free, HIT)
	var thrown := _duel()
	thrown.purchased_items = true
	thrown.item_charges = [{}, {}]
	thrown.use_item(Item.TELEPORT)
	thrown.fire(45.0, 0.5)
	var launch: Vector2 = thrown.flights[0].position if not thrown.flights.is_empty() else Vector2.INF
	_check(launch.distance_to(thrown.muzzle_at(0, thrown.facing[0], Rules.Ammo.TELEPORT)) < 0.001,
		"The Bay flight starts at the throw launch point")
	_check(free.teleport_turns_left(0) == 1 and free.charges_left(Item.TELEPORT) == 0
		and not free.can_use_item(Item.TELEPORT), "Built-in Bay recharges and cannot be reused at once")

	# SD-02 4.3: a bought Bay is its own bag slot. It never adds to F, and using it leaves F's recharge alone.
	var bought := _duel()
	bought.set_bags([[Item.TELEPORT, Item.FREEZE, Item.TELEPORT], []])
	bought.delay[1] = 10000
	_check(bought.charges_left(Item.TELEPORT) == 1 and bought.bag_item(0) == Item.TELEPORT,
		"A bought Bay sits in its bag slot and F still counts only the built-in one")
	bought.use_item(Item.TELEPORT)
	_resolve(bought, HIT)
	_check(bought.teleport_turns_left(0) == 1 and not bought.bag_spent[0][0] and not bought.bag_spent[0][2],
		"F spends the built-in Bay, never a bought one")
	_check(not bought.can_use_item(Item.TELEPORT) and bought.bag_block(0) == Rules.Block.NONE,
		"While F recharges, the bought Bay slot is still usable")
	var ready_turn: int = bought.teleport_ready_turn[0]
	_check(bought.use_bag(0) and bought.ammo == Rules.Ammo.TELEPORT and bought.bag_spent[0][0]
		and bought.teleport_ready_turn[0] == ready_turn, "Using a bought Bay spends its slot and leaves F's recharge as it was")
	_check(bought.bag_block(0) == Rules.Block.USED and bought.bag_block(2) == Rules.Block.USED
		and bought.bag_used_item(Item.TELEPORT), "A second Bay slot is blocked in the same turn")
	_resolve(bought, HIT)
	_check(bought.bag_block(0) == Rules.Block.CHARGES and bought.bag_block(2) == Rules.Block.NONE
		and bought.can_use_item(Item.TELEPORT), "Next turn: the spent slot stays spent, the other Bay slot and F are ready")
	_check(bought.use_item(Item.TELEPORT) and not bought.bag_spent[0][2] and bought.teleport_turns_left(0) == 2,
		"Using F with bought Bay in the bag still spends only the built-in Bay")
	var bag := _duel()
	bag.set_bags([[Item.FREEZE, -1, Item.FREEZE], [Item.NUCLEAR]])
	_check(bag.bag_block(1) == Rules.Block.EMPTY and bag.charges_left(Item.FREEZE) == 2 and bag.bags[1] == [Item.NUCLEAR, -1, -1],
		"Bags keep slot order, pad to three slots and count duplicates as separate uses")
	_check(bag.use_item(Item.FREEZE) and bag.bag_spent[0][0] and not bag.bag_spent[0][2] and bag.charges_left(Item.FREEZE) == 1,
		"Using Freeze by item spends the first unused slot that holds it")


func _check_teleport() -> void:
	var state := _duel()
	state.use_item(Item.TELEPORT)
	_check(state.min_angle() == 0.0 and state.max_angle() == 90.0, "Teleport widens the angle range")
	var events := _resolve(state, HIT)
	var landed := state.feet[0]
	_check(_count(events, "teleport") == 1 and landed != Maps.spawn(Maps.DEFAULT_MAP, 0), "Teleport moves the shooter")
	_check(state.health[1] == Rules.MAX_HP and state.rage[1] == 0, "Teleport deals no damage")
	_check(state.fighter(0).intersects(state.fighter(1)) and landed.y == state.feet[1].y,
		"A Fly shell that hits the opponent lands the shooter on them, like DDTank41")
	_check(landed.x < state.feet[1].x, "Teleport steps back toward the shooter's side")
	_check(state.teleport_turns_left(0) == 1 and state.charges_left(Item.TELEPORT) == 1,
		"Firing starts the shooter's cooldown and leaves the other seat's charge ready")
	_check(state.pass_turn() and state.turn == 3 and state.teleport_turns_left(0) == 0,
		"Teleport is ready after two match turns even if the other seat plays again")

	# SD-07 playtest 2026-12-15: like DDTank41 (ActionType.TRANSLATE), the shooter moves on the landing step
	# and the turn changes on that same step, as after any shot.
	var instant := _duel()
	instant.use_item(Item.TELEPORT)
	instant.wind = 0.0
	instant.fire(HIT[0], HIT[1])
	var moved_in_flight := false
	for step in range(1200):
		if instant.phase != Rules.Phase.FLIGHT:
			break
		instant.advance_shot()
		moved_in_flight = moved_in_flight or instant.phase == Rules.Phase.FLIGHT \
			and instant.feet[0] != Maps.spawn(Maps.DEFAULT_MAP, 0)
	_check(not moved_in_flight and instant.phase == Rules.Phase.AIM and instant.active == 1
		and instant.feet[0] != Maps.spawn(Maps.DEFAULT_MAP, 0),
		"A landed Bay moves the shooter and hands the turn over on the same step")

	var same_spot := _duel()
	var feet := same_spot.feet[0]
	same_spot._teleport_to(feet)
	_check(same_spot.events[0].ok and same_spot.feet[0] == feet, "A valid landing on the spot is not blocked")
	for seat in 2:
		var far := Rules.new(P1_OPENING_SEED if seat == 0 else P2_OPENING_SEED, Maps.DEFAULT_MAP)
		var from := far.feet[seat]
		far.use_item(Item.TELEPORT)
		var landed_events := _resolve(far, HIT)
		_check(landed_events.any(func(event: Dictionary) -> bool: return event.type == "teleport" and event.ok)
			and far.feet[seat].distance_to(from) > 100.0, "A real Bay shot lands on the far plateau")
		_check(is_equal_approx(far.feet[seat].y, Maps.spawn(Maps.DEFAULT_MAP, 0).y), "Feet rest on the plateau surface")
		for shape: Rect2 in far.terrain:
			_check(not far.fighter(seat).intersects(shape), "A landing on the plateau clears terrain")

	var miss := _duel()
	miss.use_item(Item.TELEPORT)
	_check(miss.teleport_turns_left(0) == Rules.TELEPORT_RECHARGE_TURNS and not miss.use_item(Item.TELEPORT),
		"SD-07 D4: using Bay starts its recharge at once and cannot be undone")
	miss.frozen[1] = 1
	_resolve(miss, MISS)
	_check(not miss.has_impact and miss.feet[0] == Maps.spawn(Maps.DEFAULT_MAP, 0), "A shot out of bounds does not move the shooter")
	_check(miss.active == 0 and miss.turn == 3 and miss.can_use_item(Item.TELEPORT),
		"A skipped turn counts even when Bay missed")

	var repeat := _duel()
	repeat.delay[1] = 10000
	repeat.use_item(Item.TELEPORT)
	_resolve(repeat, HIT)
	_check(repeat.active == 0 and repeat.teleport_turns_left(0) == 1
		and not repeat.can_use_item(Item.TELEPORT), "An immediate extra turn cannot reuse Bay yet")
	_check(repeat.expire_aim() and repeat.active == 0 and repeat.can_use_item(Item.TELEPORT),
		"An aim timeout advances the cooldown")


func _check_freeze() -> void:
	var state := _duel()
	state.use_item(Item.FREEZE)
	var events := _resolve(state, HIT)
	_check(state.health[1] == Rules.MAX_HP and _count(events, "freeze") == 1, "Freeze deals no damage")
	_check(state.active == 0 and state.turn == 3 and state.frozen[1] == 1 and _count(events, "skip_turn") == 1,
		"The frozen opponent skips their next turn")
	_check(not state.can_use_item(Item.FREEZE), "Freeze has one charge per match")
	events = _resolve(state, TOWER)
	_check(state.active == 0 and state.turn == 5 and state.frozen[1] == 0 and _count(events, "thaw") == 1,
		"The opponent skips two turns and then thaws")
	_resolve(state, TOWER)
	_check(state.active == 1 and state.turn == 6, "The thawed player plays again")
	_resolve(state, TOWER)
	state.item_charges[0][Item.FREEZE] = 1
	state.use_item(Item.FREEZE)
	events = _resolve(state, HIT)
	_check(state.frozen[1] == 1 and state.active == 0 and events.filter(
		func(event: Dictionary) -> bool: return event.type == "freeze")[0].hit,
		"With one Freeze per match there is no immunity after thawing (GM-5.1)")

	var broken := _duel()
	broken.use_item(Item.FREEZE)
	_resolve(broken, HIT)
	broken.use_skill(Rules.Skill.GUARD)
	events = _resolve(broken, HIT)
	_check(broken.frozen[1] == 0 and broken.health[1] == Rules.MAX_HP - roundi(Rules.BASE_DAMAGE)
		and _count(events, "thaw") == 1, "Taking damage breaks the ice and deals full damage")
	_check(broken.active == 1 and broken.turn == 4, "A thawed player gets their turn right away")

	# GM-5.2: a damaging blast that reaches the frozen body breaks the ice even when it rounds to 0 HP.
	var graze := _duel()
	graze.frozen[1] = Rules.FREEZE_TURNS
	graze.weapons[graze._volley_shooter].damage = 0.4
	var reach := graze._blast_radius(graze.weapons[graze._volley_shooter], graze._blast_crater(graze.weapons[graze._volley_shooter], false).x, false)
	var edge := graze.feet[1] + Vector2(reach * 0.999, -Rules.FIGHTER_SIZE.y / 2.0)
	graze._apply_blast(edge, 1.0, Rules.Ammo.NORMAL)
	events = graze.take_events()
	_check(graze.health[1] == Rules.MAX_HP and graze.frozen[1] == 0 and _count(events, "thaw") == 1,
		"A grazing blast that rounds to 0 HP still breaks the ice")
	var guarded := _duel()
	guarded.frozen[1] = Rules.FREEZE_TURNS
	guarded.guarding[1] = true
	guarded.weapons[guarded._volley_shooter].damage = 0.4
	guarded._apply_blast(guarded.feet[1] + Vector2(reach * 0.998, -Rules.FIGHTER_SIZE.y / 2.0), 1.0, Rules.Ammo.NORMAL)
	_check(guarded.health[1] == Rules.MAX_HP and guarded.frozen[1] == 0, "A shielded frozen player still thaws when hit")
	var near := _duel()
	near.frozen[1] = Rules.FREEZE_TURNS
	near._apply_blast(near.feet[1] + Vector2(reach + 1.0, -Rules.FIGHTER_SIZE.y / 2.0), 1.0, Rules.Ammo.NORMAL)
	_check(near.frozen[1] == Rules.FREEZE_TURNS, "A blast outside the radius leaves the ice")

	var shield := _duel()
	shield.active = 1
	shield.use_skill(Rules.Skill.GUARD)
	shield.active = 0
	shield.use_item(Item.FREEZE)
	_resolve(shield, HIT)
	_check(shield.guarding[1], "A frozen player's shield lasts until they really play")


func _check_practice() -> void:
	var drill := Rules.new(1, Maps.DEFAULT_MAP, true)
	_check(not drill.can_use_item(Item.PLUS_ONE), "Practice items follow the skill switch")
	drill.set_skills_enabled(true)
	_check(not drill.can_use_item(Item.FREEZE) and not drill.can_use_item(Item.TELEPORT),
		"Practice has no Freeze or Teleport")
	_check(drill.use_item(Item.PLUS_ONE), "Practice allows +1 when skills are on")
	_check(drill.can_use_item(Item.DAMAGE_30), "Practice allows damage items when skills are on")
	_resolve(drill, HIT)
	_check(drill.shots == 1 and drill.hits == 1, "A practice volley counts as one shot and one hit")
	_check(drill.stamina[0] == Rules.MAX_STAMINA and drill.extra_shots == 0, "Practice refills stamina and clears items")


func _check_basic_weapons() -> void:
	var stock := {"items": []}
	var grenade := Economy.weapon_combat(stock, {"weapon": "weapon_grenade"})
	var fruit := Economy.weapon_combat(stock, {"weapon": "weapon_fruit"})
	var cannon := Economy.weapon_combat(stock, {"weapon": "weapon_cannon"})
	var dart := Economy.weapon_combat(stock, {"weapon": "weapon_dart"})
	var weapons: Array[Dictionary] = [fruit, grenade]
	var state := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, weapons)
	_check(state.active == 0 and state.min_angle() == 25, "Giỏ Đồ opens on agility with its own angle range")
	state.move_active(-1)
	var origin := state.muzzle()
	state.rage[0] = Rules.MAX_RAGE
	state.use_rage()
	state.fire(10.0, 0.8)
	_check(state.flights.size() == 3, "Giỏ Đồ Pow spawns three shots")
	var lanes := PackedInt32Array()
	for flight in state.flights:
		_check(flight.position == origin and flight.velocity.x < 0, "Every shot follows the direction of the last crawl")
		lanes.append(flight.lane)
	_check(lanes == PackedInt32Array([-1, 0, 1]), "Three shots keep separate lanes for their trails")

	# Pháo Pow fires three shots like Sấm Sét; a plain Pháo shot stays single.
	var pow_cannon: Array[Dictionary] = [cannon, {}]
	var cannon_state := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, pow_cannon)
	cannon_state.fire(45.0, 0.6)
	_check(cannon_state.flights.size() == 1 and not cannon_state.pow_spread(), "A plain Pháo shot is one shell")
	cannon_state = Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, pow_cannon)
	cannon_state.rage[0] = Rules.MAX_RAGE
	cannon_state.use_rage()
	cannon_state.fire(45.0, 0.6)
	_check(cannon_state.pow_spread() and cannon_state.flights.size() == 3, "Pháo Pow spawns three shells")
	var cannon_lanes := PackedInt32Array()
	for flight in cannon_state.flights:
		cannon_lanes.append(flight.lane)
	_check(cannon_lanes == PackedInt32Array([-1, 0, 1]), "Pháo Pow shells keep separate lanes")
	_check(is_equal_approx(cannon_state.flights[1].scale, 0.40), "Each Pháo Pow shell carries 0.40 of the damage")
	# A + C balance (2026-12-10): a full three-way Pow stays near 1.45× a Lựu Đạn Pow, not 2.3×.
	var lightning := Economy.weapon_combat(stock, {"weapon": "weapon_lightning"})
	_check(is_equal_approx(float(lightning.pow_shot_scale), 0.40) and is_equal_approx(float(grenade.pow), 1.5),
		"Sấm Sét Pow shells carry 0.40 and Lựu Đạn Pow is ×1.5")
	# DDTank41 bombconfig 7020 (Giỏ Đồ): Pow ball 411 is Power 0.5 x 3 shells, so each shell lands 0.5 of a normal hit.
	var fruit_state := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, weapons)
	fruit_state.rage[0] = Rules.MAX_RAGE
	fruit_state.use_rage()
	fruit_state.fire(45.0, 0.6)
	_check(is_equal_approx(fruit_state.flights[1].scale * float(fruit.pow), 0.5) and fruit_state.flights.size() == 3,
		"Each Giỏ Đồ Pow shell carries 0.5 of a normal hit, like DDTank41")
	var plain := fruit.duplicate()
	plain.erase("pow_shot_scale")
	var plain_weapons: Array[Dictionary] = [plain, grenade]
	state = Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, plain_weapons)
	state.rage[0] = Rules.MAX_RAGE
	state.use_rage()
	state.fire(45.0, 0.6)
	_check(is_equal_approx(state.flights[1].scale, Rules.POW_SHOT_SCALE),
		"A three-way Pow without pow_shot_scale keeps the default share")
	# A one-shot Pow widens the crater by pow_crater: Lựu Đạn ×1.2, others unchanged.
	var grenade_pow: Array[Dictionary] = [grenade, {}]
	for armed in [false, true]:
		var shell := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, grenade_pow)
		if armed:
			shell.rage[0] = Rules.MAX_RAGE
			shell.use_rage()
		shell._apply_blast(Vector2(640, 200), 1.0, Rules.Ammo.NORMAL)
		var wanted := float(grenade.crater) * (float(grenade.pow_crater) if armed else 1.0)
		_check(is_equal_approx(float(shell.take_events().back().crater), wanted),
			"Lựu Đạn Pow crater is ×%.1f, a plain shot keeps the base size" % float(grenade.pow_crater))
	var brick_pow: Array[Dictionary] = [Economy.weapon_combat(stock, {"weapon": "weapon_brick"}), {}]
	var brick_shell := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, brick_pow)
	brick_shell.rage[0] = Rules.MAX_RAGE
	brick_shell.use_rage()
	brick_shell._apply_blast(Vector2(640, 200), 1.0, Rules.Ammo.NORMAL)
	_check(is_equal_approx(float(brick_shell.take_events().back().crater), float(brick_pow[0].crater)),
		"A Pow without pow_crater keeps the base crater")
	_check(float(brick_pow[0].crater) == 28.0 and float(brick_pow[0].crater_depth) == 24.0,
		"Lu Gạch digs a trapezoid: mouth 56 (half 28), depth 24")
	_test_trapezoid_crater()
	var minotaur := Economy.weapon_combat(stock, {"weapon": "weapon_minotaur"})
	_check(minotaur.id == "minotaur" and float(minotaur.crater) == 20.0 and float(minotaur.pow_crater) == 0.8
		and float(minotaur.damage) == 230.0 and float(minotaur.pow) == 1.5 and int(minotaur.shots) == 1,
		"Búa Minotaur: damage 230, crater 20, Pow x1.5 with a 0.8 crater, one shot")
	var minotaur_shell := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, [minotaur, {}] as Array[Dictionary])
	minotaur_shell.rage[0] = Rules.MAX_RAGE
	minotaur_shell.use_rage()
	minotaur_shell._apply_blast(Vector2(640, 200), 1.0, Rules.Ammo.NORMAL)
	_check(is_equal_approx(float(minotaur_shell.take_events().back().crater), 16.0),
		"Búa Minotaur Pow digs 16 px, the plain shot 20")
	# Sấm Sét v2: pow_radius widens the damage reach of each Pow bullet (DDTank41 Radii 65 against 55).
	_check(is_equal_approx(float(lightning.get("pow_radius", 0.0)), 1.18), "Sấm Sét sets pow_radius 1.18")
	for armed in [false, true]:
		var bolt := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, [lightning, {}] as Array[Dictionary])
		if armed:
			bolt.rage[0] = Rules.MAX_RAGE
			bolt.use_rage()
		bolt._apply_blast(Vector2(640, 200), 1.0, Rules.Ammo.NORMAL)
		# SD-09: the reach follows the hole, and each three-way Pow bullet digs 0.70 of it.
		var bolt_reach := float(lightning.crater) * Rules.DAMAGE_REACH_RATIO * (0.70 * 1.18 if armed else 1.0)
		_check(is_equal_approx(float(bolt.take_events().back().radius), bolt_reach),
			"Sấm Sét %s reaches %.1f px" % ["Pow" if armed else "plain", bolt_reach])
	var cannon_pow := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, [cannon, {}] as Array[Dictionary])
	cannon_pow.rage[0] = Rules.MAX_RAGE
	cannon_pow.use_rage()
	cannon_pow._apply_blast(Vector2(640, 200), 1.0, Rules.Ammo.NORMAL)
	_check(is_equal_approx(float(cannon_pow.take_events().back().radius), float(cannon.crater) * 0.70 * Rules.DAMAGE_REACH_RATIO),
		"A Pow without pow_radius reaches DAMAGE_REACH_RATIO × its hole")
	var boomerang := Economy.weapon_combat(stock, {"weapon": "weapon_boomerang"})
	_check(boomerang.id == "boomerang" and float(boomerang.crater) == 24.0 and not boomerang.has("pow_crater")
		and float(boomerang.damage) == 230.0 and is_equal_approx(float(boomerang.pow), 1.4) and int(boomerang.shots) == 1,
		"Boomerang: damage 230, crater 24, Pow x1.4 on the same crater, one shot")
	var boomerang_shell := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, [boomerang, {}] as Array[Dictionary])
	boomerang_shell.rage[0] = Rules.MAX_RAGE
	boomerang_shell.use_rage()
	boomerang_shell._apply_blast(Vector2(640, 200), 1.0, Rules.Ammo.NORMAL)
	_check(is_equal_approx(float(boomerang_shell.take_events().back().crater), 24.0),
		"Boomerang Pow digs the plain 24 px crater")

	for map in [Maps.Id.WIND_TEMPLE, Maps.Id.SKYTRAIN]:
		var wide: Array[Dictionary] = [grenade, {}]
		var narrow: Array[Dictionary] = [cannon, {}]
		var dig := Rules.new(P1_OPENING_SEED, map, true, true, 0, 0, wide)
		var blast := Rules.new(P1_OPENING_SEED, map, true, true, 0, 0, narrow)
		var point: Vector2 = Maps.spawn(map, 0)
		for sample: Rules in [dig, blast]:
			sample._apply_blast(point, 1.0, Rules.Ammo.NORMAL)
			var event: Dictionary = sample.take_events().back()
			_check(event.point == point and event.terrain_hit and event.crater == sample.weapons[0].crater,
				"The impact event reports the location and size of the cut")
		_check(_terrain_area(dig) < _terrain_area(blast), "Lựu Đạn carves a larger crater than Pháo")
		dig.reset_target()
		_check(dig.terrain == Maps.terrain(map), "Resetting practice restores damaged terrain")

	# SD-09 image maps: terrain comes from the ground PNG's alpha; "dead" shapes survive every crater.
	for map in [Maps.Id.SKYTRAIN, Maps.Id.WIND_TEMPLE]:
		var image_map := Rules.new(P1_OPENING_SEED, map)
		var dead := Maps.indestructible(map)
		var spawn := Maps.spawn(map, 0)
		_check(not dead.is_empty() and is_equal_approx(image_map._ground_below(spawn.x, spawn.y - 40.0), spawn.y),
			"Image maps load solid shapes and stand both seats on their ground")
		var hard: Rect2 = dead[dead.size() / 2]
		image_map._cut_platform(hard.get_center(), 40.0)
		_check(dead.all(func(shape: Rect2) -> bool: return shape in image_map.terrain),
			"A crater on an image map leaves its unbreakable shapes whole")
	var train := Rules.new(P1_OPENING_SEED, Maps.Id.SKYTRAIN)
	train.feet[0] = Vector2(1108, 610)
	# GM-16: holes are 0.8 of the radius deep, so these keep the old 25 px depth through the roof.
	train._cut_platform(Vector2(1091, 610), 25.0 / Rules.CRATER_DEPTH_RATIO)
	train._cut_platform(Vector2(1122, 610), 25.0 / Rules.CRATER_DEPTH_RATIO)
	_check(train.fallen[0] and train.health[0] == 0, "Losing the car roof over a gap drops the fighter out of the train")

	var speed := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, [dart, cannon])
	_check(speed.active == 0 and dart.agi == 275 and cannon.agi == 44, "Opening uses full agility")
	_check(speed.turn_delay(0, 0) < speed.turn_delay(1, 0), "Phi Tiêu gains less delay per turn than Pháo")
	var turns := [0, 0]
	for pick in 30:
		turns[speed.active] += 1
		speed._next_turn()
	_check(turns[0] == 16 and turns[1] == 14, "Over 30 turns Phi Tiêu plays 16 and Pháo 14")


func _check_delay() -> void:
	var state := _duel()
	_check(state.turn_delay(0, 0) == 1600 and state.turn_delay(0, 110) == 2260,
		"Delay is 1600 at zero agility plus 6 per stamina spent")
	_check(state.forecast() == [1, 0], "Plain shots alternate in the forecast")
	var cost: int = Rules.ITEM_COSTS[Item.PLUS_ONE]
	state.use_item(Item.PLUS_ONE)
	_check(state.pending_delay() == 1600 + 6 * cost and state.forecast() == [1, 1],
		"Selecting +1 raises the pending delay and lets the opponent play twice")
	_resolve(state, TOWER)
	_check(state.active == 1 and state.delay[0] == 1600 + 6 * cost and state.delay[1] == 0,
		"The item user carries the extra delay")
	var events := _resolve(state, TOWER)
	_check(state.active == 1 and state.turn == 3 and _count(events, "extra_turn") == 1,
		"The lower delay keeps the turn")
	_resolve(state, TOWER)
	_check(state.active == 0 and state.turn == 4 and state.delay[0] == 0 and state.delay[1] == 1600 - 6 * cost,
		"Delays are normalised so the lower one is zero")
	_check(state.forecast() == [1, 0], "The forecast follows the carried delay")

	var limit := _duel()
	limit.turn = 28
	_check(limit.forecast() == [1, 0], "Turn 28 forecasts only the two remaining turns")
	limit.turn = 29
	_check(limit.forecast() == [1], "Turn 29 forecasts only turn 30")
	limit.frozen[1] = 1
	_check(limit.forecast().is_empty(), "Frozen turn 30 consumes the final turn")
	limit.turn = 28
	_check(limit.forecast() == [0], "A frozen turn consumes one forecast slot")
	limit.frozen[1] = 0
	limit.use_item(Item.PLUS_ONE)
	_check(limit.forecast() == [1, 1], "Item delay remains reflected before the turn limit")
	limit.turn = 30
	_check(limit.forecast().is_empty(), "Turn 30 has no following turn")

	var strong: Array[Dictionary] = [{"attack_multiplier": 1.275}, {}]
	var attacker := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, strong)
	_check(attacker.turn_delay(0, 0) == 1628 and attacker.turn_delay(1, 0) == 1600, "Attack adds attack / 10 delay")

	var passing := _duel()
	passing.use_item(Item.PLUS_ONE)
	passing.use_skill(Rules.Skill.GUARD)
	_check(passing.pass_turn() and passing.active == 1 and passing.turn == 2, "Passing hands the turn over")
	_check(passing.rage[0] == Rules.PASS_RAGE and passing.guarding[0], "Passing grants rage and keeps Guard")
	_check(passing.delay[0] == 1600 + 6 * (Rules.SKILL_COSTS[Rules.Skill.GUARD] + Rules.ITEM_COSTS[Item.PLUS_ONE]),
		"SD-07 D3: passing refunds nothing and counts items and skills used")
	var timed := _duel()
	timed.use_item(Item.PLUS_ONE)
	timed.aim_ticks = 1
	timed.advance_aim_clock()
	_check(timed.rage[0] == 0 and timed.delay[0] == 1600 + 6 * Rules.ITEM_COSTS[Item.PLUS_ONE],
		"A timeout gives no rage and refunds no item")
	var drill := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, true)
	_check(not drill.pass_turn() and drill.forecast().is_empty(), "Practice has no pass or forecast")


## A duel on custom terrain with both seats placed by hand, P1 to move, and a test weapon for P1.
func _fall_duel(terrain: Array, p1: Vector2, p2: Vector2, weapon: Dictionary) -> Rules:
	var state := _duel()
	state.terrain = terrain
	state.feet = PackedVector2Array([p1, p2])
	state.active = 0
	state._volley_shooter = 0
	state.weapons[0] = weapon
	return state


func _falls(state: Rules) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for event in state.take_events():
		if event.type == "fall":
			found.append(event)
	return found


## SD-09: Landing on a lower surface keeps HP, falling out of the map takes HP to 0, both seats at 0 from one blast
## is a draw, and the same craters give the same result. The image maps have no common floor, so two stacked plates
## stand in for a shaft.
func _check_terrain_falls() -> void:
	var dig := {"damage": 0.0, "crater": 40.0}
	var plates := [Rect2(150, 600, 100, 24), Rect2(150, 690, 100, 24), Rect2(1190, 600, 100, 24)]
	var shaft := _fall_duel(plates.duplicate(), Vector2(200, 600), Vector2(1240, 600), {"damage": 0.0, "crater": 40.0})
	var start := shaft.feet[0]
	var hp := shaft.health[0]
	var events: Array[Dictionary] = []
	for y in [600.0, 690.0]:
		shaft._cut_platform(Vector2(start.x, y), 40.0)
		events.append_array(_falls(shaft))
	_check(events.size() >= 2 and not events[0].out and events[0].to.y > start.y,
		"A crater first drops the seat onto the surface below")
	_check(events.back().out and shaft.fallen[0] and shaft.health[0] == 0 and events.back().lost == hp,
		"With nothing left below, the seat falls out of the map and loses all HP")
	_check(shaft.feet[0].y > Maps.HEIGHT, "A seat that fell out ends below the field")
	_check(shaft.damage_dealt[0] == 0, "Falling by your own crater adds no damage dealt")
	_check(is_inf(shaft._terrain_hit_distance(Vector2(start.x, 500.0), Vector2(start.x, Maps.HEIGHT - 1.0), shaft.terrain)),
		"A bullet passes through the shaft that the craters dug")

	var again := _fall_duel(plates.duplicate(), Vector2(200, 600), Vector2(1240, 600), {"damage": 0.0, "crater": 40.0})
	for y in [600.0, 690.0]:
		again._cut_platform(Vector2(start.x, y), 40.0)
	_check(again.terrain == shaft.terrain and again.feet == shaft.feet and again.health == shaft.health,
		"The same craters give the same terrain, positions and HP")

	# One blast takes the floor from under P1 only: P1 falls out and P2 wins.
	var single := _fall_duel([Rect2(180, 600, 60, 20), Rect2(900, 600, 100, 20)],
		Vector2(210, 600), Vector2(950, 600), {"damage": 0.0, "crater": 80.0})
	single._apply_blast(Vector2(210, 610), 1.0, Rules.Ammo.NORMAL)
	var single_falls := _falls(single)
	_check(single_falls.size() == 1 and single_falls[0].player == 0 and single_falls[0].out, "Only the seat over the hole falls")
	single._end_volley()
	_check(single.phase == Rules.Phase.FINISHED and single.winner == 1 and single.finish_reason == "fall",
		"Falling out of the map loses the duel")

	# Both seats share a ledge that one blast removes: the shooter wins, like DDTank41.
	var both := _fall_duel([Rect2(180, 600, 100, 20)], Vector2(200, 600), Vector2(260, 600),
		{"damage": 0.0, "crater": 80.0})
	both._apply_blast(Vector2(230, 610), 1.0, Rules.Ammo.NORMAL)
	_check(both.fallen == [true, true], "One blast can drop both seats")
	both._end_volley()
	_check(both.phase == Rules.Phase.FINISHED and both.winner == 0 and both.finish_reason == "fall",
		"Both seats falling in one blast: the shooter wins")
	var both_p2 := _fall_duel([Rect2(180, 600, 100, 20)], Vector2(200, 600), Vector2(260, 600), {})
	both_p2.active = 1
	both_p2._volley_shooter = 1
	both_p2.weapons[1] = {"damage": 0.0, "crater": 80.0}
	both_p2._apply_blast(Vector2(230, 610), 1.0, Rules.Ammo.NORMAL)
	both_p2._end_volley()
	_check(both_p2.fallen == [true, true] and both_p2.winner == 1, "P2 shooting both seats off the ledge wins too")

	# P1 at 1 HP hits itself while P2 falls in the same blast: P1 keeps 1 HP and wins.
	var mixed := _fall_duel([Rect2(180, 600, 50, 20), Rect2(250, 600, 50, 20)], Vector2(200, 600), Vector2(280, 600),
		{"damage": 220.0, "crater": 0.0})
	mixed.health[0] = 1
	mixed.weapons[0] = {"damage": 220.0, "crater": 30.0}
	mixed._apply_blast(Vector2(275, 610), 1.0, Rules.Ammo.NORMAL)
	_check(mixed.health[0] == 1 and not mixed.fallen[0] and mixed.fallen[1], "The shooter's own blast leaves it 1 HP while the other falls")
	mixed._end_volley()
	_check(mixed.winner == 0 and mixed.finish_reason == "fall", "A self-hit at 1 HP and the opponent's fall: the shooter wins")
	_check(mixed.damage_dealt[0] >= mixed.max_hp[1] - 1, "The opponent's fall counts as damage dealt for experience")

	# A crater under a raised ledge lands the seat on the floor below with its HP.
	var ledge := _fall_duel([Rect2(150, 560, 120, 20), Rect2(0, 640, 600, 40), Rect2(900, 600, 100, 20)],
		Vector2(210, 560), Vector2(950, 600), dig)
	ledge._apply_blast(Vector2(210, 570), 1.0, Rules.Ammo.NORMAL)
	var landed := _falls(ledge)
	_check(landed.size() == 1 and not landed[0].out and ledge.feet[0].y == 640.0 and ledge.health[0] == ledge.max_hp[0],
		"Dropping onto a lower surface keeps HP")

	# Walking: a pit with a bottom is walked into, a bottomless gap blocks the step.
	var pit := _fall_duel([Rect2(0, 600, 200, 20), Rect2(200, 640, 40, 20), Rect2(240, 600, 300, 20),
		Rect2(900, 600, 100, 20)], Vector2(186, 600), Vector2(950, 600), dig)
	for step in 40:
		pit.move_active(1)
	var walked_in := _falls(pit)
	_check(walked_in.size() == 1 and not walked_in[0].out and walked_in[0].to.y == 640.0, "Walking into a pit drops onto its bottom")
	var gap := _fall_duel([Rect2(0, 600, 200, 20), Rect2(240, 600, 300, 20), Rect2(900, 600, 100, 20)],
		Vector2(186, 600), Vector2(950, 600), dig)
	for step in 40:
		gap.move_active(1)
	_check(gap.feet[0].x < 214.0 and _falls(gap).is_empty() and not gap.fallen[0], "Walking never steps into a bottomless gap")


## SD-07 D7: Nuclear costs 150, loads once per match, reaches 1.75 × the blast radius with the usual falloff
## and digs a 90 px crater. Since 2026-12-15 (D6) it goes with +1/+2/x3/damage like DDTank41's atom bomb,
## but never with Freeze, Bay or Pow.
func _check_nuclear() -> void:
	var state := _duel()
	state.active = 0
	var full := state.stamina[0]
	_check(state.charges_left(Item.NUCLEAR) == 1, "Nuclear has one charge per match")
	_check(state.use_item(Item.NUCLEAR) and state.ammo == Rules.Ammo.NUCLEAR and state.stamina[0] == full - 150,
		"Choosing Nuclear loads it and spends 150 stamina")
	for item in [Item.PLUS_ONE, Item.PLUS_TWO, Item.TRIPLE, Item.DAMAGE_30, Item.DAMAGE_50]:
		_check(state.item_conflicts(item).is_empty(), "D6: Nuclear does not lock +1, +2, x3 or the damage items")
	_check(state.item_block(Item.PLUS_ONE) == Rules.Block.STAMINA and state.can_use_item(Item.DAMAGE_30),
		"Within 240 stamina Nuclear only leaves room for a small damage item")
	state.rage[0] = Rules.MAX_RAGE
	_check(not state.can_use_rage() and state.rage_conflicts() == [Item.NUCLEAR], "Nuclear excludes rage")
	_check(state.item_block(Item.FREEZE) == Rules.Block.CONFLICT and state.item_block(Item.TELEPORT) == Rules.Block.CONFLICT,
		"Nuclear locks Freeze and Bay")
	_check(not state.use_item(Item.FREEZE) and state.ammo == Rules.Ammo.NUCLEAR and state.stamina[0] == full - 150,
		"SD-07: a used Nuclear is neither swapped out nor refunded")

	var stacked := _duel()
	stacked.active = 0
	stacked.stamina[0] = 400
	_check(stacked.use_item(Item.PLUS_ONE) and stacked.use_item(Item.NUCLEAR) and stacked.use_item(Item.TRIPLE),
		"D6: +1 before Nuclear and x3 after it can all be used")
	_check(not stacked.can_use_item(Item.PLUS_TWO), "The +1/+2/x3 group is full after two uses")
	stacked.wind = 0.0
	stacked.fire(HIT[0], HIT[1])
	var rounds := 0
	var all_nuclear := true
	for step in range(3000):
		if stacked.phase != Rules.Phase.FLIGHT:
			break
		for flight: Dictionary in stacked.flights:
			all_nuclear = all_nuclear and flight.ammo == Rules.Ammo.NUCLEAR
		for event: Dictionary in stacked.take_events():
			rounds += int(event.type == "launch")
		stacked.advance_shot()
	_check(all_nuclear and rounds == 2, "Every bullet of a +1 x3 Nuclear volley is a Nuclear shell")

	var drill := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, true)
	_check(not drill.can_use_item(Item.NUCLEAR), "Practice has no Nuclear, like Freeze and Bay")
	var off := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, false)
	_check(not off.can_use_item(Item.NUCLEAR), "The room switch turns Nuclear off")

	# 90 px from P2's body axis: out of reach for a normal blast, inside the 99 px Nuclear radius.
	var target := state.feet[1]
	var point := target + Vector2(-90.0, -20.0)
	var plain := _duel()
	plain.active = 0
	plain._apply_blast(point, 1.0, Rules.Ammo.NORMAL)
	_check(plain.health[1] == plain.max_hp[1], "A normal blast does not reach 100 px")
	var nuke := _duel()
	nuke.active = 0
	nuke._apply_blast(point, 1.0, Rules.Ammo.NUCLEAR)
	var nuke_reach := Rules.NUCLEAR_CRATER * Rules.DAMAGE_REACH_RATIO
	var expected := roundi(Rules.BASE_DAMAGE * (1.0 - (1.0 - Rules.EDGE_DAMAGE_SHARE) * 90.0 / nuke_reach))
	_check(nuke.max_hp[1] - nuke.health[1] == expected, "Nuclear reaches DAMAGE_REACH_RATIO × its 90 px crater")
	var blast: Dictionary = nuke.take_events().filter(func(event: Dictionary) -> bool: return event.type == "blast").back()
	_check(blast.nuclear and blast.crater == Rules.NUCLEAR_CRATER and blast.terrain_hit
		and is_equal_approx(blast.radius, nuke_reach),
		"The blast event carries the Nuclear radius and its 90 px crater")
	var centre := _duel()
	centre.active = 0
	centre._apply_blast(target + Vector2(0, -20), 1.0, Rules.Ammo.NUCLEAR)
	_check(centre.max_hp[1] - centre.health[1] == roundi(Rules.BASE_DAMAGE), "A direct Nuclear hit deals the weapon's full damage")

	# Fired for real: the charge is spent and cannot be loaded again.
	var shot := _duel()
	shot.active = 0
	shot.use_item(Item.NUCLEAR)
	_check(shot.item_charges[0][Item.NUCLEAR] == 0, "SD-07 D4: using Nuclear spends its charge")
	_resolve(shot, HIT)
	shot.active = 0
	shot.phase = Rules.Phase.AIM
	_check(not shot.can_use_item(Item.NUCLEAR), "A spent Nuclear cannot be chosen again")


func _terrain_area(state: Rules) -> float:
	var total := 0.0
	for piece: Rect2 in state.terrain:
		total += piece.get_area()
	return total


## SD-12 GM-4: +10 rage per volley (hit or miss), +20 for a voluntary pass, nothing on timeout,
## 4 HP lost per rage point, cap 100, and rage excludes x3 in either order.
func _check_rage() -> void:
	var miss := _duel()
	var events := _resolve(miss, MISS)
	var blasts := events.filter(func(event: Dictionary) -> bool: return event.type == "blast")
	_check(blasts.all(func(event: Dictionary) -> bool: return event.lost[1] == 0), "The miss shot leaves the opponent untouched")
	_check(miss.rage[0] == Rules.SHOT_RAGE and miss.rage[1] == 0, "A missed shot still gives the shooter +10 rage")

	var hit := _duel()
	_resolve(hit, HIT)
	var lost := Rules.MAX_HP - hit.health[1]
	_check(hit.rage[0] == Rules.SHOT_RAGE and hit.rage[1] == floori(lost / float(Rules.RAGE_HP_PER_POINT)),
		"A hit gives +10 to the shooter and 1 point per 4 HP to the target")

	var volley := _duel()
	volley.use_item(Item.PLUS_TWO)
	_resolve(volley, MISS)
	_check(volley.rage[0] == Rules.SHOT_RAGE, "A +2 volley counts as one release")

	var capped := _duel()
	capped.rage[0] = Rules.MAX_RAGE - 4
	_resolve(capped, MISS)
	_check(capped.rage[0] == Rules.MAX_RAGE, "Shot rage stops at 100")

	var spent := _duel()
	spent.rage[0] = Rules.MAX_RAGE
	_check(spent.use_rage(), "A full bar arms rage")
	_resolve(spent, MISS)
	_check(spent.rage[0] == Rules.SHOT_RAGE, "A rage shot empties the bar first, then adds +10")

	var timed := _duel()
	timed.aim_ticks = 1
	timed.advance_aim_clock()
	_check(timed.rage[0] == 0, "A timeout gives no rage")

	var practice := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, true)
	_resolve(practice, MISS)
	_check(practice.rage[0] == 0, "Practice shots give no rage")

	var exclusive := _duel()
	exclusive.rage[0] = Rules.MAX_RAGE
	_check(exclusive.use_item(Item.TRIPLE) and not exclusive.can_use_rage()
		and exclusive.rage_block() == Rules.Block.CONFLICT and exclusive.rage_conflicts() == [Item.TRIPLE], "x3 blocks rage")
	var armed := _duel()
	armed.rage[0] = Rules.MAX_RAGE
	_check(armed.use_rage() and armed.rage[0] == 0, "SD-07 D1: Pow spends the whole bar the moment it is used")
	_check(not armed.use_rage() and armed.rage_armed and armed.rage_block() == Rules.Block.USED, "Pow cannot be cancelled")
	_check(armed.item_block(Item.TRIPLE) == Rules.Block.CONFLICT and armed.item_conflicts(Item.TRIPLE) == [Rules.BUFF_RAGE],
		"Armed rage locks x3")
	for item in [Item.FREEZE, Item.TELEPORT, Item.NUCLEAR]:
		_check(armed.item_block(item) == Rules.Block.CONFLICT, "Armed rage locks the ammo items")
	_check(armed.use_item(Item.PLUS_ONE) and armed.use_item(Item.DAMAGE_30),
		"SD-07 D2: +1 and damage items still go with Pow after it is armed")
	var passed := _duel()
	passed.rage[0] = Rules.MAX_RAGE
	passed.use_rage()
	_check(passed.pass_turn() and passed.rage[0] == Rules.PASS_RAGE, "D3: a pass after Pow keeps the bar spent")

	_check(_shots_to_full_rage(MISS) == 10, "Missing every shot fills rage on the 10th own shot")
	_check(_shots_to_full_rage(HIT) <= 2, "Trading direct hits fills rage within two own shots")


## Own shots seat 0 fires before its bar is full, with both seats repeating the same shot and HP reset each turn.
func _shots_to_full_rage(shot: Array) -> int:
	var state := _duel()
	var shots := 0
	for turn in range(40):
		state.health = PackedInt32Array([Rules.MAX_HP, Rules.MAX_HP])
		if state.active == 0:
			shots += 1
		_resolve(state, shot)
		if state.rage[0] == Rules.MAX_RAGE:
			return shots
	return -1



## SD-12 GM-7: walking spends 1 stamina per unit from the shared budget and never adds delay.
func _check_walking_stamina() -> void:
	var walker := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	var cap := walker.stamina_cap(0)
	_check(walker.walk_left() == cap, "A fresh turn can walk one unit per stamina point")
	for step in range(30):
		walker.move_active(-1)
	_check(walker.stamina[0] == cap - 30 and walker.walk_spent == 30, "Walking 30 units costs 30 stamina")
	_check(walker.pending_delay() == walker.turn_delay(0, 0), "Walking adds no delay")
	_check(walker.use_item(Item.PLUS_ONE) and walker.walk_left() == cap - 30 - Rules.ITEM_COSTS[Item.PLUS_ONE],
		"Items selected after walking use the stamina that is left")
	_check(walker.pending_delay() == walker.turn_delay(0, Rules.ITEM_COSTS[Item.PLUS_ONE]),
		"Only item stamina adds delay")
	_check(not walker.use_item(Item.TRIPLE) or walker.stamina[0] == cap - 30 - 220,
		"Items used after walking draw on what is left")

	var tired := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	tired.use_item(Item.PLUS_ONE)
	tired.use_item(Item.TRIPLE)
	var rest := tired.stamina[0]
	for step in range(rest + 10):
		tired.move_active(-1 if step < 60 else 1)
	_check(tired.stamina[0] == 0 and tired.walk_left() == 0.0 and not tired.can_move(), "Walking stops when stamina runs out")
	var stopped := tired.feet[0]
	tired.move_active(-1)
	_check(tired.facing[0] == -1.0 and tired.feet[0] == stopped and tired.stamina[0] == 0,
		"At zero stamina the fighter can turn without walking or spending stamina")
	tired.move_active(1)
	_check(tired.facing[0] == 1.0 and tired.feet[0] == stopped, "The fighter can turn both ways at zero stamina")
	_check(not tired.can_use_item(Item.DAMAGE_30), "No stamina left means no new item")
	_check(tired.item_spent() == Rules.ITEM_COSTS[Item.PLUS_ONE] + Rules.ITEM_COSTS[Item.TRIPLE]
		and tired.pending_delay() == tired.turn_delay(0, tired.item_spent()),
		"After walking out the budget, delay still counts only the items")

	var timed := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	timed.use_item(Item.PLUS_ONE)
	for step in range(20):
		timed.move_active(-1)
	timed.aim_ticks = 1
	timed.advance_aim_clock()
	_check(timed.delay[0] == timed.turn_delay(0, Rules.ITEM_COSTS[Item.PLUS_ONE]),
		"A timeout keeps the item's stamina in the delay and ignores walking")
	_check(timed.active == 1 and timed.walk_spent == 0 and timed.walk_left() == timed.stamina_cap(1),
		"The next seat starts with a full walking budget")

	var drill := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, true)
	_check(not drill.can_move(), "Practice keeps walking locked")

	# Arch: fighters spawn on the arch, walk up its slope (steps under MAX_CLIMB) and down again.
	var arch := _arch_duel(P1_OPENING_SEED)
	var half := Rules.FIGHTER_SIZE.x / 2.0
	var foot := Rules.FOOT_HALF_WIDTH
	for seat in range(2):
		var spot := arch.feet[seat]
		_check(spot.y == _arch_ground(spot.x, foot) and spot.y < ARCH_FLOOR_Y,
			"Arch seat %d stands on the arch" % (seat + 1))
	var start := arch.feet[0]
	for step in range(60):
		arch.move_active(1)
	_check(arch.feet[0].x == start.x + 60.0 and arch.feet[0].y < start.y,
		"Walking towards the apex climbs the arch")
	_check(arch.feet[0].y == _arch_ground(arch.feet[0].x, foot), "The climber stays on the arch surface under its centre")
	for step in range(60):
		arch.move_active(-1)
	_check(arch.feet[0] == start, "Walking back down returns to the same spot")

	# A ledge taller than MAX_CLIMB still blocks; one at the limit is climbed once the centre reaches it.
	for rise in [Rules.MAX_CLIMB, Rules.MAX_CLIMB + 2.0]:
		var ledge := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
		var feet := ledge.feet[0]
		ledge.terrain = [TEST_FLOOR, Rect2(feet.x + half + 0.5, feet.y - rise, 40, rise)]
		for step in half + 4.0:
			ledge.move_active(1)
		var climbed: bool = ledge.feet[0].y == feet.y - rise
		_check(climbed == (rise <= Rules.MAX_CLIMB),
			"A %d px ledge is %s" % [rise, "climbed" if rise <= Rules.MAX_CLIMB else "blocked"])


func _check_ground_contact() -> void:
	var state := _arch_duel(P1_OPENING_SEED)
	var left := state.ground_contact(0)
	var right := state.ground_contact(1)
	_check(left.get_rotation() < -0.15 and right.get_rotation() > 0.15,
		"Arch slopes tilt the combat hitbox with opposite signs")
	_check(absf(left.get_rotation() + right.get_rotation()) < 0.03,
		"Mirrored arch spawns have nearly equal slopes")
	for seat in 2:
		var contact := state.ground_contact(seat)
		for x in range(-13, 14):
			var bottom := contact * Vector2(x, 0)
			var gap := _arch_column_top(bottom.x) - bottom.y
			_check(gap >= -0.001 and gap < 2.0, "Hitbox bottom fits above the stepped surface")
	state.feet[1] = Vector2(Maps.WIDTH / 2.0, ARCH_APEX_Y)
	_check(is_zero_approx(state.ground_contact(1).get_rotation()), "The apex is flat")

	# A projectile over the downhill edge of the old upright footprint now meets the tilted body.
	var target := left * Vector2(-12, -39)
	_check(not state.fighter(0).has_point(target), "The shot reaches outside the upright footprint")
	_check(is_equal_approx(state._falloff(target, 0, 20.0), 1.0), "Blast falloff uses the tilted hitbox")
	state.wind = 0.0
	var launch := state.muzzle()
	state.fire(40.0, 0.65)
	_check(state.projectile.is_equal_approx(launch), "Shot launches at the world-space aim guide on a slope")
	state.flights[0].position = target - Vector2(5.0, 0.0)
	state.flights[0].velocity = Vector2(360, 0)
	for tick in 3:
		state.advance_shot()
	_check(state.has_impact and state.impact.x < state.fighter(0).position.x,
		"The projectile hits the tilted box outside the upright footprint")

	# A fresh cut changes the surface even if the fighter still has the same support height.
	state = _arch_duel(P1_OPENING_SEED)
	var before := state.feet[0]
	var cached := state.ground_contact(0)
	_check(state._cut_platform(Vector2(before.x - 23.0, before.y), 13.0 / Rules.CRATER_DEPTH_RATIO),
		"Cut 13 px deep under the downhill edge")
	var recut := state.ground_contact(0)
	_check(state.feet[0] == before and not recut.is_equal_approx(cached)
		and recut.is_equal_approx(state._sample_contact(before)) and recut.get_rotation() < 0.0,
		"A cut refreshes the cached slope from the probes left outside the hole, without moving the feet")
	var flat := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	_check(flat.ground_contact(0).is_equal_approx(Transform2D(0.0, flat.feet[0])),
		"Flat ground keeps the upright box and original origin")

	# Playtest 2026-12-14: crawling on the temple's 7 px stairs (about 41°) lay flat. Both mirrored flights tilt.
	var temple := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	for x in range(322, 442, 8):
		for side in 2:
			var probe_x: float = x if side == 0 else Maps.WIDTH - x
			temple.feet[0] = Vector2(probe_x, temple._ground_below(probe_x, -INF))
			var contact := temple.ground_contact(0)
			var degrees := rad_to_deg(contact.get_rotation()) * (1.0 if side == 0 else -1.0)
			_check(degrees > 30.0 and degrees < 50.0,
				"Temple stairs at x=%d tilt the body about 41° (got %.1f°)" % [probe_x, degrees])
			for t in range(-13, 14):
				var bottom := contact * Vector2(t, 0)
				for shape: Rect2 in temple.terrain:
					if shape.has_point(bottom - Vector2(0, 0.5)) and shape.position.y < bottom.y - 0.5:
						_check(false, "The tilted body at x=%d stays above the stairs" % probe_x)
						break


func _check_sloped_launch_point() -> void:
	var loadouts: Array[Dictionary] = [
		Economy.weapon_config({"outfit": "outfit_male_pilot", "weapon": "weapon_brick"}),
		Economy.weapon_config({"outfit": "outfit_male_wind_ninja", "weapon": "weapon_lightning"}),
	]
	var flat_offsets := [Vector2(15.0, -22.25), Vector2(29.0102, -14.7902)]
	for seat in 2:
		var state := _arch_duel(P1_OPENING_SEED, false, loadouts)
		state.active = seat
		var angle := state.ground_contact(seat).get_rotation()
		_check(absf(angle) > 0.15, "The launch fixture is on the arch slope")
		var flat: Vector2 = flat_offsets[seat]
		var direction: float = state.facing[seat]
		var expected: Vector2 = state.feet[seat] + Vector2(flat.x * direction, flat.y).rotated(angle)
		_check(state.muzzle().distance_to(expected) <= 0.01,
			"Seat %d mirrors the flat launch offset before rotating with the slope" % (seat + 1))
		state.fire(45.0, 0.45)
		_check(state.projectile.distance_to(expected) <= 0.01,
			"Seat %d fires from the rotated muzzle on the first frame" % (seat + 1))
		var repeat := _arch_duel(P1_OPENING_SEED, false, loadouts)
		repeat.active = seat
		repeat.fire(45.0, 0.45)
		for step in 8:
			state.advance_shot()
			repeat.advance_shot()
			_check(state.projectile == repeat.projectile, "The sloped launch trajectory is deterministic")
		var fallback := _arch_duel(P1_OPENING_SEED)
		fallback.active = seat
		_check(fallback.muzzle() == fallback.feet[seat] + Rules.MUZZLE_OFFSET * Vector2(direction, 1.0),
			"A weapon without a launch point keeps its horizontal offset on the slope")


## SD-12 GM-17: the gun angle is read from the body, so the body tilt adds to it, and the world angle is
## truncated to a whole degree the way DDTank41 sends it (`calcBombAngle`, `sendGameCMDShoot`).
func _check_slope_shot_angle() -> void:
	var state := _arch_duel(P1_OPENING_SEED)
	state.wind = 0.0
	for seat in 2:
		var tilt := rad_to_deg(state.ground_contact(seat).get_rotation())
		var direction: float = state.facing[seat]
		var expected := -float(int(tilt - 45.0)) if direction > 0.0 else float(int(tilt + 45.0 - 180.0)) + 180.0
		var shot := state.shot_angle(seat, 45.0, direction)
		_check(is_equal_approx(shot, expected), "Seat %d: 45° on a %.1f° tilt shoots at %s° (got %s)" % [seat + 1, tilt, expected, shot])
		_check(absf(shot - (45.0 - direction * tilt)) < 1.0, "Seat %d: the tilt adds to the gun angle" % (seat + 1))
	# Seat 1 stands on the left arch facing the slope up: the shot leaves steeper than the gun angle.
	_check(state.shot_angle(0, 45.0, state.facing[0]) > 45.0 if state.facing[0] * state.ground_contact(0).get_rotation() < 0.0
		else state.shot_angle(0, 45.0, state.facing[0]) < 45.0, "Facing uphill raises the shot, facing downhill lowers it")
	state.active = 0
	var speed := Rules.launch_speed(0.5)
	state.fire(45.0, 0.5)
	var velocity: Vector2 = state.flights[0].velocity
	var expected_velocity := Rules._launch_velocity(state.shot_angle(0, 45.0, state.facing[0]), speed, state.facing[0])
	_check(velocity == expected_velocity, "The shell leaves along the tilted shot angle (%s, expected %s)" % [velocity, expected_velocity])
	var flat := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	_check(is_zero_approx(flat.ground_contact(0).get_rotation()) and flat.shot_angle(0, 45.0, 1.0) == 45.0
		and flat.shot_angle(0, 45.0, -1.0) == 45.0, "On flat ground the shot angle is the gun angle")


## SD-13 LV-2: each seat starts at the max_hp of its config; a config without one uses the Fair value.
func _check_seat_hp() -> void:
	var loadouts: Array[Dictionary] = [{"max_hp": 527}, {"max_hp": 2450}]
	var levelled := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, loadouts)
	_check(levelled.max_hp == PackedInt32Array([527, 2450]) and levelled.health == levelled.max_hp,
		"Seats start full at their own max HP")
	levelled.wind = 0.0
	_resolve(levelled, HIT)
	_check(levelled.health[1] == 2450 - roundi(Rules.BASE_DAMAGE), "Damage comes off the seat's own max HP")
	_check(levelled.damage_dealt[0] == roundi(Rules.BASE_DAMAGE) and levelled.damage_dealt[1] == 0,
		"Damage dealt to the opponent is counted per seat for experience")
	var fair := _duel()
	_check(fair.max_hp == PackedInt32Array([Rules.MAX_HP, Rules.MAX_HP]), "Configs without max_hp play the Fair 1000 HP")
	var drill := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, true)
	drill.health[1] = 10
	drill.reset_target()
	_check(drill.health[1] == Rules.MAX_HP, "The practice target resets to its own max HP")


## A duel on the default map whose P1 config carries the given crit fields, with no wind.
func _crit_duel(p1: Dictionary, practice := false) -> Rules:
	var loadouts: Array[Dictionary] = [p1, {}]
	var state := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, practice, true, 0, 0, loadouts)
	state.wind = 0.0
	return state


func _direct_blast(state: Rules, target: int) -> Dictionary:
	state._apply_blast(state.fighter(target).get_center(), 1.0, Rules.Ammo.NORMAL)
	var blasts := state.take_events().filter(func(event: Dictionary) -> bool: return event.type == "blast")
	return blasts.back()


func _check_crit() -> void:
	# GM-9.4 (ratio model with an 8% floor, 2026-12-04): chance weighs luck against the shooter's attack, multiplier follows luck alone, no luck cap.
	_check(is_equal_approx(Rules.crit_chance(100, 100), 0.19) and is_equal_approx(Rules.crit_chance(400, 100), 0.256)
		and is_equal_approx(Rules.crit_multiplier(400), 1.6),
		"Luck equal to attack gives 19%; luck 400 gives x1.60")
	_check(Rules.crit_chance(100, 400) < Rules.crit_chance(100, 200) and Rules.crit_chance(100, 200) < Rules.crit_chance(100, 100)
		and is_equal_approx(Rules.crit_chance(100, 400), 0.124), "More attack needs more luck for the same chance")
	_check(is_equal_approx(Rules.crit_chance(50, 10), Rules.crit_chance(50, 100)) and is_equal_approx(Rules.crit_chance(50, 100), 0.08 + 0.22 * 50.0 / 150.0),
		"Attack below 100 counts as 100")
	_check(is_equal_approx(Rules.crit_chance(0, 300), Rules.CRIT_CHANCE_FLOOR) and is_equal_approx(Rules.crit_chance(-5, 300), Rules.CRIT_CHANCE_FLOOR),
		"Zero or negative luck still crits at the floor")
	var heavy := Economy.weapon_combat({"items": []}, {"weapon": "weapon_cannon"})
	var light := Economy.weapon_combat({"items": []}, {"weapon": "weapon_lightning"})
	_check(heavy.crit >= Rules.CRIT_CHANCE_FLOOR and light.crit < Rules.CRIT_CHANCE_SCALE and light.crit > heavy.crit
		and light.crit - heavy.crit < 0.20, "Stock weapons all crit between the floor and the ceiling, the Critical line only a little higher")
	_check(Rules.crit_chance(5000, 100) > Rules.crit_chance(800, 100) and Rules.crit_chance(5000, 100) < Rules.CRIT_CHANCE_SCALE
		and Rules.crit_multiplier(5000) > Rules.crit_multiplier(800) and Rules.crit_multiplier(5000) < 1.8,
		"Luck has no cap and both curves stay bounded")
	var lucky := Economy.weapon_combat({"items": [], "admin_stats": {"luck": 5000}}, {"weapon": "weapon_grenade"})
	_check(lucky.luck > 5000 and is_equal_approx(lucky.crit, Rules.crit_chance(lucky.luck, 44))
		and is_equal_approx(lucky.crit_mult, Rules.crit_multiplier(lucky.luck)),
		"Seat configs carry the uncapped luck into the critical fields")

	var always := {"crit": 1.0, "crit_mult": 1.6}
	var hit := _crit_duel(always)
	var event := _direct_blast(hit, 1)
	_check(event.crit == [false, true] and hit.health[1] == Rules.MAX_HP - 352,
		"A critical direct hit at luck 400 takes 220 x 1.60 = 352 HP and flags the target seat")
	_check(hit.rage[1] == floori(352 / float(Rules.RAGE_HP_PER_POINT)), "The target gains rage from the whole critical damage")

	var stacked := _crit_duel({"crit": 1.0, "crit_mult": 1.6, "pow": 1.64})
	stacked.damage_items = [Item.DAMAGE_30]
	stacked.rage_armed = true
	_direct_blast(stacked, 1)
	var product := (1.0 + 0.3) * 1.64 * 1.6
	_check(product > 2.5 and stacked.health[1] == Rules.MAX_HP - roundi(Rules.BASE_DAMAGE * product),
		"+30%, Pow and a critical hit multiply past the old x2.5 cap (GM-9.2: no cap, like DDTank41)")

	var shielded := _crit_duel(always)
	shielded.guarding[1] = true
	_direct_blast(shielded, 1)
	_check(shielded.health[1] == Rules.MAX_HP - 176, "Shield halves the critical damage too")

	# GM-9.5: luck stays in play for self-hits, practice and the Fair room.
	var own := _crit_duel(always)
	event = _direct_blast(own, 0)
	_check(event.crit == [true, false] and own.health[0] == Rules.MAX_HP - 352,
		"A self-hit can land a critical hit with the shooter's luck")

	# Playtest 2026-12-14: a self-hit never kills, like DDTank41 (Player.TakeDamage caps at blood − 1).
	var last := _crit_duel({})
	last.health[0] = 1
	last.health[1] = 1
	last.feet[1] = last.feet[0] + Vector2(16, 0)
	event = _direct_blast(last, 0)
	_check(last.health == PackedInt32Array([1, 0]) and event.lost[0] == 0 and event.lost[1] == 1,
		"One blast on both seats at 1 HP spares the shooter and takes the opponent")
	last._end_volley()
	_check(last.phase == Rules.Phase.FINISHED and last.winner == 0 and last.finish_reason == "ko",
		"The reported 1 HP case is a win for the shooter, not a draw")
	var low := _crit_duel({})
	low.health[0] = 100
	_direct_blast(low, 0)
	_check(low.health[0] == 1, "A self-hit deeper than the HP left stops at 1 HP")
	var drill := _crit_duel(always, true)
	event = _direct_blast(drill, 1)
	_check(event.crit == [false, true] and drill.health[1] == Rules.MAX_HP - 352, "Practice shots can land critical hits")
	var fair := _crit_duel({})
	_check(is_equal_approx(fair.weapons[0].crit, Rules.crit_chance(Rules.FAIR_LUCK, Rules.FAIR_ATTACK))
		and is_equal_approx(fair.weapons[1].crit_mult, Rules.crit_multiplier(Rules.FAIR_LUCK)),
		"Configs without crit (Fair room) play at the standard luck")
	var never := _crit_duel({"crit": 0.0})
	event = _direct_blast(never, 1)
	_check(event.crit == [false, false], "A seat with zero critical chance never lands one")

	# GM-9.1: plain random per bullet, reproducible by seed and separate from the wind stream.
	var first := _crit_duel({"crit": 0.25, "crit_mult": 1.6})
	var second := _crit_duel({"crit": 0.25, "crit_mult": 1.6})
	var plain := _crit_duel({"crit": 0.0})
	var rolls := [[], []]
	var winds := [[], []]
	var crits := 0
	for pick in 400:
		for pair in [[first, 0], [second, 1]]:
			var state: Rules = pair[0]
			state.health[1] = Rules.MAX_HP
			rolls[pair[1]].append(_direct_blast(state, 1).crit[1])
		plain.health[1] = Rules.MAX_HP
		_direct_blast(plain, 1)
		if pick < 20:
			first._roll_wind()
			plain._roll_wind()
			winds[0].append(first.wind)
			winds[1].append(plain.wind)
		crits += 1 if rolls[0].back() else 0
	_check(rolls[0] == rolls[1], "The same seed lands the same critical hits")
	_check(winds[0] == winds[1], "Critical draws never change the wind sequence")
	_check(crits > 70 and crits < 130, "A 25%% chance lands about one bullet in four (%d of 400)" % crits)
	var critical_seats: Array[Dictionary] = [{"crit": 0.25}, {}]
	var opening := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP, false, true, 0, 0, critical_seats)
	_check(opening.active == _duel().active, "Critical chance never changes who opens the match")


## SD-11 HK-2: the buffs a shot carried stay readable for both seats while it flies and clear at the turn change.
func _check_shot_buffs() -> void:
	var state := _duel()
	state.rage[0] = Rules.MAX_RAGE
	state.use_item(Item.PLUS_TWO)
	state.use_skill(Rules.Skill.GUARD)
	state.use_rage()
	_check(state.shot_buffs.is_empty(), "Choosing buffs does not lock them before the shot")
	state.fire(MISS[0], MISS[1])
	_check(Array(state.shot_buffs) == [Item.PLUS_TWO, Rules.BUFF_GUARD, Rules.BUFF_RAGE],
		"Firing locks +2, Guard and Rage in that order")
	_check(not state.rage_armed or state.shot_buffs.has(Rules.BUFF_RAGE), "Rage stays in the locked list")
	var shooter := state.active
	while state.phase == Rules.Phase.FLIGHT:
		state.advance_shot()
		if state.active == shooter and state.phase == Rules.Phase.FLIGHT:
			_check(state.shot_buffs.size() == 3, "The locked buffs hold through the whole volley")
	_check(state.shot_buffs.is_empty(), "The locked buffs clear when the turn passes")

	var plain := _duel()
	plain.use_item(Item.DAMAGE_50)
	plain.fire(MISS[0], MISS[1])
	_check(Array(plain.shot_buffs) == [Item.DAMAGE_50], "A single damage item is locked alone")
	var passing := _duel()
	passing.use_item(Item.DAMAGE_50)
	passing.pass_turn()
	_check(passing.shot_buffs.is_empty(), "A pass locks nothing")


## A weapon with `crater_depth` digs a shallow trapezoid: mouth 56, floor 75% of it (42), depth 24, mouth a third
## of the depth above the blast point. Slanted walls; a circle weapon (depth 0) keeps its round hole.
func _test_trapezoid_crater() -> void:
	var state := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	state.terrain = [Rect2(0.0, 300.0, 1440.0, 200.0)]
	_check(state._cut_platform(Vector2(700.0, 308.0), 28.0, 24.0), "A trapezoid cut changes the terrain")
	_check(state.craters.back() == Vector4(700.0, 308.0, 28.0, 24.0), "The hole is recorded with its depth")
	_check(not _solid(state, Vector2(700.0, 310.0)), "Hole centre near the mouth is empty")
	_check(not _solid(state, Vector2(700.0, 322.0)), "Hole centre near the floor is empty")
	_check(_solid(state, Vector2(700.0, 326.0)), "Below the 24 px depth the ground stays")
	_check(not _solid(state, Vector2(674.0, 302.0)) and not _solid(state, Vector2(726.0, 302.0)),
		"The mouth is 56 wide at the top")
	_check(_solid(state, Vector2(670.0, 302.0)) and _solid(state, Vector2(730.0, 302.0)),
		"Outside the mouth stays solid")
	_check(_solid(state, Vector2(674.0, 322.0)) and _solid(state, Vector2(726.0, 322.0)),
		"The floor is narrower than the mouth (42)")
	_check(not _solid(state, Vector2(682.0, 322.0)) and not _solid(state, Vector2(718.0, 322.0)),
		"The floor still opens 42 wide")
	var round := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	round.terrain = [Rect2(0.0, 300.0, 1440.0, 200.0)]
	round._cut_platform(Vector2(700.0, 300.0), 28.0)
	_check(round.craters.back().w == 0.0 and not _solid(round, Vector2(700.0, 321.0)),
		"Without a depth the hole is the shared half ellipse")
	_test_shallow_crater()


## GM-16: a round hole keeps its width but is only CRATER_DEPTH_RATIO (0.8) of the radius deep, like DDTank41's
## flattened crater masks; a fighter standing on it drops by that depth, not the full radius.
func _test_shallow_crater() -> void:
	_check(is_equal_approx(Rules.CRATER_DEPTH_RATIO, 0.8), "Round holes are 0.8 of the radius deep")
	var state := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	state.terrain = [Rect2(0.0, 300.0, 1440.0, 200.0)]
	state._cut_platform(Vector2(700.0, 300.0), 24.0)
	_check(not _solid(state, Vector2(700.0, 318.0)), "A 24 px hole is open 18 px down")
	_check(_solid(state, Vector2(700.0, 320.5)), "A 24 px hole stops near 19 px, not 24")
	_check(not _solid(state, Vector2(678.0, 301.0)) and not _solid(state, Vector2(722.0, 301.0)),
		"The hole still opens 48 wide at the surface")
	_check(_solid(state, Vector2(673.0, 301.0)) and _solid(state, Vector2(727.0, 301.0)),
		"Outside the 48 px mouth stays solid")
	var standing := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	standing.terrain = [Rect2(0.0, 300.0, 1440.0, 200.0)]
	standing.feet[0] = Vector2(700.0, 300.0)
	standing._settle(0)
	var before := standing.feet[0].y
	standing._cut_platform(Vector2(700.0, 300.0), 24.0)
	var drop := standing.feet[0].y - before
	_check(drop > 15.0 and drop < 20.0, "A fighter in a 24 px hole sinks about 19 px, got %.1f" % drop)


func _solid(state: Rules, point: Vector2) -> bool:
	for shape: Rect2 in state.terrain:
		if shape.has_point(point):
			return true
	return false


## MB-21: a launch point inside the shooter's own HITBOX hits the shooter on the first step (the kneeling
## release once sat at x 13.25 < 14). Every hand weapon must launch from outside it, on every map, from
## both seats, for bodies with and without the kneeling pose.
func _check_launch_clears_own_hitbox() -> void:
	var weapons := ["weapon_brick", "weapon_minotaur", "weapon_boomerang", "weapon_cannon", "weapon_grenade",
		"weapon_lightning"]
	for outfit: String in ["outfit_male_pilot", "outfit_male_wind_ninja"]:
		for weapon: String in weapons:
			var config := Economy.weapon_config({"outfit": outfit, "weapon": weapon})
			var point: Array = config.get("launch_point", [])
			if point.size() != 2:
				continue
			var local := Vector2(point[0], point[1])
			_check(not Rules.HITBOX.grow(0.5).has_point(local),
				"%s %s launches outside its own hitbox (%s)" % [outfit, weapon, local])
			for map: int in Maps.Id.values():
				for seat in 2:
					var state := Rules.new(P1_OPENING_SEED, map, false, true, 0, 0, [config, config.duplicate(true)])
					state.active = seat
					var health: int = state.health[seat]
					state.fire(45.0, 0.6)
					for step in 6:
						state.advance_shot()
					_check(state.health[seat] == health,
						"%s %s does not hit its own thrower on map %d seat %d" % [outfit, weapon, map, seat + 1])


## SD-07 reward balloon: spawn chance and spot, pickup by a bullet passing through, free item use.
func _check_reward_balloon() -> void:
	# Spawn only after a turn that dealt damage, on a valid point of that volley's path.
	var spawned := 0
	var misses_spawned := 0
	for seed_value in range(1, 41):
		var state := Rules.new(seed_value, Maps.DEFAULT_MAP)
		for config in state.weapons:
			config.crit = 0.0
		var shooter := state.active
		var events := _resolve(state, HIT)
		var dealt := state.damage_dealt[shooter] > 0
		if _count(events, "balloon_spawn") > 0:
			_check(dealt, "A balloon floats only after a turn that dealt damage")
			_check(state.has_balloon() and state.balloon_spot_ok(state.balloon), "The balloon sits on a valid spot")
			spawned += 1
		var missed := Rules.new(seed_value, Maps.DEFAULT_MAP)
		_resolve(missed, MISS)
		if missed.has_balloon():
			misses_spawned += 1
	_check(misses_spawned == 0, "A volley with no damage never floats a balloon")
	_check(spawned > 4 and spawned < 26, "About 35%% of damaging turns float a balloon (got %d of 40)" % spawned)

	# Spot rules: 120 px from fighters, 60 px above ground, never inside terrain.
	var spot_state := _duel()
	_check(not spot_state.balloon_spot_ok(spot_state.fighter(0).get_center() + Vector2(0, -60)), "No balloon next to a fighter")
	_check(not spot_state.balloon_spot_ok(Vector2(480, Maps.HEIGHT - 5)), "No balloon at the bottom edge")
	for shape: Rect2 in spot_state.terrain:
		_check(not spot_state.balloon_spot_ok(shape.get_center()), "No balloon inside terrain")
		break

	# A bullet flying through the box picks it and flies on to the same blast.
	var reference := _duel()
	reference.fire(HIT[0], HIT[1])
	for step in 12:
		reference.advance_shot()
	var on_path: Vector2 = reference.flights[0].position
	var plain := _duel()
	var plain_events := _resolve(plain, HIT)
	var state := _duel()
	var shooter := state.active
	state.balloon = on_path
	var events := _resolve(state, HIT)
	var picks := events.filter(func(event: Dictionary) -> bool: return event.type == "balloon_pickup")
	_check(picks.size() == 1 and picks[0].player == shooter, "A bullet through the box picks the balloon")
	_check(not state.has_balloon() and state.free_item[shooter] in Rules.BALLOON_REWARDS,
		"The shooter holds one free item from the reward table")
	var blast_a := plain_events.filter(func(event: Dictionary) -> bool: return event.type == "blast")
	var blast_b := events.filter(func(event: Dictionary) -> bool: return event.type == "blast")
	_check(blast_a.size() == blast_b.size() and blast_a[0].point == blast_b[0].point,
		"The bullet keeps its path after the pickup")

	# Freeze and Teleport shells fly through without picking it.
	var frozen := _duel()
	frozen.balloon = on_path
	frozen.use_item(Item.FREEZE)
	_resolve(frozen, HIT)
	_check(frozen.has_balloon(), "A Freeze shell does not pick the balloon")

	# Free use: no stamina, no delay, held until used and spent the moment it is used (SD-07 D4).
	var free := _duel()
	var seat := free.active
	free.free_item[seat] = Item.PLUS_TWO
	_check(free.item_cost(Item.PLUS_TWO) == 0 and free.item_cost(Item.PLUS_ONE) == Rules.ITEM_COSTS[Item.PLUS_ONE],
		"Only the rewarded item is free")
	_check(free.use_item(Item.PLUS_TWO) and free.stamina[seat] == Rules.MAX_STAMINA and free.item_spent() == 0,
		"The free item costs no stamina")
	_check(_count(free.take_events(), "free_item_used") == 1 and free.free_item[seat] == -1, "Using the free item spends it")
	_check(free.use_item(Item.PLUS_TWO) and free.stamina[seat] == Rules.MAX_STAMINA - Rules.ITEM_COSTS[Item.PLUS_TWO]
		and free.extra_shots == 4, "D7b: a second +2 pays the full cost")
	var held := _duel()
	held.free_item[seat] = Item.PLUS_TWO
	held.pass_turn()
	_check(held.free_item[seat] == Item.PLUS_TWO, "An unused free item stays through a pass")
	while held.active != seat:
		_resolve(held, MISS)
	held.stamina[seat] = 10
	_check(held.use_item(Item.PLUS_TWO), "The free item works even with little stamina left")

	var damage := _duel()
	damage.free_item[damage.active] = Item.DAMAGE_30
	damage.stamina[damage.active] = 0
	_check(damage.can_use_item(Item.DAMAGE_30) and not damage.can_use_item(Item.DAMAGE_20),
		"A free damage item needs no stamina")

	# Practice and rooms without items never float a balloon.
	for seed_value in range(1, 21):
		var practice := Rules.new(seed_value, Maps.DEFAULT_MAP, true)
		_resolve(practice, HIT)
		var no_items := Rules.new(seed_value, Maps.DEFAULT_MAP, false, false)
		_resolve(no_items, HIT)
		_check(not practice.has_balloon() and not no_items.has_balloon(), "No balloon in practice or without items")


## Playtest 2026-12-14: fighters walk through each other like DDTank41 (GameLiving.getNextWalkPoint
## checks only terrain and map edges) and may share the same x at the field edge.
func _check_walk_through() -> void:
	var weapon: Dictionary = _duel().weapons[0]
	var floor_y := TEST_FLOOR.position.y
	var right := _fall_duel([TEST_FLOOR], Vector2(300, floor_y), Vector2(340, floor_y), weapon)
	for step in 100:
		right.move_active(1)
	_check(is_equal_approx(right.feet[0].x, 400.0) and is_equal_approx(right.feet[1].x, 340.0),
		"P1 walks right through P2 without pushing them")
	var left := _fall_duel([TEST_FLOOR], Vector2(300, floor_y), Vector2(340, floor_y), weapon)
	left.active = 1
	for step in 100:
		left.move_active(-1)
	_check(is_equal_approx(left.feet[1].x, 240.0) and is_equal_approx(left.feet[0].x, 300.0),
		"P2 walks left through P1 without pushing them")
	var edge_x := Maps.WIDTH - Rules.FIGHTER_SIZE.x / 2.0
	var edge := _fall_duel([TEST_FLOOR], Vector2(edge_x - 60.0, floor_y), Vector2(edge_x, floor_y), weapon)
	for step in 100:
		edge.move_active(1)
	_check(is_equal_approx(edge.feet[0].x, edge_x) and edge.fighter(0).intersects(edge.fighter(1)),
		"At the field edge both fighters can stand on the same x")


## Walk a seat on a real map from start_x in direction for up to steps px or until it stops;
## returns [lowest y reached, final feet].
func _walk_until_stopped(state: Rules, start_x: float, direction: int, steps := 120) -> Array:
	state.active = 0
	state.stamina[0] = 9999
	state.feet[0] = Vector2(start_x, state._ground_below(start_x, -INF))
	var lowest := state.feet[0].y
	for step in steps:
		var before := state.feet[0]
		state.move_active(direction)
		lowest = maxf(lowest, state.feet[0].y)
		if state.feet[0] == before:
			break
	return [lowest, state.feet[0]]


## Playtest 2026-12-14: fighters stand on the ground under their centre like DDTank41, so they walk down into
## craters instead of hanging over them on the last column under the body side; bottomless car gaps still bridge.
func _check_walk_over_holes() -> void:
	for direction in [1, -1]:
		var start := 150.0 if direction > 0 else 270.0
		var small := Rules.new(P1_OPENING_SEED, Maps.Id.WIND_TEMPLE)
		small._cut_platform(Vector2(210, 470), 17.0)
		var bottom := small._ground_below(210.0, 470.0)
		var crossed := _walk_until_stopped(small, start, direction)
		_check(is_equal_approx(crossed[0], bottom) and crossed[1].y == 470.0 and absf(crossed[1].x - 210.0) > 50.0,
			"A shallow crater is walked down to its bottom and out again (direction %d)" % direction)

		var deep := Rules.new(P1_OPENING_SEED, Maps.Id.WIND_TEMPLE)
		deep._cut_platform(Vector2(210, 470), 47.0)
		var trapped := _walk_until_stopped(deep, start, direction)
		var stop: Vector2 = trapped[1]
		_check(trapped[0] >= deep._ground_below(210.0, 470.0) and stop.y > 470.0
			and not deep._body_blocked(stop) and absf(stop.x - 210.0) < 47.0,
			"A deep crater is walked down to its floor; its steep far wall stops the body without overlap (direction %d)"
			% direction)

	var dropped := Rules.new(P1_OPENING_SEED, Maps.Id.WIND_TEMPLE)
	dropped.feet[0] = Vector2(210, 470)
	dropped._cut_platform(Vector2(210, 470), 10.0)
	_check(dropped.feet[0].y > 470.0 and dropped.feet[0].y == dropped._ground_below(210.0, 470.0),
		"A crater narrower than the body under the centre drops the feet into it")

	var train := Rules.new(P1_OPENING_SEED, Maps.Id.SKYTRAIN)
	var bridged := _walk_until_stopped(train, 240.0, 1)
	_check(bridged[0] == 610.0 and bridged[1].x > 312.0 and not train.fallen[0],
		"The bottomless 20 px gap between two cars is bridged by the whole body")
