extends Node2D
## Rainbow test map (layout after Gunny's 1021 "Cầu vồng"): pastel sky, one rainbow arch over swirl clouds.
## Everything is our own drawing; no third-party image is used. Layers, back to front:
## sky (shader), swirl clouds and balloons, arch (shader, craters cut per pixel), cloud bank.
## Collision still uses the 4 px terrain columns in duel_map.gd; only the look is per pixel.

const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const SHADER := preload("res://battle/rainbow.gdshader")
const MAX_CRATERS := 128
const BAND_DEPTH := 12.0
const CLOUD := Color("#eef1ff")
const CLOUD_SHADE := Color("#b8c3ee")
const CLOUD_LIGHT := Color("#ffffff")
const CLOUD_LINE := Color("#6f7bb8")
const CLOUD_SWIRL := Color("#9aa7dc")

var match_state: Rules
var _arch_material: ShaderMaterial


func _ready() -> void:
	_add_shader_layer(0)
	_add_draw_layer(_draw_back)
	_arch_material = _add_shader_layer(1)
	_add_draw_layer(_draw_front)
	_sync_craters()


## Called through queue_redraw() whenever the terrain may have changed.
func _draw() -> void:
	_sync_craters()


func _sync_craters() -> void:
	if _arch_material == null:
		return
	var holes: Array[Vector4] = []
	if match_state != null:
		holes = match_state.craters
	# Past the cap, the newest holes win; old ones drawn back are a known limit (see docs).
	var start := maxi(0, holes.size() - MAX_CRATERS)
	var packed := PackedVector4Array()
	packed.resize(MAX_CRATERS)
	for index in range(start, holes.size()):
		packed[index - start] = holes[index]
	_arch_material.set_shader_parameter("craters", packed)
	_arch_material.set_shader_parameter("crater_count", holes.size() - start)
	_arch_material.set_shader_parameter("crater_depth_ratio", Rules.CRATER_DEPTH_RATIO)


func _add_shader_layer(layer: int) -> ShaderMaterial:
	var rect := ColorRect.new()
	rect.size = Vector2(Maps.WIDTH, Maps.HEIGHT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("layer", layer)
	material.set_shader_parameter("map_size", Vector2(Maps.WIDTH, Maps.HEIGHT))
	material.set_shader_parameter("apex_y", Maps.RAINBOW_APEX_Y)
	material.set_shader_parameter("edge_y", Maps.RAINBOW_EDGE_Y)
	material.set_shader_parameter("band_depth", BAND_DEPTH)
	material.set_shader_parameter("sun", Vector2(118, 82) * Maps.ART_SCALE)
	rect.material = material
	add_child(rect)
	return material


func _add_draw_layer(painter: Callable) -> void:
	var node := Node2D.new()
	node.draw.connect(painter.bind(node))
	add_child(node)


func _draw_back(canvas: Node2D) -> void:
	# Swirl clouds drifting in the sky, far (small, faded) to near. Placed in 960 × 540 decor coordinates.
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * Maps.ART_SCALE)
	for cloud in [[Vector2(206, 150), 15.0, 0.7], [Vector2(452, 118), 19.0, 0.8], [Vector2(770, 96), 14.0, 0.65],
			[Vector2(612, 210), 12.0, 0.6], [Vector2(330, 232), 11.0, 0.55], [Vector2(868, 214), 16.0, 0.75]]:
		_swirl_cloud(canvas, cloud[0], cloud[1], cloud[2])
	for balloon in [[Vector2(236, 196), 22.0, Color("#ffd166")], [Vector2(694, 160), 16.0, Color("#ff9fb8")],
			[Vector2(812, 250), 11.0, Color("#9be7c4")]]:
		_balloon(canvas, balloon[0], balloon[1], balloon[2])


## Cloud bank the arch stands on (the floor, which cannot be cut). Puffs stay deep enough under the arch top
## that they do not hide where fighters stand or the usual craters.
func _draw_front(canvas: Node2D) -> void:
	var floor_y := Maps.RAINBOW_FLOOR_Y
	canvas.draw_rect(Rect2(0, floor_y, Maps.WIDTH, Maps.HEIGHT - floor_y), CLOUD_SHADE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1021
	var x := -20.0
	while x < Maps.WIDTH + 40.0:
		var radius := rng.randf_range(20.0, 30.0)
		var top_limit := Maps.rainbow_arch_y(clampf(x, 0.0, Maps.WIDTH)) + BAND_DEPTH * 3.6
		var y := maxf(top_limit + radius, floor_y - rng.randf_range(4.0, 22.0))
		_swirl_cloud(canvas, Vector2(x, y), radius * 0.62, 1.0)
		x += radius * 1.7
	canvas.draw_rect(Rect2(0, Maps.HEIGHT - 20.0, Maps.WIDTH, 20.0), CLOUD)


## A cartoon swirl cloud: a cluster of puffs with one outline, a shaded underside, a lit top and spirals.
func _swirl_cloud(canvas: Node2D, center: Vector2, unit: float, opacity: float) -> void:
	var puffs := [[Vector2(0, 0), 1.0], [Vector2(-1.35, 0.35), 0.72], [Vector2(1.4, 0.3), 0.78],
		[Vector2(-0.55, -0.55), 0.7], [Vector2(0.75, -0.45), 0.62], [Vector2(2.4, 0.55), 0.5],
		[Vector2(-2.3, 0.6), 0.48]]
	var line := Color(CLOUD_LINE, opacity)
	for puff in puffs:
		canvas.draw_circle(center + puff[0] * unit, puff[1] * unit + 1.6, line, true, -1, true)
	for puff in puffs:
		canvas.draw_circle(center + puff[0] * unit, puff[1] * unit, Color(CLOUD_SHADE, opacity), true, -1, true)
	for puff in puffs:
		var at: Vector2 = center + puff[0] * unit + Vector2(0, -puff[1] * unit * 0.16)
		canvas.draw_circle(at, puff[1] * unit * 0.86, Color(CLOUD, opacity), true, -1, true)
	for puff in puffs:
		var r: float = puff[1] * unit
		var at: Vector2 = center + puff[0] * unit + Vector2(-r * 0.3, -r * 0.42)
		canvas.draw_circle(at, r * 0.32, Color(CLOUD_LIGHT, opacity * 0.85), true, -1, true)
	# Spirals on the biggest puffs, as in hand-drawn auspicious clouds.
	for index in [0, 2, 1]:
		var puff: Array = puffs[index]
		var r: float = puff[1] * unit
		if r < 9.0:
			continue
		_spiral(canvas, center + puff[0] * unit + Vector2(r * 0.12, r * 0.08), r * 0.62, Color(CLOUD_SWIRL, opacity),
			maxf(1.2, r * 0.07))


func _spiral(canvas: Node2D, at: Vector2, radius: float, color: Color, width: float) -> void:
	var points := PackedVector2Array()
	var turns := 1.6
	var steps := 28
	for step in steps + 1:
		var t := float(step) / steps
		var angle := PI * 0.9 + t * turns * TAU
		points.append(at + Vector2(cos(angle), sin(angle)) * radius * (1.0 - t * 0.85))
	canvas.draw_polyline(points, color, width, true)


## Round balloon with shading, a knot, a curved string and a small glass jar as basket.
func _balloon(canvas: Node2D, center: Vector2, radius: float, color: Color) -> void:
	var jar := center + Vector2(radius * 0.15, radius * 2.6)
	var cord := PackedVector2Array()
	for step in 9:
		var t := step / 8.0
		cord.append(center.lerp(jar, t) + Vector2(sin(t * PI) * radius * 0.25, radius * (1.0 - t) * 1.05))
	canvas.draw_polyline(cord, Color("#6b6f86", 0.8), 1.0, true)
	canvas.draw_circle(center + Vector2(1.5, 2.0), radius, Color(color.darkened(0.45), 0.25), true, -1, true)
	canvas.draw_circle(center, radius, color.darkened(0.18), true, -1, true)
	canvas.draw_circle(center + Vector2(-radius * 0.12, -radius * 0.14), radius * 0.86, color, true, -1, true)
	canvas.draw_circle(center + Vector2(-radius * 0.3, -radius * 0.36), radius * 0.38, color.lightened(0.35), true, -1, true)
	canvas.draw_circle(center + Vector2(-radius * 0.38, -radius * 0.44), radius * 0.14, Color(1, 1, 1, 0.8), true, -1, true)
	canvas.draw_arc(center, radius, 0, TAU, 32, color.darkened(0.4), 1.0, true)
	canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(-3, radius - 1), center + Vector2(3, radius - 1),
		center + Vector2(0, radius + 4)]), color.darkened(0.25))
	var glass := Rect2(jar + Vector2(-radius * 0.38, 0), Vector2(radius * 0.76, radius * 0.66))
	canvas.draw_rect(glass, Color(0.85, 0.95, 1.0, 0.55))
	canvas.draw_rect(Rect2(glass.position + Vector2(2, glass.size.y * 0.45), Vector2(glass.size.x - 4, glass.size.y * 0.5)),
		Color(color, 0.7))
	canvas.draw_rect(glass, Color("#7a8db0", 0.9), false, 1.0)
	canvas.draw_line(glass.position + Vector2(2, 2), glass.position + Vector2(2, glass.size.y - 2), Color(1, 1, 1, 0.7), 1.0)
