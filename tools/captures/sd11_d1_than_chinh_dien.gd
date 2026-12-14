extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): the style B front body D1 (try 2, short body,
## art/equipment/body/chuan/body_front.png) under the front head, on every screen that draws the
## standing front view: lobby, Person page, bag preview, room cards, room intro, match HUD.
## Run with tools/capture-script.sh res://tools/captures/sd11_d1_than_chinh_dien.gd [output-dir].
const PortraitRig = preload("res://equipment/avatar_rig.gd")
const PILOT := {"outfit": "outfit_male_pilot", "weapon": "weapon_cannon"}
const PILOT_CAP := {"outfit": "outfit_male_pilot", "hat": "hat_aviator", "weapon": "weapon_cannon"}
const PILOT_GLASSES := {"outfit": "outfit_male_pilot", "hat": "piece_outfit_male_pilot_hat",
	"glasses": "glasses_round", "weapon": "weapon_cannon"}
const LOOKS := [
	["Không mũ", PILOT],
	["Mũ phi công", PILOT_CAP],
	["Mũ · kính tròn", PILOT_GLASSES],
	["Không mũ · kính tròn", {"outfit": "outfit_male_pilot", "glasses": "glasses_round", "weapon": "weapon_cannon"}],
]
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
const LOBBY_SCALE := 3.65
const MODES := ["d1"]

var out_dir := ""


func _initialize() -> void:
	call_deferred("_run")


func _save(name: String, sizes: Array = SIZES) -> void:
	for size in sizes:
		root.size = size
		for frame in range(8):
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)


## Redraw every control under `node` (rigs draw from draw signals) in both modes and save.
func _both(node: Node, name: String) -> void:
	for mode in MODES:
		_redraw(node)
		await _save("%s-%s" % [name, mode])


func _redraw(node: Node) -> void:
	if node is CanvasItem:
		node.queue_redraw()
	for child in node.get_children():
		_redraw(child)


func _draw_sheet(sheet: Node2D, rigs: Array) -> void:
	sheet.draw_rect(Rect2(Vector2.ZERO, Vector2(960, 540)), Color("#9fd3f0"))
	sheet.draw_string(ThemeDB.fallback_font, Vector2(16, 22),
		"D1 lần 2 · cỡ chân dung sảnh (×3,65)",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#122436"))
	for index in range(rigs.size()):
		var x := 120.0 + index * 240.0
		var feet := Vector2(x, 330)
		sheet.draw_line(feet + Vector2(-60, 0), feet + Vector2(60, 0), Color("#3b5c74"), 1.0)
		rigs[index].draw(sheet, feet, 1.0, 26.0, LOBBY_SCALE, {"hide_shadow": true})
		rigs[index].draw(sheet, Vector2(x, 470), 1.0, 26.0, 1.4, {"hide_shadow": true})
		sheet.draw_string(ThemeDB.fallback_font, Vector2(x - 110, 352), LOOKS[index][0],
			HORIZONTAL_ALIGNMENT_CENTER, 220, 11, Color("#122436"))
	sheet.draw_string(ThemeDB.fallback_font, Vector2(16, 500), "Hàng dưới: ×1,4.",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#122436"))


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"

	# 01 · comparison sheet.
	var rigs := []
	for look in LOOKS:
		rigs.append(PortraitRig.new(look[1], Color.WHITE))
	var sheet := Node2D.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sheet.draw.connect(_draw_sheet.bind(sheet, rigs))
	root.add_child(sheet)
	await _save("01-bang")
	sheet.queue_free()

	# 02–04 · lobby, Person page, Bag with the equipment preview (the profile's own loadout).
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	await _both(lobby, "02-sanh")
	lobby.player_menu.open("person")
	await _both(lobby, "03-nhan-vat")
	lobby.player_menu.open("bag")
	lobby.player_menu.browser._set_bag_tab("clothes")
	await _both(lobby, "04-tui-trang-bi")
	lobby.queue_free()
	await process_frame

	# 05–06 · room: seat cards, then the intro stages (P2 mirrored).
	var hub = load("res://ui/hub.tscn").instantiate()
	hub.fighter_loadouts.assign([PILOT_GLASSES, PILOT_CAP])
	root.add_child(hub)
	await process_frame
	await _both(hub, "05-phong-the")
	hub.queue_free()
	await process_frame
	# The countdown runs into the match, so each version opens a fresh room.
	for mode in MODES:
		hub = load("res://ui/hub.tscn").instantiate()
		hub.fighter_loadouts.assign([PILOT_GLASSES, PILOT_CAP])
		root.add_child(hub)
		await process_frame
		# Khiêu chiến countdown: the versus panel shows both fighters (P2 mirrored).
		hub._select_mode(2)
		hub.state.set_ready(1, true)
		hub._on_main_pressed()
		await _save("06-phong-gioi-thieu-%s" % mode)
		hub.queue_free()
		await process_frame

	# 07 · match HUD portraits.
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fighter_loadouts.assign([PILOT_GLASSES, PILOT])
	root.add_child(arena)
	await process_frame
	await _both(arena, "07-hud-tran")
	quit()
