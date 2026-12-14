extends Node2D
## SD-09 image maps (Đoàn Tàu Mây, Đền Đỉnh Gió): painted PNG layers from art/maps/<id>/.
## Back to front: sky and far scenery (parallax), unbreakable ground, breakable ground (dat.png, holes cut per
## pixel), decor, near clouds (parallax, in front of the fighters). The ground's alpha > 100 is what
## tools/alpha_to_terrain.py turned into the MatchRules columns, so a hole cut here in the rule's shape keeps image
## and collision within one 4 px column (gate B check).

const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const SOFT_EDGE := 1.6
const RIM_WIDTH := 6.0
## Scroll factors for sky, far scenery and near clouds; 1.0 moves with the field.
const PARALLAX := {Maps.Id.SKYTRAIN: Vector3(0.06, 0.20, 1.15), Maps.Id.WIND_TEMPLE: Vector3(0.10, 0.30, 1.12)}
## Temple gate pillars are painted wood; a hole there takes the wood rim, everywhere else the rock rim.
const TEMPLE_WOOD := [Rect2(650, 484, 32, 140), Rect2(758, 484, 32, 140)]
const TEMPLE_ROCK := Color("#665269")
const TEMPLE_WOOD_BASE := Color("#743d31")

@export var map_id := Maps.Id.SKYTRAIN
var match_state: Rules

var _soil_texture: Texture2D
var _hard: Texture2D
var _decor: Texture2D
var _soil: Image
## Ground drawn as pieces: the untouched source plus one small texture per cut (the Compatibility renderer cannot
## update part of a texture, and a whole 1440 × 810 upload per blast is wasted work).
var _pieces: Array[Dictionary] = []
var _rims := {}
var _synced_state: Rules
var _cut_count := 0
var _sky: Sprite2D
var _far: Sprite2D
var _near: Sprite2D


func _ready() -> void:
	_soil_texture = _texture("dat")
	_hard = _texture("nen-cung")
	_decor = _texture("trang-tri")
	_sky = _layer("troi", true, 0)
	_far = _layer("canh-xa", true, 0)
	# In a match the near clouds pass in front of the fighters; in a room preview they stay under its caption.
	_near = _layer("may-gan", false, 2 if _in_arena() else 0)
	_reset_ground()


func _texture(name: String) -> Texture2D:
	return load(String(Maps.IMAGE_MAP_DIRS[map_id]).path_join(name + ".png"))


func _layer(name: String, behind: bool, z: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = _texture(name)
	sprite.centered = false
	sprite.show_behind_parent = behind
	sprite.z_index = z
	add_child(sprite)
	return sprite


## The arena scrolls by moving itself (arena.position = view centre − camera). A layer with factor f moves f times
## that on screen, so inside the arena it sits at offset × (f − 1). Map previews outside a match do not scroll.
func _process(_delta: float) -> void:
	if not _in_arena():
		return
	var offset := (get_parent() as Node2D).position
	var factors: Vector3 = PARALLAX[map_id]
	_sky.position = offset * (factors.x - 1.0)
	_far.position = offset * (factors.y - 1.0)
	_near.position = offset * (factors.z - 1.0)


func _in_arena() -> bool:
	return get_parent() != null and get_parent().has_method("view_rect")


## Called through queue_redraw() whenever the terrain may have changed.
func _draw() -> void:
	_sync_craters()
	draw_texture(_hard, Vector2.ZERO)
	for piece in _pieces:
		var rect: Rect2i = piece.rect
		draw_texture_rect_region(piece.texture, Rect2(rect), Rect2(rect.position - piece.origin, rect.size))
	draw_texture(_decor, Vector2.ZERO)


func _sync_craters() -> void:
	var holes: Array[Vector4] = []
	if match_state != null:
		holes = match_state.craters
	if match_state != _synced_state or holes.size() < _cut_count:
		_synced_state = match_state
		_reset_ground()
	for index in range(_cut_count, holes.size()):
		cut(holes[index])
	_cut_count = holes.size()


func _reset_ground() -> void:
	_soil = null
	_cut_count = 0
	_pieces = [{"rect": Rect2i(Vector2i.ZERO, _soil_texture.get_size()), "origin": Vector2i.ZERO,
		"texture": _soil_texture}]


func _image(name: String) -> Image:
	var image := _texture(name).get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	return image


## Erase the ground in the rule's hole shape (half ellipse, or the trapezoid when depth > 0), soften the inner edge to
## alpha ≤ 100 so it stays out of the collision, and paint the material's rim on the ground around it.
func cut(hole: Vector4) -> Rect2i:
	if _soil == null:
		_soil = _image("dat")
	var center := Vector2(hole.x, hole.y)
	var radius := hole.z
	var depth := hole.w
	var extent := radius + RIM_WIDTH + 2.0
	var low := extent if depth <= 0.0 else depth * Rules.TRAPEZOID_RISE + RIM_WIDTH + 2.0
	var high := extent if depth <= 0.0 else depth * (1.0 - Rules.TRAPEZOID_RISE) + RIM_WIDTH + 2.0
	var lo := Vector2i(floori(center.x - extent), floori(center.y - low))
	var hi := Vector2i(ceili(center.x + extent), ceili(center.y + high))
	var dirty := Rect2i(lo, hi - lo).intersection(Rect2i(Vector2i.ZERO, _soil.get_size()))
	if not dirty.has_area():
		return dirty
	var patch := _soil.get_region(dirty)
	var slope := radius * (1.0 - Rules.TRAPEZOID_FLOOR)
	var top := center.y - depth * Rules.TRAPEZOID_RISE
	for x in patch.get_width():
		var dx := dirty.position.x + x + 0.5 - center.x
		for y in patch.get_height():
			var color := patch.get_pixel(x, y)
			if color.a8 == 0:
				continue
			var world := Vector2(dirty.position.x + x + 0.5, dirty.position.y + y + 0.5)
			var dy := world.y - center.y
			# GM-16 half ellipse, depth = radius × CRATER_DEPTH_RATIO; distance ≈ (k − r) / |∇k|.
			var ratio := Rules.CRATER_DEPTH_RATIO
			var k := maxf(Vector2(dx, dy / ratio).length(), 0.0001)
			var distance := (k - radius) / maxf(Vector2(dx, dy / (ratio * ratio)).length() / k, 0.0001)
			if depth > 0.0:
				var incline := (absf(dx) - radius + (world.y - top) * slope / depth)
				incline /= Vector2(1.0, slope / depth).length()
				distance = maxf(top - world.y, maxf(world.y - top - depth, incline))
			if distance <= -SOFT_EDGE:
				patch.set_pixel(x, y, Color.TRANSPARENT)
			elif distance <= 0.0:
				color.a8 = mini(color.a8, roundi(100.0 * (1.0 + distance / SOFT_EDGE)))
				patch.set_pixel(x, y, color)
			elif distance < RIM_WIDTH:
				var rim := _rim(world, dx, dy, depth, radius, distance)
				var alpha := color.a
				color = color.lerp(rim, (1.0 - distance / RIM_WIDTH) * rim.a * 0.88)
				color.a = alpha
				patch.set_pixel(x, y, color)
	_clear_loose_fringe(patch)
	_soil.blit_rect(patch, Rect2i(Vector2i.ZERO, dirty.size), dirty.position)
	_replace_pieces(dirty, patch)
	return dirty


func _rim(world: Vector2, dx: float, dy: float, depth: float, radius: float, distance: float) -> Color:
	if map_id == Maps.Id.WIND_TEMPLE:
		var wooden := TEMPLE_WOOD.any(func(pillar: Rect2) -> bool: return pillar.has_point(world))
		var atlas: Image = _rim_image("vien-ho-go" if wooden else "vien-ho-da")
		# The strip runs along u and across the lip along v. Tile u in field space: an angle-based u stretches
		# into vertical streaks along the straight walls of a trapezoid hole on the stairs (gate B review).
		var u := int(fposmod(world.x + world.y * 0.7, atlas.get_width()))
		var v := mini(atlas.get_height() - 1, int(atlas.get_height() * (0.34 + 0.24 * distance / RIM_WIDTH)))
		var sample := atlas.get_pixel(u, v)
		var base := TEMPLE_WOOD_BASE if wooden else TEMPLE_ROCK
		return Color(base.lerp(sample, sample.a * 0.68), 0.92)
	var atlas: Image = _rim_image("vien-ho-thang" if depth > 0.0 else "vien-ho")
	var mid := Vector2(atlas.get_size()) / 2.0
	var uv := mid + Vector2(dx, dy) * (31.0 / radius)
	return atlas.get_pixelv(Vector2i(uv.clamp(Vector2.ZERO, Vector2(atlas.get_size() - Vector2i.ONE))))


func _rim_image(name: String) -> Image:
	if not _rims.has(name):
		_rims[name] = _image(name)
	return _rims[name]


## Soft edge pixels (alpha 1–100, never collision) left with no solid pixel within 2 px read as thin floating
## threads at a hole's mouth. Clearing them changes the look only; the rules never saw them.
func _clear_loose_fringe(patch: Image) -> void:
	var size := patch.get_size()
	var data := patch.get_data()
	var loose: Array[int] = []
	for y in size.y:
		for x in size.x:
			var alpha := data[(y * size.x + x) * 4 + 3]
			if alpha == 0 or alpha > 100:
				continue
			var held := false
			for ny in range(maxi(0, y - 2), mini(size.y, y + 3)):
				for nx in range(maxi(0, x - 2), mini(size.x, x + 3)):
					if data[(ny * size.x + nx) * 4 + 3] > 100:
						held = true
						break
				if held:
					break
			if not held:
				loose.append(y * size.x + x)
	for at in loose:
		patch.set_pixel(at % size.x, at / size.x, Color.TRANSPARENT)


func _replace_pieces(dirty: Rect2i, patch: Image) -> void:
	var kept: Array[Dictionary] = []
	for piece in _pieces:
		var rect: Rect2i = piece.rect
		var overlap := rect.intersection(dirty)
		if not overlap.has_area():
			kept.append(piece)
			continue
		for strip: Rect2i in [
				Rect2i(rect.position, Vector2i(rect.size.x, overlap.position.y - rect.position.y)),
				Rect2i(rect.position.x, overlap.end.y, rect.size.x, rect.end.y - overlap.end.y),
				Rect2i(rect.position.x, overlap.position.y, overlap.position.x - rect.position.x, overlap.size.y),
				Rect2i(overlap.end.x, overlap.position.y, rect.end.x - overlap.end.x, overlap.size.y)]:
			if strip.has_area():
				kept.append({"rect": strip, "origin": piece.origin, "texture": piece.texture})
	var used := patch.get_used_rect()
	if used.has_area():
		var at := dirty.position + used.position
		kept.append({"rect": Rect2i(at, used.size), "origin": at,
			"texture": ImageTexture.create_from_image(patch.get_region(used))})
	_pieces = kept
