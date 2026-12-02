extends RefCounted

enum Phase { AIM, FLIGHT, FINISHED }
enum Skill { BOOST, GUARD }

const Maps = preload("res://battle/duel_map.gd")

const STEP := 1.0 / 60.0
const WIDTH := Maps.WIDTH
const FIGHTER_SIZE := Vector2(28, 42)
const MUZZLE_OFFSET := Vector2(22, -37)
const BLAST_RADIUS := 82.0
const MAX_HP := 100
const MIN_ANGLE := 15.0
const MAX_ANGLE := 80.0
const MAX_STAMINA := 100
const STAMINA_RECOVERY := 25
const SKILL_COSTS := [40, 35]
const MAX_RAGE := 100
const RAGE_PER_HP_LOST := 2
const RAGE_DAMAGE_MULTIPLIER := 1.2

var map_id: Maps.Id
var terrain: Array
var health := PackedInt32Array([MAX_HP, MAX_HP])
var stamina := PackedInt32Array([MAX_STAMINA, MAX_STAMINA])
var guarding := [false, false]
var boosted := false
var rage := PackedInt32Array([0, 0])
var rage_armed := false
var active := 0
var winner := -1
var turn := 1
var wind := 0.0
var phase := Phase.AIM
var projectile := Vector2.ZERO
var impact := Vector2.ZERO
var has_impact := false
var practice := false
var skills_enabled := true
var shots := 0
var hits := 0
var shots_to_break := 0
var _velocity := Vector2.ZERO
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int, selected_map := Maps.Id.ROOFTOP, practice_mode := false) -> void:
	map_id = selected_map
	terrain = Maps.terrain(map_id)
	practice = practice_mode
	skills_enabled = not practice_mode
	_rng.seed = seed_value
	_roll_wind()


func fighter(index: int) -> Rect2:
	var feet := Maps.spawn(map_id, index)
	return Rect2(feet - Vector2(FIGHTER_SIZE.x / 2.0, FIGHTER_SIZE.y), FIGHTER_SIZE)


func muzzle() -> Vector2:
	var direction := 1.0 if active == 0 else -1.0
	var bounds := fighter(active)
	return Vector2(bounds.get_center().x, bounds.end.y) + MUZZLE_OFFSET * Vector2(direction, 1.0)


func can_use_skill(skill: int) -> bool:
	if not skills_enabled or phase != Phase.AIM or skill < 0 or skill >= SKILL_COSTS.size():
		return false
	if practice and skill == Skill.GUARD:
		return false
	if stamina[active] < SKILL_COSTS[skill]:
		return false
	if skill == Skill.BOOST and rage_armed:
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
	return not practice and phase == Phase.AIM and not boosted and rage[active] == MAX_RAGE


func toggle_rage() -> bool:
	if not can_toggle_rage():
		return false
	rage_armed = not rage_armed
	return true


func fire(angle: float, power: float) -> void:
	if phase != Phase.AIM:
		return
	var direction := 1.0 if active == 0 else -1.0
	var radians := deg_to_rad(clampf(angle, MIN_ANGLE, MAX_ANGLE))
	projectile = muzzle()
	var speed := lerpf(170.0, 760.0, clampf(power, 0.0, 1.0))
	_velocity = Vector2(direction * cos(radians), -sin(radians)) * speed
	has_impact = false
	if practice:
		shots += 1
	if rage_armed:
		rage[active] = 0
	phase = Phase.FLIGHT


func advance_shot() -> void:
	if phase != Phase.FLIGHT:
		return
	_velocity += Vector2(wind, 560.0) * STEP
	var next := projectile + _velocity * STEP
	var hit_distance := INF
	for shape: Rect2 in terrain:
		var hit := _segment_entry(projectile, next, shape)
		hit_distance = minf(hit_distance, hit)
	for index in range(2):
		hit_distance = minf(hit_distance, _segment_entry(projectile, next, fighter(index)))
	if hit_distance <= 1.0:
		_resolve_hit(projectile.lerp(next, hit_distance))
	elif next.x < 0.0 or next.x > WIDTH or next.y > Maps.HEIGHT:
		_end_shot()
	else:
		projectile = next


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


func _resolve_hit(point: Vector2) -> void:
	impact = point
	has_impact = true
	for index in range(health.size()):
		if practice and index == active:
			continue
		var bounds := fighter(index)
		var closest := point.clamp(bounds.position, bounds.end)
		var falloff := 1.0 - point.distance_to(closest) / BLAST_RADIUS
		var damage := 60.0 * maxf(falloff, 0.0)
		if boosted and index != active:
			damage *= 1.3
		if rage_armed and index != active:
			damage *= RAGE_DAMAGE_MULTIPLIER
		if guarding[index]:
			damage *= 0.5
		if practice and roundi(damage) > 0:
			hits += 1
		var lost_hp := mini(health[index], roundi(damage))
		health[index] -= lost_hp
		if not practice and index != active:
			rage[index] = mini(MAX_RAGE, rage[index] + lost_hp * RAGE_PER_HP_LOST)
	boosted = false
	rage_armed = false
	if practice:
		if health[1] == 0 and shots_to_break == 0:
			shots_to_break = shots
		_end_shot()
		return
	if health[0] == 0 or health[1] == 0:
		phase = Phase.FINISHED
		if health[0] != health[1]:
			winner = 0 if health[0] > 0 else 1
		return
	_next_turn()


## Practice: bring the target back to full HP, clear the counters and roll a new wind.
func reset_target() -> void:
	if not practice:
		return
	health[1] = MAX_HP
	stamina[0] = MAX_STAMINA
	boosted = false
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


## Practice: toggle skills. Changing the setting refills stamina and drops an armed boost.
func set_skills_enabled(enabled: bool) -> void:
	if not practice or phase != Phase.AIM:
		return
	skills_enabled = enabled
	stamina[0] = MAX_STAMINA
	boosted = false


func _end_shot() -> void:
	if not practice:
		_next_turn()
		return
	boosted = false
	stamina[active] = mini(MAX_STAMINA, stamina[active] + STAMINA_RECOVERY)
	phase = Phase.AIM


func _next_turn() -> void:
	active = 1 - active
	boosted = false
	rage_armed = false
	guarding[active] = false
	stamina[active] = mini(MAX_STAMINA, stamina[active] + STAMINA_RECOVERY)
	turn += 1
	_roll_wind()
	phase = Phase.AIM


func _roll_wind() -> void:
	wind = _rng.randi_range(-3, 3) * 15.0
