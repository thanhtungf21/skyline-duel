extends Node2D
## SD-09 image maps (Đoàn Tàu Mây, Đền Đỉnh Gió): painted PNG layers from art/maps/<id>/.
## Back to front: sky and far scenery (parallax), unbreakable ground, breakable ground (dat.png, holes cut per
## pixel), decor, near clouds (parallax, in front of the fighters). The ground's alpha > 100 is what
## tools/alpha_to_terrain.py turned into the MatchRules columns, so a hole cut here in the rule's shape keeps image
## and collision within one 4 px column (gate B check).

const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
## Ground, decor and hole rims are drawn from art ART_SCALE × the field (tools/upscale_map_layers.py, preset min), so
## at 1080p they are not stretched by the GPU next to the fighters (docs/design/do-net-tran-dau-2026-12-15.md). The
## 1440 × 810 PNGs stay the collision source that terrain.json was made from. Sky, far scenery and near clouds stay 1×:
## their softness reads as depth.
const ART_SCALE := 2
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
## Cuts run on a worker thread: at ART_SCALE a hole is about 4× the pixels of the 1× art (5–15 ms), too long for the
## frame of the blast. The hole shows a frame or two later, under the blast; the rules (collision) cut at once.
var _job := -1
var _job_holes: Array[Vector4] = []
## [dirty rect, patch] per hole, written by the worker and read once the task is done.
var _job_patches: Array = []
var _queued: Array[Vector4] = []
var _sky: Sprite2D
var _far: Sprite2D
var _near: Sprite2D


func _ready() -> void:
	_hard = _texture("nen-cung-2x")
	_decor = _texture("trang-tri-2x")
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
	_poll_job()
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
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE / ART_SCALE)
	draw_texture(_hard, Vector2.ZERO)
	for piece in _pieces:
		var rect: Rect2i = piece.rect
		draw_texture_rect_region(piece.texture, Rect2(rect), Rect2(rect.position - piece.origin, rect.size))
	draw_texture(_decor, Vector2.ZERO)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _sync_craters() -> void:
	var holes: Array[Vector4] = []
	if match_state != null:
		holes = match_state.craters
	if match_state != _synced_state or holes.size() < _cut_count:
		_synced_state = match_state
		_reset_ground()
	for index in range(_cut_count, holes.size()):
		_queued.append(holes[index])
	_cut_count = holes.size()
	_start_job()


func _start_job() -> void:
	if _job != -1 or _queued.is_empty():
		return
	_job_holes = _queued.duplicate()
	_queued.clear()
	_job_patches = []
	_job = WorkerThreadPool.add_task(_run_job, false, "SD-09 map hole")


## Worker thread: only _soil and the patches are touched here; the main thread waits for the task before reading them.
func _run_job() -> void:
	for hole in _job_holes:
		var done := _cut_soil(hole)
		if not done.is_empty():
			_job_patches.append(done)


func _poll_job(wait := false) -> void:
	if _job == -1 or not (wait or WorkerThreadPool.is_task_completed(_job)):
		return
	WorkerThreadPool.wait_for_task_completion(_job)
	_job = -1
	for done: Array in _job_patches:
		_replace_pieces(done[0], done[1])
	_job_patches = []
	queue_redraw()
	_start_job()


## Applies every pending cut now, on this thread (captures, tests, map checks).
func finish_cuts() -> void:
	_sync_craters()
	while _job != -1:
		_poll_job(true)


func _exit_tree() -> void:
	_drop_job()


func _drop_job() -> void:
	if _job != -1:
		WorkerThreadPool.wait_for_task_completion(_job)
		_job = -1
	_job_patches = []
	_queued.clear()


## The ground image is decoded here, at match start, not on the first blast: at ART_SCALE it takes longer than a frame.
## Hole rims are decoded here too: the worker thread must never load a resource (it would wait on this thread).
func _reset_ground() -> void:
	_drop_job()
	if _soil_texture == null:
		_soil_texture = _texture("dat-2x")
	_soil = _image("dat-2x")
	for rim in (["vien-ho-go-2x", "vien-ho-da-2x"] if map_id == Maps.Id.WIND_TEMPLE else ["vien-ho-2x", "vien-ho-thang-2x"]):
		_rim_image(rim)
	_cut_count = 0
	_pieces = [{"rect": Rect2i(Vector2i.ZERO, _soil.get_size()), "origin": Vector2i.ZERO,
		"texture": _soil_texture}]


func _image(name: String) -> Image:
	var image := _texture(name).get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	image.clear_mipmaps()
	return image


## Erase the ground in the rule's hole shape (half ellipse, or the trapezoid when depth > 0), soften the inner edge to
## alpha ≤ 100 so it stays out of the collision, and paint the material's rim on the ground around it. Distances are in
## field units; the returned rect is in pixels of the ART_SCALE ground art. Runs now, after any pending cut.
func cut(hole: Vector4) -> Rect2i:
	finish_cuts()
	var done := _cut_soil(hole)
	if done.is_empty():
		return Rect2i()
	_replace_pieces(done[0], done[1])
	return done[0]


## The pixel work of cut(): erases the hole in _soil and returns [dirty rect, patch], or [] off the art.
func _cut_soil(hole: Vector4) -> Array:
	var center := Vector2(hole.x, hole.y)
	var radius := hole.z
	var depth := hole.w
	var extent := radius + RIM_WIDTH + 2.0
	var low := extent if depth <= 0.0 else depth * Rules.TRAPEZOID_RISE + RIM_WIDTH + 2.0
	var high := extent if depth <= 0.0 else depth * (1.0 - Rules.TRAPEZOID_RISE) + RIM_WIDTH + 2.0
	var lo := Vector2i(floori((center.x - extent) * ART_SCALE), floori((center.y - low) * ART_SCALE))
	var hi := Vector2i(ceili((center.x + extent) * ART_SCALE), ceili((center.y + high) * ART_SCALE))
	var dirty := Rect2i(lo, hi - lo).intersection(Rect2i(Vector2i.ZERO, _soil.get_size()))
	if not dirty.has_area():
		return []
	var patch := _soil.get_region(dirty)
	var slope := radius * (1.0 - Rules.TRAPEZOID_FLOOR)
	var top := center.y - depth * Rules.TRAPEZOID_RISE
	var ratio := Rules.CRATER_DEPTH_RATIO
	var inv_ratio := 1.0 / ratio
	var inv_ratio2 := inv_ratio * inv_ratio
	# distance = (k − radius) / g with g ≤ max(1, 1 / ratio): past `reach`, a pixel is beyond the rim (no-op).
	var reach := radius + RIM_WIDTH * maxf(1.0, inv_ratio)
	var incline_norm := Vector2(1.0, slope / depth).length() if depth > 0.0 else 1.0
	var width := patch.get_width()
	var height := patch.get_height()
	# Raw RGBA8 bytes: four times the pixels of the 1× art, and get_pixel/set_pixel per pixel cost 4× the time.
	var data := patch.get_data()
	for x in width:
		var dx := (dirty.position.x + x + 0.5) / ART_SCALE - center.x
		var dx2 := dx * dx
		for y in height:
			var at := (y * width + x) * 4
			var alpha8 := data[at + 3]
			if alpha8 == 0:
				continue
			var world_y := (dirty.position.y + y + 0.5) / ART_SCALE
			var dy := world_y - center.y
			var distance: float
			if depth > 0.0:
				var incline := (absf(dx) - radius + (world_y - top) * slope / depth) / incline_norm
				distance = maxf(top - world_y, maxf(world_y - top - depth, incline))
			else:
				# GM-16 half ellipse, depth = radius × CRATER_DEPTH_RATIO; distance ≈ (k − r) / |∇k|.
				var k := maxf(sqrt(dx2 + dy * dy * inv_ratio2), 0.0001)
				if k > reach:
					continue
				var grad := sqrt(dx2 + dy * dy * inv_ratio2 * inv_ratio2) / k
				distance = (k - radius) / maxf(grad, 0.0001)
			if distance >= RIM_WIDTH:
				continue
			var world := Vector2(dx + center.x, world_y)
			if distance <= -SOFT_EDGE:
				# Keep the colour: a cleared pixel left white (Color.TRANSPARENT) bled a light seam into the hole's
				# edge through texture filtering and mipmaps.
				data[at + 3] = 0
			elif distance <= 0.0:
				data[at + 3] = mini(alpha8, roundi(100.0 * (1.0 + distance / SOFT_EDGE)))
			elif distance < RIM_WIDTH:
				var rim := _rim(world, dx, dy, depth, radius, distance)
				var color := Color.from_rgba8(data[at], data[at + 1], data[at + 2], alpha8)
				color = color.lerp(rim, (1.0 - distance / RIM_WIDTH) * rim.a * 0.88)
				data[at] = color.r8
				data[at + 1] = color.g8
				data[at + 2] = color.b8
	patch.set_data(width, height, false, Image.FORMAT_RGBA8, data)
	_clear_loose_fringe(patch)
	_soil.blit_rect(patch, Rect2i(Vector2i.ZERO, dirty.size), dirty.position)
	return [dirty, patch]


func _rim(world: Vector2, dx: float, dy: float, depth: float, radius: float, distance: float) -> Color:
	if map_id == Maps.Id.WIND_TEMPLE:
		var wooden := false
		for pillar: Rect2 in TEMPLE_WOOD:
			wooden = wooden or pillar.has_point(world)
		var atlas: Image = _rim_image("vien-ho-go-2x" if wooden else "vien-ho-da-2x")
		# The strip runs along u and across the lip along v. Tile u in field space: an angle-based u stretches
		# into vertical streaks along the straight walls of a trapezoid hole on the stairs (gate B review).
		var u := int(fposmod((world.x + world.y * 0.7) * ART_SCALE, atlas.get_width()))
		var v := mini(atlas.get_height() - 1, int(atlas.get_height() * (0.34 + 0.24 * distance / RIM_WIDTH)))
		var sample := atlas.get_pixel(u, v)
		var base := TEMPLE_WOOD_BASE if wooden else TEMPLE_ROCK
		return Color(base.lerp(sample, sample.a * 0.68), 0.92)
	var atlas: Image = _rim_image("vien-ho-thang-2x" if depth > 0.0 else "vien-ho-2x")
	var mid := Vector2(atlas.get_size()) / 2.0
	var uv := mid + Vector2(dx, dy) * (31.0 * ART_SCALE / radius)
	return atlas.get_pixelv(Vector2i(uv.clamp(Vector2.ZERO, Vector2(atlas.get_size() - Vector2i.ONE))))


func _rim_image(name: String) -> Image:
	if not _rims.has(name):
		_rims[name] = _image(name)
	return _rims[name]


## Soft edge pixels (alpha 1–100, never collision) left with no solid pixel within 2 field units read as thin floating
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
			for ny in range(maxi(0, y - 2 * ART_SCALE), mini(size.y, y + 2 * ART_SCALE + 1)):
				for nx in range(maxi(0, x - 2 * ART_SCALE), mini(size.x, x + 2 * ART_SCALE + 1)):
					if data[(ny * size.x + nx) * 4 + 3] > 100:
						held = true
						break
				if held:
					break
			if not held:
				loose.append(y * size.x + x)
	for at in loose:
		data[at * 4 + 3] = 0
	if not loose.is_empty():
		patch.set_data(size.x, size.y, false, Image.FORMAT_RGBA8, data)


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
		var region := patch.get_region(used)
		# The ground is drawn at 1 / ART_SCALE: a cut piece needs mipmaps like the imported art it replaces.
		region.generate_mipmaps()
		kept.append({"rect": Rect2i(at, used.size), "origin": at, "texture": ImageTexture.create_from_image(region)})
	_pieces = kept
