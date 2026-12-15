extends RefCounted

## One lightning bolt as a single ribbon (no branches): a zig-zag path whose width swells in the
## middle and comes to a point at both ends. Shared by the +12 weapon rank and, later, the Thunder gun.
## Layers from outside in: soft glow, dark rim, coloured body, bright core.
const DARK := Color("#2a0608")
const BODY := Color("#ff3b2f")
const CORE := Color("#ffe2d8")


## `peak` is the half-width at the middle of the body, `alpha` the fade of the whole bolt.
## `glow` tints the soft outer halo; transparent (the default) means "use the body colour".
static func draw(canvas: CanvasItem, points: PackedVector2Array, peak: float, alpha: float,
		body := BODY, dark := DARK, core := CORE, glow := Color.TRANSPARENT) -> void:
	var halo := body if glow.a == 0.0 else glow
	_ribbon(canvas, points, peak * 2.4, Color(halo, 0.18 * alpha))
	_ribbon(canvas, points, peak * 1.3, Color(dark, alpha))
	_ribbon(canvas, points, peak, Color(body, alpha))
	_ribbon(canvas, points, peak * 0.4, Color(core, alpha))


## A kinked path from `anchor`: `kinks` segments that alternate left and right of `heading`.
## Points never go below `floor_y` (the ground line).
static func path(anchor: Vector2, heading: float, length: float, kinks: int, floor_y: float,
		rng: RandomNumberGenerator) -> PackedVector2Array:
	var points := PackedVector2Array([anchor])
	var turn := 1.0 if rng.randf() < 0.5 else -1.0
	for k in kinks:
		var angle := heading + turn * rng.randf_range(0.55, 1.05)
		turn = -turn
		var next: Vector2 = points[k] + Vector2.from_angle(angle) * length / kinks * rng.randf_range(0.5, 1.5)
		next.y = minf(next.y, floor_y)
		points.append(next)
	return points


static func _ribbon(canvas: CanvasItem, points: PackedVector2Array, peak: float, color: Color) -> void:
	var total := 0.0
	for i in range(1, points.size()):
		total += points[i].distance_to(points[i - 1])
	if total <= 0.0:
		return
	var done := 0.0
	var widths := PackedFloat32Array([0.0])
	for i in range(1, points.size()):
		done += points[i].distance_to(points[i - 1])
		widths.append(peak * pow(maxf(0.0, sin(PI * done / total)), 0.75))
	for i in range(1, points.size()):
		var a := points[i - 1]
		var b := points[i]
		if a.distance_squared_to(b) < 0.0001:
			continue
		var n := (b - a).orthogonal().normalized()
		# The ribbon tapers to a point at both ends: a zero-width end is drawn as a triangle, because a
		# quad with two equal corners fails to triangulate.
		var start := PackedVector2Array([a]) if widths[i - 1] < 0.01 else PackedVector2Array([a - n * widths[i - 1], a + n * widths[i - 1]])
		var finish := PackedVector2Array([b]) if widths[i] < 0.01 else PackedVector2Array([b + n * widths[i], b - n * widths[i]])
		if start.size() + finish.size() < 3:
			continue
		canvas.draw_colored_polygon(start + finish, color)
		if widths[i] > 0.0:
			canvas.draw_circle(b, widths[i], color, true, -1.0, true)
