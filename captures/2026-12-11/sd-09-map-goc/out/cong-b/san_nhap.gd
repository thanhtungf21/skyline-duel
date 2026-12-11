extends Node2D

const Setup = preload("setup.gd")
const Art = preload("terrain_art.gd")
const Rules = Setup.Rules
const Rig = preload("res://equipment/battle_avatar.gd")
const WeaponArt = preload("res://equipment/battle_weapon_art.gd")
const VIEW := Vector2(960, 540)
const FIELD := Vector2(1440, 810)
const INK := Color("#182539")
const PALE := Color("#ffefd1")
const SEAT_COLORS := [Color("#ffd38c"), Color("#abe9fc")]

var rules: Rules
var art: Art
var rigs: Array = []
var textures: Dictionary = {}
var factors: Vector3
var title: String
var view := VIEW
var camera := FIELD / 2
var mode := "Đầu trận"
var seat := 0
var angle := 45.0
var power := 0.0
var charging := false
var trace := PackedVector2Array()
var blast: Dictionary = {}
var blast_time := 10.0
var shot_id := ""
var hud := true
var world := Node2D.new()
var overlay := Node2D.new()


func _ready() -> void:
	add_child(world)
	add_child(overlay)
	world.draw.connect(_draw_world)
	overlay.draw.connect(_draw_overlay)


func load_map(folder: String, temple: bool) -> void:
	title = "Đền Đỉnh Gió" if temple else "Đoàn Tàu Mây"
	factors = Vector3(0.10, 0.30, 1.12) if temple else Vector3(0.06, 0.20, 1.15)
	rules = Setup.fresh(folder)
	art = Art.new(folder, temple, true)
	for layer in ["troi", "canh-xa", "nen-cung", "trang-tri", "may-gan"]:
		var img := Art.image(folder, layer)
		var used := img.get_used_rect()
		textures[layer] = {"at": Vector2(used.position), "tex": ImageTexture.create_from_image(img.get_region(used))}
	rigs.clear()
	for index in 2:
		rigs.append(Rig.new({"outfit": Setup.OUTFITS[index], "weapon": Setup.WEAPONS[index]}, Color.WHITE))
		rigs[index].advance_ground(0.2, true, 0.0)
	snap(0)


func snap(index: int) -> void:
	camera = _clamp_camera(rules.feet[index] + Vector2(rules.facing[index] * 150.0, -40.0))


func update_view(delta: float, target := Vector2.INF, track := true) -> void:
	if track:
		var flying := not rules.flights.is_empty()
		if target == Vector2.INF:
			if flying:
				var ball: Dictionary = rules.flights[0]
				target = ball.position + ball.velocity * 0.22
			else:
				target = rules.feet[seat] + Vector2(rules.facing[seat] * 150.0, -40.0)
		camera = camera.lerp(_clamp_camera(target), 1.0 - exp(-(9.0 if flying else 5.0) * delta))
	for index in 2:
		rigs[index].advance_weapon(delta, charging and index == seat)
		rigs[index].advance_ground(delta, rules.health[index] > 0, 0.0)
	blast_time += delta
	refresh()


func _clamp_camera(target: Vector2) -> Vector2:
	return target.clamp(view / 2, FIELD - view / 2)


func refresh() -> void:
	world.position = view / 2.0 - camera
	queue_redraw()
	world.queue_redraw()
	overlay.queue_redraw()


func _layer(canvas: CanvasItem, key: String, offset := Vector2.ZERO) -> void:
	var layer: Dictionary = textures[key]
	canvas.draw_texture(layer.tex, layer.at + offset)


func _draw() -> void:
	if art == null:
		return
	var offset := view / 2.0 - camera
	_layer(self, "troi", offset * factors.x)
	_layer(self, "canh-xa", offset * factors.y)


func _draw_world() -> void:
	if art == null:
		return
	_layer(world, "nen-cung")
	art.draw(world)
	_layer(world, "trang-tri")
	for index in 2:
		var at: Vector2 = rigs[index].visual_feet(rules.feet[index])
		if at.y >= FIELD.y + 60.0:
			continue
		rigs[index].draw(world, rules.feet[index], rules.facing[index], angle if index == seat else 40.0, 1.0,
			{"charging": charging and index == seat, "finished": rules.phase == Rules.Phase.FINISHED,
			"aiming": charging and index == seat, "charge": power / 100.0,
			"winner": rules.winner == index, "ground_contact": rules.ground_contact(index)})
		world.draw_set_transform(Vector2.ZERO)
		var badge := at - Vector2(0, 55)
		world.draw_circle(badge, 11, INK, true, -1, true)
		_text(world, badge + Vector2(-8, 4), "P%d" % (index + 1), 12, SEAT_COLORS[index])
	if charging:
		var muzzle := rules.muzzle()
		var tip := muzzle + Vector2(cos(deg_to_rad(angle)) * rules.facing[seat], -sin(deg_to_rad(angle))) * 42.0
		world.draw_dashed_line(muzzle, tip, PALE, 2.0, 5.0)
	for i in range(1, trace.size()):
		world.draw_line(trace[i - 1], trace[i], Color(1, .92, .62, float(i) / trace.size() * .56), 2.25, true)
	for ball in rules.flights:
		WeaponArt.projectile(world, shot_id, ball.position, ball.velocity, 0, false, 1.0, blast_time)
	if blast_time < 0.56 and not blast.is_empty():
		WeaponArt.blast(world, shot_id, blast.point, blast_time / 0.56, blast.crater, blast.terrain_hit,
			blast_time, false, false)


func _draw_overlay() -> void:
	if art == null:
		return
	var origin := camera - view / 2.0
	_layer(overlay, "may-gan", -origin * factors.z)
	if hud:
		_hud(origin)


func _hud(origin: Vector2) -> void:
	overlay.draw_rect(Rect2(16, 16, 365, 65), Color(INK, 0.94))
	_text(overlay, Vector2(28, 39), title, 23, PALE)
	_text(overlay, Vector2(28, 65), mode, 17, Color.WHITE)
	var map_at := Vector2(view.x - 160, 16)
	overlay.draw_rect(Rect2(map_at, Vector2(144, 81)), Color(INK, 0.92))
	overlay.draw_texture(art.map_texture, map_at)
	overlay.draw_rect(Rect2(map_at + origin / 10, view / 10), Color("#8ab4d1"), false, 1.0)
	for index in 2:
		if not rules.fallen[index]:
			overlay.draw_circle(map_at + rules.feet[index] / 10.0 - Vector2(0.0, 3.0), 2.5, SEAT_COLORS[index])
	for index in 2:
		var hp := rules.health[index]
		var hp_max := rules.max_hp[index]
		var x := 16.0 + 148.0 * index
		var y := view.y - 57.0
		overlay.draw_rect(Rect2(x, y, 138, 41), Color(INK, 0.94))
		overlay.draw_rect(Rect2(x + 10, y + 29, 118, 4), Color("#4a596e"))
		overlay.draw_rect(Rect2(x + 10, y + 29, 118.0 * hp / hp_max, 4), SEAT_COLORS[index])
		_text(overlay, Vector2(x + 10, y + 22), "P%d   %d HP" % [index + 1, hp], 17, SEAT_COLORS[index])
	if charging or not rules.flights.is_empty():
		var x := view.x - 215
		overlay.draw_rect(Rect2(x, view.y - 57, 199, 41), Color(INK, 0.94))
		_text(overlay, Vector2(x + 10, view.y - 31), "%d°   %.2f%%   Gió %+.1f" % [angle, power, rules.wind], 17, PALE)


func _text(canvas: CanvasItem, at: Vector2, content: String, size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	canvas.draw_string_outline(font, at, content, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, INK)
	canvas.draw_string(font, at, content, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
