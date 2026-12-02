extends RefCounted

enum Phase { AIM, FLIGHT, FINISHED }

const STEP := 1.0 / 60.0
const WIDTH := 960.0
const FLOOR_Y := 428.0
const COVER := Rect2(436, 330, 88, 98)
const FIGHTER_SIZE := Vector2(28, 42)
const BLAST_RADIUS := 82.0
const MAX_HP := 100

var health := PackedInt32Array([MAX_HP, MAX_HP])
var active := 0
var winner := -1
var turn := 1
var wind := 0.0
var phase := Phase.AIM
var projectile := Vector2.ZERO
var impact := Vector2.ZERO
var has_impact := false
var _velocity := Vector2.ZERO
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int) -> void:
	_rng.seed = seed_value
	_roll_wind()


func fighter(index: int) -> Rect2:
	var x := 150.0 if index == 0 else 810.0
	return Rect2(Vector2(x - FIGHTER_SIZE.x / 2.0, FLOOR_Y - FIGHTER_SIZE.y), FIGHTER_SIZE)


func muzzle() -> Vector2:
	var direction := 1.0 if active == 0 else -1.0
	return fighter(active).get_center() + Vector2(direction * 22.0, -16.0)


func fire(angle: float, power: float) -> void:
	if phase != Phase.AIM:
		return
	var direction := 1.0 if active == 0 else -1.0
	var radians := deg_to_rad(clampf(angle, 15.0, 80.0))
	projectile = muzzle()
	var speed := lerpf(170.0, 760.0, clampf(power, 0.0, 1.0))
	_velocity = Vector2(direction * cos(radians), -sin(radians)) * speed
	has_impact = false
	phase = Phase.FLIGHT


func advance_shot() -> void:
	if phase != Phase.FLIGHT:
		return
	_velocity += Vector2(wind, 560.0) * STEP
	var next := projectile + _velocity * STEP
	var hit_distance := INF
	var collision_shapes := [
		Rect2(0, FLOOR_Y, WIDTH, 112), COVER, fighter(0), fighter(1)
	]
	for shape: Rect2 in collision_shapes:
		var hit := _segment_entry(projectile, next, shape)
		hit_distance = minf(hit_distance, hit)
	if hit_distance <= 1.0:
		_resolve_hit(projectile.lerp(next, hit_distance))
	elif next.x < 0.0 or next.x > WIDTH or next.y > 540.0:
		_next_turn()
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
		var bounds := fighter(index)
		var closest := point.clamp(bounds.position, bounds.end)
		var falloff := 1.0 - point.distance_to(closest) / BLAST_RADIUS
		health[index] = maxi(0, health[index] - roundi(60.0 * maxf(falloff, 0.0)))
	if health[0] == 0 or health[1] == 0:
		phase = Phase.FINISHED
		if health[0] != health[1]:
			winner = 0 if health[0] > 0 else 1
		return
	_next_turn()


func _next_turn() -> void:
	active = 1 - active
	turn += 1
	_roll_wind()
	phase = Phase.AIM


func _roll_wind() -> void:
	wind = _rng.randi_range(-3, 3) * 15.0
