extends RefCounted
## Battle-only presentation. Sizes and attachment points are in the avatar's right-facing space.

const Catalog = preload("res://equipment/catalog.gd")
const OUTLINE := Color("#26263b")
const ITEMS := {
	"brick": {"style": "kit", "size": 18.0, "color": Color("#ee996b")},
	"grenade": {"style": "hip", "size": 12.0, "color": Color("#a8e37e")},
	"cannon": {"style": "barrel", "size": 21.0, "color": Color("#75d6f6")},
	"dart": {"style": "quiver", "size": 18.0, "color": Color("#cf9cf8")},
	"medicine": {"style": "kit", "size": 18.0, "color": Color("#ffc98e")},
	"arsenal": {"style": "kit", "size": 18.0, "color": Color("#e2b5fd")},
	"lightning": {"style": "staff", "size": 23.0, "color": Color("#ffe376")},
	"tv": {"style": "screen", "size": 20.0, "color": Color("#6deeda")},
	"fruit": {"style": "kit", "size": 19.0, "color": Color("#ffc581")},
}
const KIT_LIDS := {"medicine": Color("#879254"), "arsenal": Color("#424e98")}
const IMPACT_DUST := Color("#ddab79")


static func art_size(id: String) -> Vector2:
	var size := Catalog.texture("weapon_" + id).get_size()
	return size * (ITEMS[id].size / maxf(size.x, size.y))


static func sprite(canvas: CanvasItem, id: String, transform: Transform2D,
		pivot: Vector2, tint := Color.WHITE) -> void:
	var size := art_size(id)
	canvas.draw_set_transform_matrix(transform)
	canvas.draw_texture_rect(Catalog.texture("weapon_" + id), Rect2(-size * pivot, size), false, tint)


static func opened_kit(canvas: CanvasItem, id: String, transform: Transform2D, tint: Color) -> void:
	var size := art_size(id)
	if id == "brick":
		_draw_open_jar(canvas, transform, size, tint)
		return
	sprite(canvas, id, transform, Vector2(0.5, 1), tint)
	if KIT_LIDS.has(id):
		var hinge := Vector2(size.x * 0.37, -size.y * 0.82)
		var lid := PackedVector2Array([
			hinge, hinge + Vector2(-2, -4), hinge + Vector2(-size.x * 0.76, -3),
			hinge + Vector2(-size.x * 0.74, 1), hinge + Vector2(-1, 2), hinge])
		canvas.draw_colored_polygon(lid, KIT_LIDS[id] * tint)
		canvas.draw_polyline(lid, OUTLINE * tint, 1.1, true)


static func _draw_open_jar(canvas: CanvasItem, transform: Transform2D, size: Vector2, tint: Color) -> void:
	var jar := Catalog.texture("weapon_brick")
	# Keep the bowl and rope from the icon. The brick above its rim becomes the payload.
	var lip := 0.28
	canvas.draw_set_transform_matrix(transform)
	canvas.draw_texture_rect_region(jar, Rect2(-size.x * 0.5, -size.y * (1.0 - lip),
		size.x, size.y * (1.0 - lip)), Rect2(0.0, jar.get_height() * lip, jar.get_width(),
		jar.get_height() * (1.0 - lip)), tint)
	canvas.draw_set_transform_matrix(transform * Transform2D(0.0, Vector2(1.0, 0.39), 0.0,
		Vector2(0, -size.y * (1.0 - lip))))
	canvas.draw_circle(Vector2.ZERO, size.x * 0.40, OUTLINE * tint, true, -1.0, true)
	canvas.draw_circle(Vector2.ZERO, size.x * 0.35, Color("#d77a38") * tint, true, -1.0, true)
	canvas.draw_circle(Vector2.ZERO, size.x * 0.27, Color("#522b2c") * tint, true, -1.0, true)


static func payload_color(id: String, lane := 0, power_shot := false) -> Color:
	if id == "fruit" and power_shot:
		return [Color("#f98d91"), Color("#c3a0fa"), Color("#ffba69")][lane + 1]
	return ITEMS.get(id, {}).get("color", Color("#e9bf83"))


static func projectile(canvas: CanvasItem, id: String, point: Vector2, heading: Vector2,
		lane := 0, power_shot := false, size := 1.0) -> void:
	var direction := heading.normalized()
	var color := payload_color(id, lane, power_shot)
	if id == "grenade":
		var seed := Catalog.texture("weapon_grenade")
		var dimensions := seed.get_size().normalized() * 14.0 * size
		canvas.draw_set_transform(point, direction.angle() * 0.62, Vector2.ONE)
		canvas.draw_texture_rect(seed, Rect2(-dimensions * 0.5, dimensions), false)
	else:
		canvas.draw_set_transform(point, direction.angle(), Vector2.ONE * size)
		match id:
			"brick":
				canvas.draw_rect(Rect2(-6, -3.5, 12, 7), OUTLINE)
				canvas.draw_rect(Rect2(-5, -2.5, 10, 5), Color("#c86448"))
				canvas.draw_line(Vector2(-4, -1.5), Vector2(4, -1.5), color, 1.3, true)
			"dart":
				var dart := PackedVector2Array([Vector2(-8, -3), Vector2(-3, -1.5), Vector2(7, 0),
					Vector2(-3, 1.5), Vector2(-8, 3), Vector2(-6, 0), Vector2(-8, -3)])
				canvas.draw_colored_polygon(dart, color)
				canvas.draw_polyline(dart, OUTLINE, 1.0, true)
				canvas.draw_line(Vector2(0, 0), Vector2(6, 0), Color("#e3e9ff"), 1.1, true)
			"medicine":
				canvas.draw_line(Vector2(-3.5, 0), Vector2(3.5, 0), OUTLINE, 6.6, true)
				canvas.draw_line(Vector2(-3.5, 0), Vector2(3.5, 0), Color("#e57b4c"), 4.6, true)
				canvas.draw_line(Vector2(-3.5, 0), Vector2(0, 0), color, 4.6, true)
				canvas.draw_circle(Vector2(3.5, 0), 2.2, Color("#e57b4c"), true, -1, true)
			"tv":
				canvas.draw_rect(Rect2(-5, -5, 10, 10), OUTLINE)
				canvas.draw_rect(Rect2(-4, -4, 8, 8), color)
				canvas.draw_rect(Rect2(-2, -2, 4, 4), Color("#edffdc"))
			_:
				_draw_orb(canvas, id, lane, power_shot, color)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static func _draw_orb(canvas: CanvasItem, id: String, lane: int, power_shot: bool, color: Color) -> void:
	var core: Color = color
	match id:
		"cannon": core = Color("#469dc8")
		"lightning": core = Color("#8950cb")
		"arsenal": core = Color("#7642ae")
		"fruit":
			core = [Color("#e35559"), Color("#8e53ca"), Color("#ed9147")][lane + 1] if power_shot else Color("#e35559")
	canvas.draw_circle(Vector2.ZERO, 6.1, OUTLINE, true, -1, true)
	canvas.draw_circle(Vector2.ZERO, 5.1, core, true, -1, true)
	match id:
		"lightning":
			canvas.draw_polyline(PackedVector2Array([Vector2(-2, 3), Vector2(1, 0), Vector2(-1, 0),
				Vector2(2, -3)]), color, 1.5, true)
		"fruit":
			canvas.draw_line(Vector2(-1, -3), Vector2(2, -6), Color("#a5e270"), 2.1, true)
			if power_shot and lane == 0:
				canvas.draw_circle(Vector2(-2, 0), 1.8, color, true, -1, true)
				canvas.draw_circle(Vector2(1, -2), 1.6, color, true, -1, true)
		"arsenal":
			canvas.draw_line(Vector2(-3, 0), Vector2(3, 0), color, 1.4, true)
			canvas.draw_line(Vector2(0, -3), Vector2(0, 3), color, 1.4, true)
		_:
			canvas.draw_circle(Vector2(-1, -1), 2.7, Color("#fff0ba"), true, -1, true)


static func launch_flash(canvas: CanvasItem, id: String, point: Vector2, direction: Vector2,
		opacity: float) -> void:
	var color := payload_color(id)
	if id == "cannon":
		color = Color("#ffba65")
	var axis := direction.normalized()
	var normal := axis.orthogonal()
	for lane in range(-1, 2):
		var ray := axis + normal * lane * 0.48
		canvas.draw_line(point + ray * 1.5, point + ray * (9.0 - 2.0 * absf(lane)),
			Color(color, opacity), 2.1, true)
	canvas.draw_circle(point, 2.4 if id == "cannon" else 1.6, Color("#fff4c8", opacity), true, -1, true)


static func impact(canvas: CanvasItem, id: String, point: Vector2, progress: float, size: float,
		terrain_hit: bool) -> void:
	var strength := clampf(size / 28.0, 0.45, 1.65)
	var alpha := 1.0 - progress
	var color := payload_color(id)
	var spread := (5.0 + 15.0 * progress) * strength
	for lane in range(-2, 3):
		var offset := Vector2(spread * lane * 0.5, -sin(progress * PI * 0.82) * (12.0 - absf(lane) * 2.0) * strength)
		var chip := point + offset
		if terrain_hit and lane % 2 == 0:
			canvas.draw_rect(Rect2(chip - Vector2.ONE * 1.4, Vector2.ONE * 2.8), Color(IMPACT_DUST, alpha))
		if id == "tv":
			canvas.draw_rect(Rect2(chip - Vector2.ONE, Vector2.ONE * 2.5), Color(color, alpha))
		elif id == "lightning" or id == "dart" or id == "fruit" or id == "arsenal":
			canvas.draw_line(chip - Vector2(2, 0), chip + Vector2(2, 0), Color(color, alpha), 1.3, true)
			canvas.draw_line(chip - Vector2(0, 2), chip + Vector2(0, 2), Color(color, alpha), 1.3, true)
		else:
			canvas.draw_circle(chip, (2.0 + progress * 2.2) * strength, Color(color, alpha * 0.72), true, -1, true)
	if progress < 0.36:
		canvas.draw_circle(point, (3.0 + progress * 8.0) * strength, Color("#fff5c5", 1.0 - progress / 0.36),
			true, -1, true)
