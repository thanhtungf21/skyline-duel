extends SceneTree

## Mock-up only (no game code changed): wind block, angle range sector and minimap markers drawn over the real HUD.
## Run with tools/capture-script.sh res://tools/captures/sd12_hud_preview.gd [output-dir].
const AMBER := Color("#ffc87c")
const MUTED := Color("#9fb3c8")
const INK := Color("#10202e")
var out_dir := ""
var hud: Control


func _save(name: String, size: Vector2i) -> void:
	root.size = size
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s-%d.png" % [out_dir, name, size.x]
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)


func _overlay(parent: Control, rect: Rect2, drawer: Callable) -> Control:
	var layer := Control.new()
	layer.position = rect.position
	layer.size = rect.size
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(layer)
	layer.draw.connect(drawer.bind(layer))
	layer.queue_redraw()
	return layer


## Chevron arrow: one chevron per wind level, pointing the way the wind blows.
func _chevrons(layer: Control, origin: Vector2, direction: int, count: int, height: float, color: Color) -> void:
	for index in count:
		var x := origin.x + direction * index * height * 0.62
		var tip := Vector2(x + direction * height * 0.42, origin.y)
		var points := PackedVector2Array([Vector2(x - direction * height * 0.1, origin.y - height * 0.5), tip,
			Vector2(x - direction * height * 0.1, origin.y + height * 0.5)])
		layer.draw_polyline(points, Color(INK, 0.9), 6.0, true)
		layer.draw_polyline(points, color, 3.0, true)


func _wind_block(layer: Control) -> void:
	var font := ThemeDB.fallback_font
	layer.draw_rect(Rect2(0, 0, 228, 26), Color(INK, 0.55))
	# Current wind: chevrons (one per level), the level in large type, then the side in words.
	_chevrons(layer, Vector2(24, 13), -1, 2, 15.0, AMBER)
	layer.draw_string_outline(font, Vector2(46, 22), "2", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 5, INK)
	layer.draw_string(font, Vector2(46, 22), "2", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, AMBER)
	layer.draw_string(font, Vector2(64, 17), "sang trái", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
	# Previous turn: small and dimmed, so the player can compare.
	layer.draw_line(Vector2(130, 4), Vector2(130, 22), Color(MUTED, 0.5), 1.0)
	layer.draw_string(font, Vector2(136, 17), "Trước", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, MUTED)
	_chevrons(layer, Vector2(182, 13), 1, 1, 10.0, MUTED)
	layer.draw_string(font, Vector2(196, 18), "1", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, MUTED)


func _dial_sector(layer: Control) -> void:
	# Allowed range 15°–80°, facing right: a filled wedge behind the needle.
	var center := Vector2(32, 27)
	var points := PackedVector2Array([center])
	for degree in range(15, 81, 5):
		points.append(center + Vector2.from_angle(-deg_to_rad(degree)) * 22.0)
	layer.draw_colored_polygon(points, Color("#58b89a", 0.8))
	for degree in [15, 80]:
		layer.draw_line(center, center + Vector2.from_angle(-deg_to_rad(degree)) * 24.0, Color("#8fd6bf"), 1.0, true)
	layer.draw_line(center, center + Vector2.from_angle(-deg_to_rad(25)) * 20.0, AMBER, 2.0, true)


func _map_marks(layer: Control) -> void:
	var p1: Vector2 = hud._map_point(hud.map_state.fighter(0).get_center())
	var phase := 0.6
	layer.draw_arc(p1, 5.0 + 3.0 * phase, 0, TAU, 20, Color("#7bdff2", 1.0 - phase * 0.6), 1.5, true)
	var tri := PackedVector2Array([p1 + Vector2(0, -8), p1 + Vector2(3.5, -12), p1 + Vector2(-3.5, -12)])
	layer.draw_colored_polygon(tri, Color("#7bdff2"))
	var drop: Vector2 = hud._map_point(Vector2(700, 320))
	layer.draw_line(drop + Vector2(-3, -3), drop + Vector2(3, 3), AMBER, 1.5)
	layer.draw_line(drop + Vector2(-3, 3), drop + Vector2(3, -3), AMBER, 1.5)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fighter_loadouts.assign([{"weapon": "weapon_fruit"}, {"weapon": "weapon_grenade"}])
	root.add_child(arena)
	for i in 4:
		await process_frame
	hud = arena.hud
	await _save("10-hud-hien-tai", Vector2i(960, 540))
	hud.wind_label.modulate.a = 0.0
	# Summary panel sits at (306, 12); the wind label at (56, 33) inside it.
	_overlay(hud, Rect2(306 + 60, 12 + 33, 228, 26), _wind_block)
	await _save("11-hud-phuong-an-1-gio", Vector2i(960, 540))
	await _save("11-hud-phuong-an-1-gio", Vector2i(640, 360))
	# Aim panel at dock (11, 424) + (8, 8); the dial is at its origin. Minimap panel origin is read from the node.
	var aim: Control = hud.angle_dial
	_overlay(aim, Rect2(Vector2.ZERO, aim.size), _dial_sector)
	var minimap: Control = hud.map_panel
	_overlay(minimap, Rect2(Vector2.ZERO, minimap.size), _map_marks)
	await _save("12-hud-phuong-an-2-goc-ban-do", Vector2i(960, 540))
	await _save("12-hud-phuong-an-2-goc-ban-do", Vector2i(640, 360))
	quit()


func _initialize() -> void:
	call_deferred("_run")
