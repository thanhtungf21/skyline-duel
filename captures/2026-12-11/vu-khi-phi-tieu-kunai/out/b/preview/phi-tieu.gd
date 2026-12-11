extends Node2D
## Lớp hình bản nháp Phi Tiêu (cổng B). Luật và bản đồ lấy từ game; sprite nằm trong captures.
## Vệt xé gió, chớp xẹt, vết chém, bụi và khói vẽ bằng mã (vector) để cổng tích hợp chuyển thẳng sang
## battle_weapon_art.gd. Thân và tay P2 dùng lại các lớp đã duyệt của đợt Lu Gạch.
const StyleB = preload("res://equipment/style_b_art.gd")
const Profile = preload("res://equipment/profile_avatar_art.gd")
const Catalog = preload("res://equipment/catalog.gd")

const WHITE := Color("#ffffff")
const WIND := Color("#eaf4ff")
const CREAM := Color("#fff3c4")
const DUST := Color("#ddab79")
const SMOKE := Color("#f4f0e4")

var art: Dictionary
var m: Dictionary
var state
var shooter := 0
var pose := "nghi"
var progress := 0.0
var frame_time := 0.0
var aim := 37.0
var is_pow := false
var boost := false
var reduced := false
var marker_mode := ""
var recent_blast := {}
var blast_age := 0.0
var rounds := {}
var snapshots: Array[Dictionary] = []
var look_pilot: Dictionary
var look_target: Dictionary


func setup() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var pilot := Catalog.starter()
	pilot.erase("hat")
	pilot.erase("glasses")
	look_pilot = Profile.look(pilot)
	look_target = Profile.look({"outfit": "outfit_male_wind_ninja", "hair": "hair_short"})


func vec(data: Array) -> Vector2:
	return Vector2(data[0], data[1])


func _sprite(key: String, at: Vector2, anchor: Vector2, draw_size: Vector2,
		rotation := 0.0, facing := 1.0, tint := Color.WHITE) -> void:
	var texture: Texture2D = art[key]
	draw_set_transform(at, rotation, Vector2(facing, 1.0))
	draw_texture_rect(texture, Rect2(-anchor / texture.get_size() * draw_size, draw_size), false, tint)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _length(key: String, at: Vector2, anchor: Vector2, long_side: float,
		rotation := 0.0, facing := 1.0, tint := Color.WHITE) -> void:
	var size: Vector2 = art[key].get_size()
	_sprite(key, at, anchor, size * (long_side / maxf(size.x, size.y)), rotation, facing, tint)


func _body(key: String, feet: Vector2, facing: float) -> void:
	var z: float = m.p2.ty_le_lop
	_sprite(key, feet, vec(m.p2.chan_lop) * z, art[key].get_size() / z, 0.0, facing)


func _ground(feet: Vector2, facing: float, look: Dictionary, frame: int) -> void:
	var actor := Profile.battle_space(Transform2D(0.0, Vector2(facing, 1), 0.0, feet))
	StyleB.draw_body(self, actor, frame, false, Color.WHITE, look.get("body", 0))
	StyleB.draw_head(self, actor, look, Color.WHITE, 0.0, "")
	draw_set_transform_matrix(Transform2D.IDENTITY)


# ── Đeo lưng ──────────────────────────────────────────────────────────────

func _carry_kunai(feet: Vector2, facing: float, offset: Vector2) -> void:
	var k: Dictionary = m.deo.kunai
	var at := feet + (offset + vec(k.lech)) * Vector2(facing, 1)
	_length("kunai", at, vec(k.neo), k.canh_dai, deg_to_rad(float(k.nghieng)) * facing, facing)


func _carry_star(feet: Vector2, facing: float, offset: Vector2, turn: float) -> void:
	var s: Dictionary = m.deo.shuriken
	_length("shuriken", feet + offset * Vector2(facing, 1), vec(s.neo), s.canh_dai,
			deg_to_rad(float(s.nghieng)) * facing + turn, facing)


func _carry(feet: Vector2, facing: float, with_star := true) -> void:
	var ground := pose.begins_with("bo-")
	var offset := vec(m.p2.eo_bo) if ground else vec(m.p2.eo)
	var turn := (.10 if pose == "bo-a" else .04) * facing if ground else 0.0
	if with_star:
		_carry_star(feet, facing, offset, turn)
	_carry_kunai(feet, facing, offset)


# ── Cầm trên tay ──────────────────────────────────────────────────────────

func _held(feet: Vector2, facing: float, hand_key: String) -> void:
	var offset := vec(m.p2.tay[hand_key])
	if is_pow:
		var s: Dictionary = m.shuriken
		var rotation := deg_to_rad(float(s.goc_cam)) * facing
		if pose == "go":
			offset = vec(m.p2.eo).lerp(Vector2(4, -14), progress)
		if pose == "rung":
			var turn := 0.0 if reduced else TAU * .25 * progress
			rotation += turn * facing
		_length("shuriken", feet + offset * Vector2(facing, 1), vec(s.nam), s.canh_dai_cam, rotation, facing)
		return
	var k: Dictionary = m.kunai
	if pose == "go":
		offset = vec(m.p2.eo).lerp(Vector2(4, -14), progress)
	_length("kunai", feet + offset * Vector2(facing, 1), vec(k.nam), k.canh_dai_cam, 0.0, facing)


func _actor(feet: Vector2, facing: float) -> void:
	var key := "nghi"
	match pose:
		"rut":
			key = "rut"
		"go":
			key = "chuyen" if progress >= .45 else "rut"
		"giu", "rung":
			key = "giu"
		"nha", "bay":
			key = "nha"
	if marker_mode == "dau":
		_body("vung-dau", feet, facing)
		return
	var holds := pose in ["rut", "go", "giu", "rung"]
	if marker_mode == "vat":
		if holds:
			_held(feet, facing, key)
		else:
			_carry(feet, facing)
		return
	# Shuriken chỉ rời lưng khi Pow gỡ; đeo lại ở pha thu. Kunai luôn cài ở dây trừ lúc đang cầm.
	var star_on_back := not is_pow or pose in ["nghi", "bo-a", "bo-b", "deo-lai"]
	var kunai_on_belt := is_pow or pose in ["nghi", "bo-a", "bo-b", "deo-lai", "nha", "bay"]
	if kunai_on_belt:
		_carry(feet, facing, star_on_back)
	elif star_on_back:
		_carry_star(feet, facing, vec(m.p2.eo_bo) if pose.begins_with("bo-") else vec(m.p2.eo), 0.0)
	if pose.begins_with("bo-"):
		_ground(feet, facing, look_pilot, 1 if pose == "bo-a" else 2)
		return
	_body("than-" + key, feet, facing)
	if holds:
		_held(feet, facing, key)
		_body("tay-" + key, feet, facing)


# ── Đạn và vệt xé gió ─────────────────────────────────────────────────────

func _taper(points: PackedVector2Array, width: float, color: Color, alpha: float) -> void:
	var n := points.size() - 1
	for i in n:
		var d := points[i + 1] - points[i]
		if d.length() < 0.001:
			continue
		var t0 := float(i) / n
		var t1 := float(i + 1) / n
		var w0 := width * (1.0 - t0)
		var w1 := width * (1.0 - t1)
		if w0 < 0.02:
			continue
		var normal := Vector2(-d.y, d.x).normalized()
		var quad := PackedVector2Array([points[i] + normal * w0 * .5, points[i + 1] + normal * w1 * .5,
			points[i + 1] - normal * w1 * .5, points[i] - normal * w0 * .5])
		draw_colored_polygon(quad, Color(color, alpha * pow(1.0 - (t0 + t1) * .5, 1.3)))


func _trail_path(at: Vector2, heading: Vector2, length: float, count := 14) -> PackedVector2Array:
	var path := PackedVector2Array()
	for i in count + 1:
		path.append(at - heading * length * float(i) / count)
	return path


func _kunai_trail(at: Vector2, heading: Vector2, grow: float) -> void:
	var v: Dictionary = m.vet.kunai
	var reach: float = float(v.dai) * grow * (.55 if reduced else 1.0)
	if reach < 1.0:
		return
	_taper(_trail_path(at, heading, reach), float(v.rong), Color(v.mau), .84)
	var side := Vector2(-heading.y, heading.x)
	for strand in [[-4.6, 24.0, .59], [4.2, 30.0, .53], [0.0, 56.0, .27]]:
		var origin: Vector2 = at - heading * 9.0 + side * float(strand[0])
		_taper(_trail_path(origin, heading, float(strand[1]) * grow, 8), 1.25, Color(v.gio), float(strand[2]))


func _star_trail(at: Vector2, heading: Vector2, grow: float, rotation: float, facing: float, radius: float) -> void:
	var v: Dictionary = m.vet.shuriken
	var reach: float = float(v.dai) * grow * (.55 if reduced else 1.0)
	if reach < 1.0:
		return
	var path := _trail_path(at, heading, reach)
	_taper(path, radius * float(v.he_so_rong), Color(v.mau_loi), .51)
	_taper(path, radius * .45, Color(v.mau_trang), .75)
	# Bốn mũi cánh: hướng mũi gốc −64° (sprite gốc), lật theo hướng quay mặt rồi xoay theo `rotation`.
	var tip := deg_to_rad(-64.0)
	for blade in 4:
		var local := tip + blade * PI * .5
		var world := (PI - local if facing < 0.0 else local) + rotation
		for k in 14:
			var u0 := float(k) / 14.0
			var u1 := float(k + 1) / 14.0
			var sweep := deg_to_rad(float(v.cung_quet_do))
			var a0 := world - facing * sweep * u0
			var a1 := world - facing * sweep * u1
			var r0 := radius * (1.02 - .12 * u0)
			var r1 := radius * (1.02 - .12 * u1)
			var alpha := .92 * pow(1.0 - u0, 1.4)
			draw_line(at + Vector2.from_angle(a0) * r0, at + Vector2.from_angle(a1) * r1,
				Color(WHITE if k < 5 else CREAM, alpha), maxf(1.0, 2.8 * (1.0 - u0 * .7)), true)


func flight_rotation(velocity: Vector2, facing: float, age: float) -> float:
	var s: Dictionary = m.shuriken
	var spin := 0.0 if reduced else TAU * age * float(s.vong_giay)
	return spin * facing


func _payload(flight: Dictionary, facing: float, age: float) -> void:
	var at: Vector2 = flight.position
	var heading: Vector2 = flight.velocity.normalized()
	var grow := minf(1.0, age / float(m.nhip.chop_phong))
	if is_pow:
		var s: Dictionary = m.shuriken
		var rotation := flight_rotation(flight.velocity, facing, age)
		var radius: float = float(s.canh_dai_bay) * .46
		_star_trail(at, heading, grow, rotation, facing, radius)
		if boost:
			draw_arc(at, float(s.canh_dai_bay) * .73, deg_to_rad(23), deg_to_rad(337), 32, Color("#ffe173"), 1.25, true)
		_length("shuriken", at, vec(s.tam), s.canh_dai_bay, rotation, facing)
	else:
		var k: Dictionary = m.kunai
		_kunai_trail(at, heading, grow)
		if boost:
			draw_arc(at, float(k.canh_dai_bay) * .73, deg_to_rad(23), deg_to_rad(337), 32, Color("#ffe173"), 1.25, true)
		var local := Vector2(flight.velocity.x * facing, flight.velocity.y).angle()
		_length("kunai", at, vec(k.tam), k.canh_dai_bay, local * facing, facing)


func _launch_streak(at: Vector2, heading: Vector2, age: float) -> void:
	if age > float(m.nhip.chop_phong) or reduced:
		return
	var fade := 1.0 - age / float(m.nhip.chop_phong)
	var side := Vector2(-heading.y, heading.x)
	for strand in [[0.0, 26.0 if is_pow else 18.0, 2.2, 1.0, WHITE], [-5.0, 13.0, 1.3, .75, CREAM], [5.0, 13.0, 1.3, .75, CREAM]]:
		var origin: Vector2 = at + side * float(strand[0]) - heading * 4.0
		draw_line(origin, origin - heading * float(strand[1]), Color(strand[4], float(strand[3]) * fade), float(strand[2]), true)


# ── Chạm: chớp xẹt → vết chém → bụi → khói ────────────────────────────────

func _blast() -> void:
	var suffix := "pow" if is_pow else "thuong"
	var timeline: Array = m.nhip["no_" + suffix]
	var total: float = timeline.back()
	if blast_age >= total:
		return
	var p := blast_age / total
	var c: Vector2 = recent_blast.point
	var k := 1.45 if is_pow else 1.0
	var direction := deg_to_rad(-30.0)
	if p < .3:
		var u := p / .3
		var rays := 9 if is_pow else 6
		for i in rays:
			var a := direction + PI + (i - (rays - 1) * .5) * .40
			var length := (10.0 + 8.0 * u) * k
			draw_line(c, c + Vector2.from_angle(a) * length, Color(WHITE, 1.0 - .24 * u), 1.8 * k, true)
		draw_circle(c, 5.0 * k, Color(CREAM, .94))
	if p >= .2 and p < .7:
		var u := (p - .2) / .5
		var fade := 1.0 - u
		var reach := (14.0 + 7.0 * u) * k
		var angles := [-PI * .5 + .62, -PI * .5 - .62] if is_pow else [-PI * .5 + .55, -PI * .5 - .55]
		for a: float in angles:
			var tip := c + Vector2.from_angle(a) * reach
			var start := c - Vector2.from_angle(a) * reach if is_pow else c
			draw_line(start, tip, Color(CREAM, .78 * fade), 3.6 * k, true)
			draw_line(start, tip, Color(WHITE, fade), 1.6 * k, true)
	if p >= .35:
		var u := (p - .35) / .65
		for i in range(-3, 4):
			var a := -PI * .5 + i * .36
			var r := (6.0 + 14.0 * u) * k
			var at := c + Vector2(cos(a) * r, sin(a) * r * .8 - 6.0 * u * (1.0 - absf(i) / 4.0) * k)
			var size := (1.6 - 1.0 * u) * k
			draw_rect(Rect2(at - Vector2.ONE * size, Vector2.ONE * size * 2.0), Color(DUST, .92 * (1.0 - u)))
	if p >= .6:
		var u := (p - .6) / .4
		for i in range(-2, 3):
			var at := c + Vector2(i * 4.5 * k, -6.0 * k - 10.0 * u * k - absf(i) * 1.5)
			draw_circle(at, (3.2 + 4.4 * u) * k, Color(SMOKE, .55 * (1.0 - u)))


func _draw() -> void:
	if art.is_empty():
		return
	var facing: float = state.facing[shooter]
	_actor(state.feet[shooter], facing)
	if not marker_mode.is_empty():
		return
	_ground(state.feet[1 - shooter], -facing, look_target, 0)
	for flight in snapshots:
		var since: float = maxf(0.0, frame_time - float(rounds.get(flight.round, frame_time)))
		_payload(flight, facing, since)
		if pose == "nha" and since < float(m.nhip.chop_phong):
			_launch_streak(flight.position, flight.velocity.normalized(), since)
	if not recent_blast.is_empty():
		_blast()
