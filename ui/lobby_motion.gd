extends Control
## Ambient motion for the island lobby (SD-02, MOTION pass 2026-12-09). Everything here is built in
## code from the 960×540 frame, no new art: drifting clouds in the sky margins. Airship bob and
## wind-cave swirl live in ui/lobby_building.gdshader. Only position, scale
## and opacity change. Sits under the building layers and every label.

const FRAME_W := 960.0
## [y, speed px/s, scale, start x, cloud variant]. Bands stay in the sky above and below the island
## so a cloud never covers a building or a label.
const CLOUDS := [[10.0, 12.0, 1.15, 120.0, 0], [34.0, 18.0, 0.8, 640.0, 1],
	[492.0, 14.0, 1.0, 380.0, 1], [514.0, 20.0, 0.7, 830.0, 0]]

var _clouds: Array[Dictionary] = []


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	var variants := [_cloud_texture(1), _cloud_texture(2)]
	for entry: Array in CLOUDS:
		var node := TextureRect.new()
		node.texture = variants[entry[4]]
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		node.stretch_mode = TextureRect.STRETCH_SCALE
		node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		node.size = node.texture.get_size() * entry[2]
		node.position = Vector2(entry[3], entry[0])
		node.modulate.a = 0.92
		add_child(node)
		_clouds.append({"node": node, "speed": entry[1]})


func _process(delta: float) -> void:
	for cloud in _clouds:
		var node: TextureRect = cloud.node
		node.position.x += cloud.speed * delta
		if node.position.x > FRAME_W + 20.0:
			node.position.x = -node.size.x - 20.0


## Flat cartoon cloud: overlapping discs, white top fading to pale blue underside, flat base.
static func _cloud_texture(seed_value: int) -> ImageTexture:
	var width := 200
	var height := 76
	var image := Image.create(width, height, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 7919
	var discs: Array[Vector3] = []
	for index in 6:
		var x := 34.0 + index * 26.0 + rng.randf_range(-6, 6)
		var radius := 17.0 + sin(index * 0.9 + seed_value) * 6.0 + rng.randf_range(0, 5)
		discs.append(Vector3(x, 50.0 - radius * 0.55, radius))
	var base_line := 56.0
	for y in height:
		for x in width:
			var coverage := 0.0
			for disc in discs:
				coverage = maxf(coverage, clampf((disc.z - Vector2(x, y).distance_to(Vector2(disc.x, disc.y))) / 1.6, 0.0, 1.0))
			if y > base_line:
				coverage *= clampf(1.0 - (y - base_line) / 1.6, 0.0, 1.0)
			if coverage <= 0.0:
				continue
			var shade := clampf((y - 22.0) / 34.0, 0.0, 1.0)
			var color := Color("#ffffff").lerp(Color("#cfe3f7"), shade * shade)
			color.a = coverage
			image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)
