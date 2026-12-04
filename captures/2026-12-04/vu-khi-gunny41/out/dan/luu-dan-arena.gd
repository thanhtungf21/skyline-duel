extends "res://battle/arena.gd"
## Preview only: Grenade head art and an extra flash/ring/dust over the production impact.
## Production already spins the grenade and draws its trail; this only swaps the head texture.
## Other weapons, other ammo and off-field flights stay with the production _draw_projectile.

var preview_projectile: ImageTexture
## Flights this preview drew in the last frame, for the check scripts.
var preview_drawn := 0


func _draw_projectile() -> void:
	var field := _field()
	var own: Array[Dictionary] = []
	var rest: Array[Dictionary] = []
	var grenade := _volley_weapon() == "grenade"
	for flight in match_state.flights:
		if grenade and flight.ammo == MatchRules.Ammo.NORMAL and field.has_point(flight.position):
			own.append(flight)
		else:
			rest.append(flight)
	var flights_kept := match_state.flights
	match_state.flights = rest
	super._draw_projectile()
	match_state.flights = flights_kept

	preview_drawn = own.size()
	for flight in own:
		# Same spin as production WeaponArt.projectile.
		var spin: float = 0.0 if Rig.reduced_motion else round_age * 12.0 * signf(flight.velocity.x)
		draw_set_transform(flight.position, spin, Vector2.ONE * flight.scale)
		draw_texture_rect(preview_projectile, Rect2(-8, -9, 16, 18), false)
		draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw() -> void:
	super._draw()
	for blast in blasts:
		if blast.get("id", "") != "grenade":
			continue
		var t: float = 1.0 - blast.time / IMPACT_DURATION
		var p: Vector2 = blast.point
		var alpha: float = 1.0 - t
		if Rig.reduced_motion:
			draw_arc(p, 12, 0, TAU, 24, Color(1.0, 0.72, 0.3, alpha), 2.0)
		else:
			var radius: float = 5.0 + t * 17.0
			draw_circle(p, radius * 0.45, Color(1.0, 0.89, 0.4, alpha))
			draw_arc(p, radius, 0, TAU, 24, Color(1.0, 0.55, 0.15, alpha), 2.5)
			for j in 6:
				var d := Vector2.from_angle(TAU * j / 6.0)
				draw_circle(p + d * (radius + 3), 2.0, Color(0.54, 0.36, 0.24, alpha))
