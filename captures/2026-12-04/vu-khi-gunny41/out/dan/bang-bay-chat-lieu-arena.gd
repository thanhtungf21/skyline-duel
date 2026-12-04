extends "res://battle/arena.gd"
## Preview only: Freeze (ice block) and Teleport (paper plane) shots, ice body and thaw/landing marks.
## Draws only Freeze/Teleport flights inside the field; every other flight, the off-field marker and
## other ammo trails stay with the production _draw_projectile.

var preview_ice: ImageTexture
var preview_wind: ImageTexture
## Flights this preview drew in the last frame, for the check scripts.
var preview_drawn := 0
var preview_effects: Array[Dictionary] = []
var preview_log: Array[String] = []
var observed_events: Array[Dictionary] = []
var fixture_shapes: Array[Rect2] = []

const EFFECT_TIME := 0.4
## Ice block reaches the head of the chibi (the P badge sits at -52/-64 from the feet).
const ICE_HEIGHT := 67.0


func _is_preview_ammo(ammo: int) -> bool:
	return ammo == MatchRules.Ammo.FREEZE or ammo == MatchRules.Ammo.TELEPORT


func _draw_projectile() -> void:
	var field := _field()
	var own: Array[Dictionary] = []
	var rest: Array[Dictionary] = []
	for flight in match_state.flights:
		if _is_preview_ammo(flight.ammo) and field.has_point(flight.position):
			own.append(flight)
		else:
			rest.append(flight)
	# A volley carries one ammo type, so its trail belongs to the preview when the ammo does.
	var own_trail := _is_preview_ammo(match_state.ammo)
	var flights_kept := match_state.flights
	var trail_kept := trail
	match_state.flights = rest
	if own_trail:
		trail = []
	super._draw_projectile()
	match_state.flights = flights_kept
	trail = trail_kept

	preview_drawn = own.size()
	if own_trail and not Rig.reduced_motion:
		_draw_preview_trail(field)
	for flight in own:
		var freeze: bool = flight.ammo == MatchRules.Ammo.FREEZE
		var point: Vector2 = flight.position
		if Rig.reduced_motion:
			draw_circle(point, 6, Color("#17284b"))
			draw_circle(point, 4, Color("#b8efff") if freeze else Color("#a8ffdb"))
			continue
		draw_set_transform(point, flight.velocity.angle(), Vector2.ONE * flight.scale)
		draw_texture_rect(preview_ice if freeze else preview_wind, Rect2(-32, -10, 40, 20), false)
		draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_preview_trail(field: Rect2) -> void:
	var freeze := match_state.ammo == MatchRules.Ammo.FREEZE
	var color := Color("#b8efff") if freeze else Color("#a8ffdb")
	for index in range(1, trail.size()):
		var alpha := float(index + 1) / float(trail.size())
		for lane in trail[index]:
			var point: Vector2 = trail[index][lane]
			if not field.has_point(point):
				continue
			if freeze:
				if index % 3 == 0:
					draw_circle(point, 1.4, Color(color, alpha))
			elif trail[index - 1].has(lane) and field.has_point(trail[index - 1][lane]):
				draw_line(trail[index - 1][lane], point, Color(color, alpha * 0.6), 1.3 * alpha, true)


func _draw_ice(body: Rect2, turns: int) -> void:
	var feet_y := body.end.y
	var center := body.get_center().x
	var half := body.size.x / 2.0
	var points := PackedVector2Array([
		Vector2(center - half + 2, feet_y), Vector2(center - half - 3, feet_y - ICE_HEIGHT * 0.66),
		Vector2(center - 15, feet_y - ICE_HEIGHT), Vector2(center + 14, feet_y - ICE_HEIGHT),
		Vector2(center + half + 3, feet_y - ICE_HEIGHT * 0.66), Vector2(center + half - 2, feet_y)])
	draw_colored_polygon(points, Color(0.47, 0.85, 1.0, 0.25))
	var border := points.duplicate()
	border.append(points[0])
	draw_polyline(border, Color("#a8eaff"), 2.0, true)
	draw_line(Vector2(center - 22, feet_y - 45), Vector2(center - 13, feet_y - 60), Color(1, 1, 1, 0.8), 1.5, true)
	draw_line(Vector2(center + 18, feet_y - 14), Vector2(center + 25, feet_y - 31), Color(1, 1, 1, 0.6), 1.5, true)
	# The player badge and level stay above the head; show the ice count at the block's edge.
	var badge := Vector2(body.end.x + 2.0, feet_y - ICE_HEIGHT * 0.55)
	draw_circle(badge, 9.0, Color("#17284b"))
	draw_string(ThemeDB.fallback_font, badge + Vector2(-3.5, 4), str(turns), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)


func _consume_events() -> void:
	observed_events.append_array(match_state.events)
	for event in match_state.events:
		if event.type == "thaw":
			var expired := match_state.events.any(func(other: Dictionary) -> bool:
				return other.type == "skip_turn" and other.player == event.target)
			preview_effects.append({"type": "melt" if expired else "shatter",
				"point": match_state.feet[event.target], "age": 0.0})
			preview_log.append("thaw:%d" % event.target)
		elif event.type == "teleport":
			if event.ok:
				preview_effects.append({"type": "teleport", "point": event.to,
					"age": 0.0, "seat": volley_shooter, "pending": true})
				preview_log.append("teleport:ok")
			else:
				preview_log.append("teleport:invalid")
	super._consume_events()


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	for effect in preview_effects:
		if effect.get("pending", false):
			effect.pending = not rigs[effect.seat].visual_feet(_feet(effect.seat)).is_equal_approx(effect.point)
			continue
		effect.age += delta
	preview_effects = preview_effects.filter(func(effect: Dictionary) -> bool: return effect.age < EFFECT_TIME)


func _draw() -> void:
	for shape in fixture_shapes:
		draw_rect(shape, Color("#416975"))
		draw_rect(shape, Color("#ffca83"), false, 2.0)
	super._draw()
	for effect in preview_effects:
		if effect.get("pending", false):
			continue
		var fade: float = 1.0 - effect.age / EFFECT_TIME
		var center: Vector2 = effect.point + Vector2(0, -25)
		if effect.type == "melt":
			draw_circle(center, 24, Color(0.6, 0.9, 1.0, fade * 0.16), true, -1.0, true)
			draw_arc(center, 24, 0, TAU, 32, Color(0.6, 0.9, 1.0, fade * 0.85), 3.0, true)
			if not Rig.reduced_motion:
				for x in [-17, 0, 17]:
					draw_circle(center + Vector2(x, effect.age * 40.0), 2.0, Color(0.7, 0.95, 1.0, fade))
		elif effect.type == "shatter":
			if Rig.reduced_motion:
				for i in 6:
					var direction := Vector2.from_angle(TAU * i / 6.0)
					draw_line(center + direction * 14.0, center + direction * 24.0,
						Color(0.7, 0.95, 1.0, fade), 2.0, true)
			else:
				for i in 6:
					var direction := Vector2.from_angle(TAU * i / 6.0)
					var shard := center + direction * (15.0 + float(effect.age) * 55.0)
					draw_colored_polygon(PackedVector2Array([shard + direction * 6.0,
						shard + direction.orthogonal() * 3.0, shard - direction * 3.0]),
						Color(0.7, 0.95, 1.0, fade))
		elif effect.type == "teleport":
			var radius: float = 16.0 if Rig.reduced_motion else 10.0 + effect.age * 30.0
			draw_arc(effect.point, radius, 0, TAU, 32, Color(0.5, 1.0, 0.87, fade), 2.0)
