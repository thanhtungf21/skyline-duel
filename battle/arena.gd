extends Node2D

const Maps = preload("res://battle/duel_map.gd")
const MatchRules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const WeaponArt = preload("res://equipment/battle_weapon_art.gd")
const LightningArt = preload("res://equipment/lightning_art.gd")
const PowAura = preload("res://equipment/pow_aura.gd")
const RewardBalloonFx = preload("res://battle/reward_balloon_fx.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Economy = preload("res://equipment/economy.gd")
const Profile = preload("res://equipment/profile.gd")
const Level = preload("res://equipment/character_level.gd")
const Admin = preload("res://equipment/admin_tools.gd")
const UI = preload("res://ui/duel_ui.gd")
const HUB := "res://ui/hub.tscn"
const TURN_INTRO_DURATION := 1.5
const IMPACT_DURATION := 0.35
const LAUNCH_FLASH_DURATION := 0.085
const LIGHTNING_FLASH_DURATION := 0.16
const TRAIL_LENGTH := 9
## Damage from one blast at or above this plays the heavy hit pose.
const HEAVY_HIT := 150
const ITEM_COLORS := [Color("#ffd166"), Color("#ff9f43"), Color("#7bdff2"), Color("#9fe3ff"), Color("#c3f584"),
	Color("#ff7b6b"), Color("#ff5d5d"), Color("#ffb347"), Color("#ff9b88"), Color("#ff8b79"), Color("#ff6b64"),
	Color("#7fe3c4"), Color("#ffcb70")]
const SKILL_COLORS := [Color("#8ecae6")]
const RAGE_COLOR := Color("#ff5d5d")
## SD-12 GM-17: DDTank41 `ArrowView` turns the gun 1° on the key press (`WeaponInfo.ROTATITON_SPEED`),
## waits `ANGLE_NEXTCHANGE_TIME` (100 ms), then turns 1° each frame while the key stays down. The Flash
## client is taken at 25 fps, the rate of its 0.04 s flight step, so a held key turns 25° a second.
const AIM_STEP := 1.0
const AIM_REPEAT_DELAY := 0.1
const AIM_REPEAT_INTERVAL := 0.04
## SD-12 GM-17: `EnergyView` adds `SHOOT_FORCE_STEP` (20 of 2000, so 1%) each frame, so the force is always
## a whole percent. At 25 fps one step lands every 0.04 s and the bar fills in 4.0 s.
const POWER_STEP := 0.01
const CHARGE_TICK := 0.04
## Time to fill the power bar from 0 to 100%.
const CHARGE_SECONDS := CHARGE_TICK / POWER_STEP
const FREEZE_COLOR := Color("#9fe3ff")
## Bay moves the shooter at once when the plane lands, like DDTank41 (ActionType.TRANSLATE only sets the
## position), and the turn changes as after any shot. Streaks flash at both spots without holding the turn.
const TELEPORT_FLASH_DURATION := 0.3
const FREEZE_PROJECTILE := preload("res://art/items/freeze_projectile.png")
const ITEM_NAMES := ["+1", "+2", "x3", "Băng", "Bay", "+30%", "+50%", "Hạt nhân", "+10%", "+20%", "+40%", "Đổi gió", "Kích nộ"]
## SD-07 D7 Nuclear impact, in seconds from the hit: a short hit-stop, a white flash, a shockwave that grows to the
## real damage radius, a fireball and a mushroom cloud, and a decaying camera shake. Reduced motion keeps only a
## still ring at the damage radius over the crater, with no shake and a soft flash.
const NUKE_HIT_STOP := 0.08
const NUKE_FLASH := 0.09
const NUKE_WAVE := 0.45
const NUKE_FIREBALL := 0.6
const NUKE_DURATION := 1.2
const NUKE_REDUCED_RING := 0.6
const NUKE_SHAKE := 0.35
const NUKE_SHAKE_PIXELS := 9.0
## Falls caused by a Nuclear blast start after the flash, so the drop reads as a result of the blast.
const NUKE_FALL_DELAY := 0.2
const NUKE_COLOR := Color("#ffb347")
## Part of the view between the top HUD row and the bottom dock, where trails and the ghost path are drawn.
const FIELD_TOP_INSET := 110.0
const FIELD_BOTTOM_INSET := 112.0
## Camera (SD-12 GM-11): the field is wider than the view. While aiming the camera frames the seat on turn, a
## little ahead of where it faces; in flight it leads the middle bullet; after a volley it holds on the impact,
## then moves to the next seat. The player can look elsewhere from the minimap or with V until they charge.
## The arena node itself is offset by the camera, not a Camera2D, so the scroll never shifts other canvases (the
## room behind a test arena, for instance); the HUD sits on its own CanvasLayer and stays still.
const VIEW := Maps.VIEW_SIZE
## Map art node per Maps.Id, in that order.
const MAP_NODES := ["WindTemple", "Skytrain"]
const KNEEL_HUD_RISE := 4.0
## SD-12 playtest 2026-12-15: when two fighters stand close their overhead badges overlap. The seat on
## turn keeps its badge; the other one rises a row (disc top to HP bar bottom, plus a pixel) and slides
## there at BADGE_LIFT_RATE (about 0.15 s to settle).
const BADGE_ROW := 30.0
const BADGE_LIFT_RATE := 20.0
## MB-18 P2 aim gauge, at 960×540 from the feet of a right-facing fighter. Colours follow the match
## dock (ui/match_hud.gd: DOCK_TRACK, DOCK_FILL, GAUGE_MUTED, AMBER, MAP_FRAME).
const AIM_GAUGE_PIVOT := Vector2(43, -14)
const AIM_GAUGE_LABEL := Vector2(70, -45)
const AIM_GAUGE_RADIUS := 23.0
## Other label places, tried in turn when the label would cover an HP badge: above the 90° tip of the arc
## (upright offset from the pivot), then past the end of the 0° tick (distance along it).
const AIM_GAUGE_TOP_LABEL := Vector2(14, -54)
const AIM_GAUGE_SIDE_LABEL := 42.0
const AIM_GAUGE_NEEDLE := 19.0
## Most 2 px forward steps the gauge takes to clear the shooter's own HP badge on a steep slope.
const AIM_GAUGE_CLEAR_STEPS := 24
const AIM_GAUGE_EDGE := Color("#152233")
const AIM_GAUGE_PLATE := Color("#283b53")
const AIM_GAUGE_MUTED := Color("#abcedc")
const AIM_GAUGE_OWN := Color("#ffc87c")
const AIM_GAUGE_TEXT := Color("#fff4da")
const AIM_GAUGE_FONT = preload("res://art/fonts/baloo_extrabold.tres")
const CAMERA_AIM_RATE := 5.0
const CAMERA_FLIGHT_RATE := 9.0
const CAMERA_LEAD := 0.22
const CAMERA_HOLD := 0.6
const CAMERA_LOOK_AHEAD := 150.0
const CAMERA_LIFT := 40.0
## Floating damage numbers (SD-12 GM-10): one per bullet that takes HP, like Gunny's ShootPercentView.
## A plain hit rises and fades; a critical hit pops larger in red on a golden burst plate, as Gunny backs its red
## critical digits with a frame, so the burst shape (not only colour) marks it.
const POPUP_DURATION := 0.9
const CRIT_POPUP_DURATION := 1.15
const POPUP_FADE := 0.3
const POPUP_RISE := 34.0
const CRIT_POPUP_RISE := 12.0
## Crit pop: grow from 0.5 to the peak, then settle at 1.0.
const CRIT_POP_IN := 0.12
const CRIT_POP_SETTLE := 0.24
const CRIT_POP_PEAK := 1.25
const POPUP_SIZE := 22
const CRIT_POPUP_SIZE := 34
const SELF_POPUP_SIZE := 18
const POPUP_COLOR := Color("#fff4da")
## Gunny's critical digits are an orange-yellow gradient on a red plate; the font digit is stacked in three bands.
const CRIT_POPUP_COLOR := Color("#ffb020")
const CRIT_POPUP_TOP := Color("#fff08a")
const CRIT_POPUP_BOTTOM := Color("#ff5a00")
const SELF_POPUP_COLOR := Color("#d9c8ff")
const POPUP_OUTLINE := Color("#17263c")
const CRIT_POPUP_OUTLINE := Color("#2a0508")
## Burst plate behind a critical number: a squashed star in gold with a warm core and a dark rim.
const CRIT_BURST_POINTS := 14
const CRIT_BURST_PAD := 12.0
const CRIT_BURST_INNER := 0.74
const CRIT_BURST_SQUASH := 0.56
const CRIT_BURST_FILL := Color("#d4141c")
const CRIT_BURST_CORE := Color("#8f0c14")
const CRIT_BURST_RIM := Color("#2a0508")
## Numbers start above the seat badge; bullets of one volley fan out sideways and stack upward.
const POPUP_HEAD_OFFSET := 84.0
const POPUP_JITTER := [0.0, -24.0, 24.0]
const POPUP_STACK := 22.0
## A critical number on its burst plate needs more room above the next one.
const CRIT_POPUP_STACK := 50.0
const POPUP_TOP := 26.0
## Keep numbers clear of the item column on the right edge of the field.
const POPUP_SIDE_MARGIN := 40.0
const POPUP_RIGHT_MARGIN := 175.0
## Practice target info card (ui/match_hud.gd refresh): 161 × 60 at feet.x − 81, feet.y − 153, kept inside the field.
## The HUD draws above the arena, so target numbers sit left of the card instead of under it (review R2).
const PRACTICE_CARD_LEFT := 81.0
const PRACTICE_CARD_TOP := 153.0
const PRACTICE_CARD_HEIGHT := 60.0
const PRACTICE_CARD_MAX_X := Maps.VIEW_SIZE.x - 170.0
const PRACTICE_POPUP_GAP := 62.0

## SD-12 GM-17: only Space charges, as in DDTank41 `EnergyView`; a click on the ruler moves the mark.
enum ChargeSource { NONE, KEYBOARD }
const HEALTH_TRAIL_HOLD := 0.35
const HEALTH_TRAIL_RATE := 8.0
const HEALTH_TRAIL_COLOR := Color("#fff1d6", 0.85)

@export var map_id := Maps.DEFAULT_MAP
@export var practice := false
## Room tab to return to (hub `Mode`: 0 Trận đơn, 1 Phòng tập, 2 Khiêu chiến).
var room_mode := 0
## Map the room had selected; Trận đơn plays a random map but returns to this one. -1 = `map_id`.
var room_map := -1
var duel_items_enabled := true
var purchased_loadouts: Array = []
var fair_mode := false
var fighter_loadouts: Array[Dictionary] = []
## Slots each seat hides on its figure (Túi · Ẩn), set by the room; looks only, stats unchanged.
var fighter_hidden: Array[PackedStringArray] = [PackedStringArray(), PackedStringArray()]
## Team of each seat from the room (SD-12 GM-18), passed to the rules as the seat config "team".
var fighter_teams := PackedInt32Array([0, 1])

@onready var hud = $Overlay/HUD

var match_state: MatchRules
var angle := 45.0
var aim_key_direction := 0
var aim_repeat_remaining := 0.0
var power := 0.0
var charge_source := ChargeSource.NONE
var charge_returning := false
## Time since the last 1% charge step.
var charge_clock := 0.0
## Space went down while the seat was walking; the charge starts once the walk keys are up.
var charge_waiting := false
var impact_time := 0.0
## Recent explosions and the launch flash are derived from simulation events.
var blasts: Array[Dictionary] = []
var teleport_visual: Dictionary = {}
## The Nuclear explosion on screen: point, radius and age in seconds. Empty when none.
var nuke_fx := {}
var hit_stop := 0.0
var shake_time := 0.0
var launch_flash: Dictionary = {}
var damage_popups: Array[Dictionary] = []
var volley_health := Vector2i.ZERO
var volley_notes := PackedStringArray()
var volley_special_succeeded := false
var last_shot := "Bấm ? hoặc H để xem hướng dẫn."
## One pose rig per seat. Rigs only read rule state and events, never change them.
var rigs: Array = []
var rig_feet := PackedVector2Array([Vector2.ZERO, Vector2.ZERO])
## SD-11 HK-2: Pow aura per seat while its Rage bar is full (appearance only). Strength eases in and out,
## burst age runs from the moment the bar fills (-1 = none), and one clock drives the random flashes.
const POW_AURA_HEIGHT := 50.0
const POW_AURA_IN := 0.15
const POW_AURA_OUT := 0.2
var pow_strength := PackedFloat32Array([0.0, 0.0])
var pow_burst := PackedFloat32Array([-1.0, -1.0])
var pow_full := [false, false]
var pow_time := 0.0
## Seat that fired the volley in flight, for the shooter's reaction when it lands.
var volley_shooter := 0
var round_age := 0.0
## Recent positions by flight lane, one snapshot per simulation step.
var trail: Array[Dictionary] = []
## Sấm Sét v2 (SD-11): trail particles {pos, born, pow, dir, key} on `lightning_clock`, the last emit time per
## flight key, burnt crater marks {point, radius, pow, volley, shape}, the volleys fired so far (soot and
## embers fade per later volley, since the turn passes the moment a shot lands), and the additive glow layer.
var lightning_particles: Array[Dictionary] = []
var lightning_emit := {}
var lightning_clock := 0.0
var lightning_marks: Array[Dictionary] = []
var lightning_volley := 0
var _lightning_glow: Node2D
## Whether the latest blast cut the ground; the terrain is already cut when the miss line is written.
var _last_blast_hit_ground := false
## SD-07 reward balloon, drawn behind the fighters and shots.
var _balloon_fx: RewardBalloonFx
## Practice: full path of the shot in flight, and of the previous resolved shot.
var shot_path := PackedVector2Array()
var ghost_path := PackedVector2Array()
var ghost_label := ""
## Admin preview (SD-14, debug builds): after Admin · Tính bắn, a red path follows the angle and the power
## mark (or the live charge) until the turn ends.
var admin_trace := false
var admin_turn := -1
var admin_path := PackedVector2Array()
var admin_impact := Vector2.INF
var _admin_key := ""
## Overhead HP bars keep the lost part as a pale trail, like the HUD bars (ui-flow 2026-12-07):
## per seat, the trail ratio, the hold seconds left and the last HP ratio seen.
var health_trail := PackedFloat32Array([1.0, 1.0])
var health_hold := PackedFloat32Array([0.0, 0.0])
var health_seen := PackedFloat32Array([-1.0, -1.0])
## Current rise of each seat's overhead badge, in px (see BADGE_ROW).
var badge_lift := PackedFloat32Array([0.0, 0.0])
var shot_label := ""
var reward_match_id := ""
var reward_bonuses: Array = []
## Experience P1 earned in the finished duel and the cumulative experience before it (SD-13 LV-3).
var reward_xp := 0
## Character level of each seat for the overhead badge (SD-13 LV-4); 0 in practice.
var seat_levels := PackedInt32Array([0, 0])
var reward_xp_before := 0
var selected_reward_card := -1
var reward_claimed := false
var _inventory_profile: Dictionary
## Centre of the field the camera shows, moved once per simulation step.
var camera_center := VIEW / 2.0
var camera_hold := 0.0
## The player looks at camera_manual_center (minimap) or at the other seat (V) until they charge or the turn ends.
var camera_manual := false
var camera_manual_center := Vector2.ZERO
var camera_peek := false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if not practice:
		reward_match_id = Profile.new_id()
	if fighter_loadouts.is_empty():
		fighter_loadouts = [Catalog.starter(), Catalog.starter(1)]
	Profile.remove_expired_items(fighter_loadouts[0])
	for index in range(fighter_loadouts.size()):
		fighter_loadouts[index] = Catalog.demo_loadout(Catalog.playable_loadout(fighter_loadouts[index]))
	_inventory_profile = Profile.load_profile()
	_balloon_fx = RewardBalloonFx.new()
	_balloon_fx.show_behind_parent = true
	add_child(_balloon_fx)
	_start_rules()
	_make_rigs()
	_snap_camera()
	_lightning_glow = Node2D.new()
	var glow_material := CanvasItemMaterial.new()
	glow_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_lightning_glow.material = glow_material
	_lightning_glow.draw.connect(func() -> void: _draw_lightning(_lightning_glow, true))
	add_child(_lightning_glow)
	for id in MAP_NODES.size():
		get_node(MAP_NODES[id]).visible = id == map_id
	hud.angle_selected.connect(_set_angle)
	hud.skill_requested.connect(_use_skill)
	hud.item_requested.connect(_use_item)
	hud.bag_requested.connect(_use_bag)
	hud.restart_requested.connect(_request_restart)
	hud.hub_requested.connect(_request_return)
	hud.skills_toggled.connect(_toggle_skills)
	hud.wind_requested.connect(_reroll_wind)
	hud.admin_aim_requested.connect(_admin_calculate_aim)
	hud.rage_requested.connect(_use_rage)
	hud.pass_requested.connect(_pass_turn)
	hud.surrender_requested.connect(_surrender)
	hud.help_opened.connect(_cancel_aim_input)
	hud.reward_requested.connect(_claim_duel_reward)
	hud.camera_requested.connect(_look_at_point)
	hud.configure(practice, match_state.items_enabled, fighter_loadouts.duplicate(true), fighter_hidden,
		match_state.teams)
	_refresh_hud()


var intro_remaining := 0.0
var intro_turn := -1
## Seat of the last turn banner; the same seat again means it got an extra turn.
var intro_seat := -1
var intro_extra := false


func _input(event: InputEvent) -> void:
	if not is_node_ready() or not event is InputEventKey or hud.reward_open():
		return
	if intro_remaining > 0.0:
		get_viewport().set_input_as_handled()
		return
	if event.keycode == KEY_H:
		if event.is_pressed() and not event.is_echo():
			hud.set_help_open(not hud.help_open())
	elif hud.help_open():
		if event.keycode == KEY_ESCAPE and event.is_pressed() and not event.is_echo():
			hud.set_help_open(false)
		elif event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
			return
	elif event.keycode == KEY_D and event.ctrl_pressed and event.shift_pressed and Admin.enabled():
		if event.is_pressed() and not event.is_echo():
			_admin_calculate_aim()
	elif event.keycode == KEY_SPACE:
		if not event.is_echo():
			if event.is_pressed():
				_start_charge(ChargeSource.KEYBOARD)
			else:
				charge_waiting = false
				_release_charge(ChargeSource.KEYBOARD)
	elif event.keycode in [KEY_UP, KEY_DOWN, KEY_W, KEY_S] and not event.ctrl_pressed:
		# SD-12 GM-17: W/S turn the gun like ↑/↓, as in DDTank41 `ArrowView`.
		if not event.is_echo():
			var direction := 1 if event.keycode in [KEY_UP, KEY_W] else -1
			if event.is_pressed() and (match_state.phase == MatchRules.Phase.AIM or _can_aim_next_round()):
				aim_key_direction = direction
				aim_repeat_remaining = AIM_REPEAT_DELAY
				_adjust_angle(direction * AIM_STEP)
			elif not event.is_pressed() and aim_key_direction == direction:
				aim_key_direction = 0
	else:
		return
	get_viewport().set_input_as_handled()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if hud.reward_open():
		if event.is_pressed() and event.keycode == KEY_ESCAPE and not hud.reward_room.disabled:
			_return_to_hub()
		elif event.is_pressed() and event.keycode == KEY_R and reward_claimed:
			_restart()
		return
	match event.keycode:
		KEY_ESCAPE:
			if event.is_pressed():
				_request_return()
		KEY_R:
			if event.is_pressed():
				_request_restart()
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8:
			if event.is_pressed():
				hud.request_combat_slot(event.keycode - KEY_1)
		KEY_F:
			if event.is_pressed():
				_use_item(MatchRules.Item.TELEPORT)
		KEY_G:
			# SD-12 GM-17: W turns the gun now, so the practice wind reroll moved to G.
			if event.is_pressed():
				_reroll_wind()
		KEY_Q:
			if event.is_pressed():
				_use_rage()
		KEY_P:
			if event.is_pressed():
				_pass_turn()
		KEY_V:
			if event.is_pressed():
				_toggle_peek()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_cancel_aim_input()


func _cancel_aim_input() -> void:
	aim_key_direction = 0
	charge_returning = false
	charge_waiting = false
	if charge_source != ChargeSource.NONE:
		charge_source = ChargeSource.NONE
		power = 0.0


func _physics_process(_delta: float) -> void:
	_sync_turn_intro()
	_update_admin_path()
	_advance_health_trails()
	_advance_badge_lifts()
	if not teleport_visual.is_empty():
		teleport_visual.age += MatchRules.STEP
		if teleport_visual.age >= TELEPORT_FLASH_DURATION or match_state.feet[teleport_visual.seat] != teleport_visual.to:
			teleport_visual.clear()
	_advance_pow_aura()
	_advance_lightning()
	if not nuke_fx.is_empty():
		nuke_fx.age += MatchRules.STEP
		if nuke_fx.age >= (NUKE_REDUCED_RING if Rig.reduced_motion else NUKE_DURATION):
			nuke_fx.clear()
	if hit_stop > 0.0:
		# Freeze the field for a beat on a Nuclear impact; the flash keeps drawing.
		hit_stop -= MatchRules.STEP
		queue_redraw()
		return
	shake_time = maxf(0.0, shake_time - MatchRules.STEP)
	_advance_rigs()
	impact_time = maxf(0.0, impact_time - MatchRules.STEP)
	if not launch_flash.is_empty():
		launch_flash.time -= MatchRules.STEP
		if launch_flash.time <= 0.0:
			launch_flash.clear()
	for blast in blasts:
		blast.time -= MatchRules.STEP
	blasts = blasts.filter(func(blast: Dictionary) -> bool: return blast.time > 0.0)
	for popup in damage_popups:
		popup.age += MatchRules.STEP
	damage_popups = damage_popups.filter(func(popup: Dictionary) -> bool: return popup.age < popup.duration)
	match match_state.phase:
		MatchRules.Phase.AIM:
			if intro_remaining > 0.0:
				intro_remaining = maxf(0.0, intro_remaining - MatchRules.STEP)
			elif not hud.help_open():
				if charge_source == ChargeSource.NONE and match_state.advance_aim_clock():
					_cancel_aim_input()
					angle = clampf(angle, match_state.min_angle(), match_state.max_angle())
					last_shot = "Hết thời gian ngắm."
					_release_camera()
					_consume_events()
				else:
					_advance_aim()
		MatchRules.Phase.FLIGHT:
			round_age += MatchRules.STEP
			_advance_round_aim()
			_advance_shot()
	_update_camera(MatchRules.STEP)
	# SD-09: let a fall play out before the reward cards cover the field.
	if (not practice and match_state.phase == MatchRules.Phase.FINISHED and not hud.reward_open()
			and not rigs[0].is_falling() and not rigs[1].is_falling()):
		reward_bonuses = Economy.REWARD_GOLD_BONUSES.duplicate()
		reward_bonuses.shuffle()
		_grant_duel_xp()
		hud.show_rewards(match_state, reward_xp_before, reward_xp)
		if match_state.finish_reason == "surrender" and match_state.winner != 0:
			reward_claimed = true
	_refresh_hud()
	queue_redraw()


## SD-13 L3–L5: only P1 (the local profile) earns experience, once per finished duel, and plays at its own level
## against a P2 of the same level. Leaving early never reaches this point, so it earns nothing.
## Rage full → aura on (with a ring the moment it fills); the Pow shot spends the bar and the aura eases
## out. Practice has no Rage, and a knocked-out seat shows nothing.
func _advance_pow_aura() -> void:
	pow_time += MatchRules.STEP
	for seat in 2:
		var full := not practice and match_state.rage[seat] >= MatchRules.MAX_RAGE and match_state.health[seat] > 0
		if full and not pow_full[seat]:
			pow_burst[seat] = 0.0
		pow_full[seat] = full
		if full:
			pow_strength[seat] = minf(1.0, pow_strength[seat] + MatchRules.STEP / POW_AURA_IN)
		else:
			pow_strength[seat] = maxf(0.0, pow_strength[seat] - MatchRules.STEP / POW_AURA_OUT)
		if pow_burst[seat] >= 0.0:
			pow_burst[seat] += MatchRules.STEP
			if pow_burst[seat] > PowAura.BURST_TIME:
				pow_burst[seat] = -1.0


func _grant_duel_xp() -> void:
	reward_xp_before = int(Profile.load_profile().get("xp", 0))
	var level := Level.level_for_xp(reward_xp_before)
	var won := match_state.winner == 0
	var knockouts := 1 if won and match_state.health[1] == 0 else 0
	if match_state.finish_reason == "surrender" and not won:
		reward_xp = 0
		return
	var xp := Level.duel_xp(won, match_state.damage_dealt[0], knockouts, level, level)
	var result := Economy.grant_duel_xp(reward_match_id, xp)
	if result == OK:
		reward_xp = xp
	elif result == ERR_ALREADY_EXISTS:
		reward_xp = Economy.paid_duel_xp(reward_match_id)
		reward_xp_before -= reward_xp
	else:
		reward_xp = 0
	_inventory_profile = Profile.load_profile()


func _start_rules() -> void:
	var configs: Array[Dictionary] = []
	# SD-13 L3: the local profile is P1; P2 plays at P1's level until accounts arrive with SD-06.
	var level := 0 if practice else Profile.character_level(_inventory_profile)
	seat_levels = PackedInt32Array([level, level])
	for seat in fighter_loadouts.size():
		var profile := _inventory_profile if seat == 0 else {"items": []}
		# The Fair room keeps catalog combat stats and uses the same body-specific launch point.
		var config := Economy.weapon_config(fighter_loadouts[seat]) if fair_mode and not practice \
			else Economy.weapon_combat(profile, fighter_loadouts[seat], level)
		config = config.duplicate()
		config.team = fighter_teams[seat] if seat < fighter_teams.size() else seat
		configs.append(config)
	if practice:
		configs[1] = {}
	# The Fair room is a test bed: it never applies the rookie wind lock (levels 1-9 keep calm air), so wind stays testable at level 1.
	var rule_levels := PackedInt32Array([0, 0]) if fair_mode and not practice else seat_levels
	match_state = MatchRules.new(randi(), map_id, practice, practice or duel_items_enabled, 0, 0, configs, rule_levels)
	if not practice and purchased_loadouts.size() == 2:
		match_state.set_bags(purchased_loadouts)
	angle = clampf(angle, match_state.min_angle(), match_state.max_angle())
	for node: String in MAP_NODES:
		get_node(node).match_state = match_state
	_balloon_fx.match_state = match_state
	_balloon_fx.clear()
	_redraw_map()

## Map art nodes in arena.tscn, indexed by Maps.Id.
func _redraw_map() -> void:
	for node: String in MAP_NODES:
		get_node(node).queue_redraw()


func _make_rigs() -> void:
	rigs.clear()
	for index in range(2):
		var look := fighter_loadouts[index].duplicate(true)
		var rig := Rig.new(Catalog.fitting_look(look), UI.PLAYERS[index], index * 1.3)
		rig.hidden = fighter_hidden[index] if index < fighter_hidden.size() else PackedStringArray()
		rigs.append(rig)
		rig_feet[index] = _feet(index)


func _facing(index: int) -> float:
	return match_state.facing[index]


func _feet(index: int) -> Vector2:
	return match_state.feet[index]


func _advance_rigs() -> void:
	for index in range(2):
		var feet := _feet(index)
		var distance := absf(feet.x - rig_feet[index].x) if match_state.phase == MatchRules.Phase.AIM and index == match_state.active else 0.0
		rigs[index].advance_ground(MatchRules.STEP, match_state.health[index] > 0, distance)
		rigs[index].advance_weapon(MatchRules.STEP, match_state.phase == MatchRules.Phase.AIM
			and charge_source != ChargeSource.NONE and index == match_state.active)
		rig_feet[index] = feet
		# SD-11 draft: the Bay shot throws the paper plane from the hand (DDTank41/Gunny throw pose).
		rigs[index].fly_throw = match_state.ammo == MatchRules.Ammo.TELEPORT and (index == match_state.active
			or (match_state.phase == MatchRules.Phase.FLIGHT and index == volley_shooter))


func _advance_aim() -> void:
	if aim_key_direction != 0:
		aim_repeat_remaining -= MatchRules.STEP
		if aim_repeat_remaining <= 0.0:
			aim_repeat_remaining += AIM_REPEAT_INTERVAL
			angle = clampf(angle + aim_key_direction * AIM_STEP, match_state.min_angle(), match_state.max_angle())
	if charge_source != ChargeSource.NONE:
		_advance_charge()
		return
	var walk := _walk_input()
	if charge_waiting and walk == 0:
		charge_waiting = false
		_start_charge(ChargeSource.KEYBOARD)
		return
	_walk(walk)


## SD-12 GM-17: ←/→ or A/D walk, as in DDTank41 `GameLocalPlayer` (`VK_LEFT`/`VK_A`, `VK_RIGHT`/`VK_D`).
## Ctrl keeps D for the admin shot calculator.
func _walk_input() -> int:
	var letters := not Input.is_physical_key_pressed(KEY_CTRL)
	var right := Input.is_physical_key_pressed(KEY_RIGHT) or (letters and Input.is_physical_key_pressed(KEY_D))
	var left := Input.is_physical_key_pressed(KEY_LEFT) or (letters and Input.is_physical_key_pressed(KEY_A))
	return int(right) - int(left)


func _advance_round_aim() -> void:
	if aim_key_direction == 0:
		return
	if not _can_aim_next_round():
		aim_key_direction = 0
		return
	aim_repeat_remaining -= MatchRules.STEP
	if aim_repeat_remaining <= 0.0:
		aim_repeat_remaining += AIM_REPEAT_INTERVAL
		_adjust_angle(aim_key_direction * AIM_STEP)


## One 1% step every CHARGE_TICK: up to 100%, back down from there, and the turn is lost at 0%, as
## DDTank41 `EnergyView.calcForce` does each frame.
func _advance_charge() -> void:
	charge_clock += MatchRules.STEP
	if charge_clock < CHARGE_TICK - 0.0001:
		return
	charge_clock -= CHARGE_TICK
	var limit := 0.0 if charge_returning else 1.0
	var percent := roundi(power * 100.0) + (-1 if charge_returning else 1)
	power = clampi(percent, 0, 100) / 100.0
	if not is_equal_approx(power, limit):
		return
	power = limit
	if not charge_returning:
		charge_returning = true
		return
	_cancel_aim_input()
	if match_state.expire_aim():
		angle = clampf(angle, match_state.min_angle(), match_state.max_angle())
		last_shot = "Lực về 0 · Mất lượt."
		_release_camera()
		_consume_events()
	else:
		last_shot = "Lực về 0 · Thử lại."


## Walk one step and say which items or skills the walk just priced out (SD-12 GM-7).
func _walk(direction: int) -> void:
	if direction == 0:
		return
	var before := _affordable()
	match_state.move_active(direction)
	if not match_state.practice and match_state.phase == MatchRules.Phase.AIM and match_state.walk_left() <= 0.0:
		last_shot = "Thể lực không đủ để di chuyển."
		return
	var after := _affordable()
	var lost: Array[String] = []
	for name: String in before:
		if not after.has(name):
			lost.append(name)
	if not lost.is_empty():
		last_shot = "Hết thể lực cho %s." % ", ".join(lost)


## Names of the items and skills the active seat could still use.
func _affordable() -> Array[String]:
	var names: Array[String] = []
	for item in range(ITEM_NAMES.size()):
		if match_state.can_use_item(item):
			names.append(ITEM_NAMES[item])
	if match_state.can_use_skill(MatchRules.Skill.GUARD):
		names.append("Khiên")
	return names


func _adjust_angle(amount: float) -> void:
	_set_angle(angle + amount)


func _set_angle(value: float) -> void:
	if match_state.phase == MatchRules.Phase.AIM:
		angle = clampf(value, match_state.min_angle(), match_state.max_angle())
		_refresh_hud()
		queue_redraw()
	elif _can_aim_next_round() and match_state.aim_next_round(volley_shooter, value):
		angle = match_state.next_round_angle()
		last_shot = _next_round_note()
		_refresh_hud()
		queue_redraw()


## SD-12 GM-14: while +1/+2 rounds wait, the shooter re-aims them with ↑/↓ or the dial.
func _can_aim_next_round() -> bool:
	return match_state.next_round_pending() and not hud.help_open()


func _next_round_note() -> String:
	var total := match_state.next_round_number() + match_state.rounds_left - 1
	return "Viên %d/%d · ↑/↓ chỉnh góc · %d°" % [match_state.next_round_number(), total,
		roundi(match_state.next_round_angle())]


func _admin_calculate_aim() -> void:
	if (not Admin.enabled() or hud.help_open() or match_state.phase != MatchRules.Phase.AIM
			or charge_source != ChargeSource.NONE):
		return
	if match_state.ammo != MatchRules.Ammo.NORMAL or match_state.spread or match_state.pow_spread():
		last_shot = "Chọn đạn thường một tia để tính bắn."
	else:
		var solution := match_state.find_aim_solution(angle)
		if solution.is_empty():
			last_shot = "Không có góc và lực trúng theo hướng này."
		else:
			angle = solution.angle
			hud.power_mark = float(solution.power) / 100.0
			var hit := "Trúng thẳng" if solution.direct else "Trúng vùng nổ"
			last_shot = "%d° · Lực %d · %s" % [roundi(angle), solution.power, hit]
			if solution.self_hit:
				last_shot += " · Có thể tự trúng"
	admin_trace = true
	admin_turn = match_state.turn
	_admin_key = ""
	_update_admin_path()
	_refresh_hud()
	queue_redraw()


## Recompute the admin path when the angle, power, position, facing or wind change; clear it once the turn moves on.
func _update_admin_path() -> void:
	if admin_trace and (match_state.phase != MatchRules.Phase.AIM or match_state.turn != admin_turn
			or not Admin.enabled()):
		admin_trace = false
	var charging := charge_source != ChargeSource.NONE
	var preview_power: float = snappedf(power, POWER_STEP) if charging else hud.power_mark
	if not admin_trace or preview_power < 0.0:
		if not admin_path.is_empty():
			admin_path = PackedVector2Array()
			admin_impact = Vector2.INF
			_admin_key = ""
			queue_redraw()
		return
	var key := "%s|%s|%s|%s|%s|%d" % [angle, preview_power, match_state.feet[match_state.active],
		match_state.facing[match_state.active], match_state.wind, match_state.terrain.size()]
	if key == _admin_key:
		return
	_admin_key = key
	var trace := match_state.aim_path(angle, preview_power)
	admin_path = trace.get("path", PackedVector2Array())
	admin_impact = trace.get("impact", Vector2.INF)
	queue_redraw()


func _use_skill(skill: int) -> void:
	if not match_state.use_skill(skill):
		_explain_block("Khiên", hud.skill_block_text(match_state, skill))
		return
	rigs[match_state.active].play_item(SKILL_COLORS[skill])
	last_shot = "Đã bật Khiên."
	_refresh_hud()
	queue_redraw()


## SD-02 4.3: a key or click on a slot that cannot be used says why on the feedback line, while aiming.
func _explain_block(title: String, reason: String) -> void:
	if match_state.phase != MatchRules.Phase.AIM or reason.is_empty():
		return
	last_shot = "%s · %s" % [title, reason]
	_refresh_hud()


## SD-07: a used item is final; pressing its slot or key again only repeats why.
func _use_item(item: int) -> void:
	if not match_state.use_item(item):
		var title: String = "Bay sẵn có" if item == MatchRules.Item.TELEPORT else ITEM_NAMES[item]
		_explain_block(title, hud.item_block_text(match_state, item))
		return
	_item_used(item)


## A carry slot from the room's bag: one use each; a bought Bay leaves the built-in recharge alone.
func _use_bag(slot: int) -> void:
	var item := match_state.bag_item(slot)
	if not match_state.use_bag(slot):
		var title: String = ITEM_NAMES[item] if item >= 0 else "Ô túi %d" % (slot + 1)
		_explain_block(title, hud.bag_block_text(match_state, slot))
		return
	_item_used(item)
	if item == MatchRules.Item.TELEPORT:
		last_shot = "Đã dùng Bay mua. Giữ–thả Space để bắn."
		_refresh_hud()


func _item_used(item: int) -> void:
	last_shot = "Đã dùng %s." % ITEM_NAMES[item]
	if item == MatchRules.Item.TELEPORT:
		last_shot = "Đã dùng Bay. Giữ–thả Space để bắn."
	if item == MatchRules.Item.WIND:
		last_shot = "Đổi gió: gió đảo chiều, sức gió giữ nguyên."
	if item == MatchRules.Item.RAGE_UP:
		last_shot = "Kích nộ: Nộ %d/%d." % [match_state.rage[match_state.active], MatchRules.MAX_RAGE]
	rigs[match_state.active].play_item(ITEM_COLORS[item])
	if MatchRules.DAMAGE_BONUS.has(item):
		var names := match_state.damage_items.map(func(picked: int) -> String: return ITEM_NAMES[picked])
		last_shot = "%s  ·  Sát thương ×%s" % [" và ".join(names),
			String.num(match_state.damage_multiplier(match_state.weapons[match_state.active]), 2).replace(".", ",")]
	angle = clampf(angle, match_state.min_angle(), match_state.max_angle())
	_refresh_hud()
	queue_redraw()


func _use_rage() -> void:
	if not match_state.use_rage():
		_explain_block("Nộ", hud.rage_block_text(match_state))
		return
	last_shot = "Đã bật Nộ."
	rigs[match_state.active].play_item(RAGE_COLOR)
	_refresh_hud()


func _surrender(player: int) -> void:
	if match_state.surrender(player):
		_cancel_aim_input()
		hud.set_help_open(false)
		_refresh_hud()
		queue_redraw()


func _pass_turn() -> void:
	var player := match_state.active
	if hud.help_open() or charge_source != ChargeSource.NONE or not match_state.pass_turn():
		return
	_cancel_aim_input()
	_release_camera()
	angle = clampf(angle, match_state.min_angle(), match_state.max_angle())
	last_shot = "P%d bỏ lượt  ·  +%d Nộ" % [player + 1, MatchRules.PASS_RAGE]
	_consume_events()
	_append_notes(true)
	_refresh_hud()


func _start_charge(source: ChargeSource) -> void:
	if match_state.phase == MatchRules.Phase.AIM and charge_source == ChargeSource.NONE:
		# DDTank41 starts the charge only once the fighter stands still (`!isMoving`).
		if _walk_input() != 0:
			charge_waiting = true
			return
		charge_source = source
		charge_returning = false
		charge_clock = 0.0
		power = 0.0
		_release_camera()
		_refresh_hud()


func _release_charge(source: ChargeSource) -> void:
	if charge_source != source:
		return
	charge_source = ChargeSource.NONE
	charge_returning = false
	aim_key_direction = 0
	power = snappedf(power, POWER_STEP)
	volley_health = Vector2i(match_state.health[0], match_state.health[1])
	volley_notes.clear()
	volley_special_succeeded = false
	volley_shooter = match_state.active
	_last_blast_hit_ground = false
	match_state.fire(angle, power)
	_consume_events()
	hud.last_power = power
	last_shot = _next_round_note() if match_state.next_round_pending() else "Đang chờ điểm rơi…"
	trail.clear()
	_snapshot_trail()
	shot_path.clear()
	shot_path.append(match_state.projectile)
	shot_label = "%d° · Lực %d" % [roundi(angle), roundi(power * 100.0)]
	_refresh_hud()
	queue_redraw()


func _advance_shot() -> void:
	if not match_state.advance_shot():
		return
	_consume_events()
	if match_state.phase == MatchRules.Phase.FLIGHT:
		_snapshot_trail()
		if not match_state.has_impact:
			shot_path.append(match_state.projectile)
		return

	power = 0.0
	camera_hold = CAMERA_HOLD
	_release_camera()
	if match_state.has_impact and not shot_path.is_empty() and shot_path[shot_path.size() - 1] != match_state.impact:
		shot_path.append(match_state.impact)
	if practice:
		ghost_path = shot_path.duplicate()
		ghost_label = shot_label
	angle = clampf(angle, match_state.min_angle(), match_state.max_angle())
	if not match_state.has_impact:
		last_shot = "Phát trước: %s  ·  Ra ngoài sân" % shot_label if practice else "Phát bắn ra ngoài sân."
		_append_notes(false)
		rigs[volley_shooter].play_shake()
		return
	impact_time = IMPACT_DURATION
	var damage := volley_health - Vector2i(match_state.health[0], match_state.health[1])
	if not volley_special_succeeded and (damage[1 - volley_shooter] == 0 or damage[volley_shooter] > 0):
		rigs[volley_shooter].play_shake()
	_report_damage(damage)
	_append_notes(damage != Vector2i.ZERO)


func _snapshot_trail() -> void:
	var points := {}
	for flight in match_state.flights:
		points[Vector2i(flight.get("round", 0), flight.lane)] = flight.position
	trail.append(points)
	if trail.size() > TRAIL_LENGTH:
		trail.remove_at(0)


func _volley_weapon() -> String:
	return match_state.weapons[volley_shooter].get("id", "standard")


## Turn rule events into effects and short notes for the feedback line.
func _consume_events() -> void:
	var events := match_state.take_events()
	var nuclear := events.any(func(event: Dictionary) -> bool: return event.type == "blast" and event.get("nuclear", false))
	for event in events:
		match event.type:
			"launch":
				round_age = 0.0
				if event.round == 0:
					lightning_volley += 1
				rigs[volley_shooter].play_fire(angle)
				var id := _volley_weapon()
				if (id == "standard" or WeaponArt.ITEMS.has(id)) and match_state.flights[0].ammo == MatchRules.Ammo.NORMAL:
					var flight: Dictionary = match_state.flights[match_state.flights.size() >> 1]
					var duration := LIGHTNING_FLASH_DURATION if id == "lightning" else LAUNCH_FLASH_DURATION
					launch_flash = {"id": id, "point": flight.position, "pow": match_state.rage_armed,
						"direction": flight.velocity, "time": duration, "duration": duration}
				# GM-14: rounds overlap on a 1.0 s clock, so a launch neither pauses the flight nor clears trails.
				if event.round > 0:
					last_shot = _next_round_note() if match_state.next_round_pending() else "Đang chờ điểm rơi…"
			"terrain_changed":
				_redraw_map()
				for mark in lightning_marks:
					mark.erase("shape")
			"blast":
				if event.get("nuclear", false):
					nuke_fx = {"point": event.point, "radius": event.radius, "age": 0.0}
					hit_stop = NUKE_HIT_STOP
					shake_time = NUKE_SHAKE
					volley_notes.append("Hạt nhân")
				var crit: Array = event.get("crit", [false, false])
				if true in crit and not "Bạo kích" in volley_notes:
					volley_notes.append("Bạo kích")
				_last_blast_hit_ground = event.terrain_hit
				blasts.append({"point": event.point, "time": IMPACT_DURATION, "color": Color(1.0, 0.78, 0.45),
					"id": _volley_weapon(), "crater": event.crater, "radius": event.radius, "terrain_hit": event.terrain_hit,
					"pow": match_state.rage_armed})
				if _volley_weapon() == "lightning" and event.terrain_hit and event.crater > 0.0 and not event.nuclear:
					lightning_marks.append({"point": event.point, "radius": event.crater, "pow": match_state.rage_armed,
						"volley": lightning_volley})
				for index in range(2):
					if event.lost[index] > 0:
						var side := signf(_feet(index).x - event.point.x)
						rigs[index].play_hit(event.lost[index] >= HEAVY_HIT, side, _facing(index), crit[index])
						_spawn_damage_popup(index, event.lost[index], crit[index])
			"freeze":
				blasts.append({"point": event.point, "time": IMPACT_DURATION, "color": FREEZE_COLOR})
				volley_special_succeeded = event.hit
				volley_notes.append("P%d bị đóng băng" % (event.target + 1) if event.hit else "Băng trượt")
			"thaw":
				var expired := events.any(func(other: Dictionary) -> bool:
					return other.type == "skip_turn" and other.player == event.target)
				blasts.append({"point": match_state.feet[event.target], "time": IMPACT_DURATION,
					"ice_thaw": "melt" if expired else "shatter"})
				volley_notes.append("P%d tan băng" % (event.target + 1))
			"teleport":
				volley_special_succeeded = event.ok
				if event.ok and event.from != event.to:
					if not Rig.reduced_motion:
						teleport_visual = {"seat": volley_shooter, "from": event.from, "to": event.to, "age": 0.0}
					volley_notes.append("P%d đã bay tới chỗ mới" % (volley_shooter + 1))
				elif event.ok:
					volley_notes.append("Bay đáp tại chỗ")
				else:
					volley_notes.append("Không có chỗ đáp")
			"fall":
				rigs[event.player].start_fall(event.from, event.to, NUKE_FALL_DELAY if nuclear else 0.0)
				if event.out:
					volley_notes.append("P%d rơi khỏi sân" % (event.player + 1))
			"extra_turn":
				volley_notes.append("P%d được thêm một lượt" % (event.player + 1))
			"balloon_spawn":
				_balloon_fx.bloom()
			"balloon_pickup":
				_balloon_fx.pop(event.point)
				hud.play_balloon_reward(get_global_transform_with_canvas() * event.point, event.item, event.player)
				volley_notes.append("P%d nhặt bóng thưởng" % (event.player + 1))
			"skip_turn":
				volley_notes.append("P%d bỏ lượt vì đóng băng" % (event.player + 1))


## Freeze, thaw, teleport and skipped turns replace a plain miss line or follow the damage summary.
func _append_notes(dealt_damage: bool) -> void:
	if volley_notes.is_empty():
		return
	var notes := "  ·  ".join(volley_notes)
	last_shot = "%s  ·  %s" % [last_shot, notes] if dealt_damage else notes
	volley_notes.clear()


func _report_damage(damage: Vector2i) -> void:
	if practice:
		var result := "Bia mất %d HP" % damage[1] if damage[1] > 0 else _miss_reason()
		if match_state.health[1] == 0 and match_state.shots_to_break == match_state.shots:
			result = "Phá bia sau %d phát!" % match_state.shots
		last_shot = "Phát trước: %s  ·  %s" % [shot_label, result]
		# Review R3: angle and power plus "Bạo kích" overflow the feedback line; the ghost path already shows the aim.
		var crit_note := volley_notes.find("Bạo kích")
		if crit_note >= 0:
			volley_notes.remove_at(crit_note)
			last_shot = "%s  ·  Bạo kích" % result
		return
	var hits := PackedStringArray()
	for index in range(2):
		if damage[index] > 0:
			hits.append("P%d mất %d HP" % [index + 1, damage[index]])
	last_shot = _miss_reason() if hits.is_empty() else "  ·  ".join(hits)


func _miss_reason() -> String:
	if _last_blast_hit_ground:
		return "Chạm toa tàu" if map_id == Maps.Id.SKYTRAIN else "Chạm đá"
	return "Trượt bia" if practice else "Ngoài tầm sát thương"


func _toggle_skills() -> void:
	if not practice or match_state.phase != MatchRules.Phase.AIM:
		return
	match_state.set_skills_enabled(not match_state.skills_enabled)
	last_shot = "Đã bật kỹ năng Tăng sát thương." if match_state.skills_enabled else "Đã tắt kỹ năng."
	_refresh_hud()


func _reroll_wind() -> void:
	if not practice or match_state.phase != MatchRules.Phase.AIM:
		return
	match_state.reroll_wind()
	last_shot = "Đã đổi gió. Chỉnh lại góc và lực."
	_refresh_hud()


func _request_restart() -> void:
	if not practice and match_state.phase != MatchRules.Phase.FINISHED:
		_surrender(0)
		return
	_restart()


func _request_return() -> void:
	if not practice and match_state.phase != MatchRules.Phase.FINISHED:
		_surrender(0)
		return
	_return_to_hub()


func _restart() -> void:
	_cancel_aim_input()
	teleport_visual.clear()
	if practice:
		match_state.reset_target()
		_redraw_map()
		ghost_path.clear()
		ghost_label = ""
		shot_path.clear()
		trail.clear()
		power = 0.0
		charge_source = ChargeSource.NONE
		impact_time = 0.0
		blasts.clear()
		_clear_lightning()
		nuke_fx.clear()
		hit_stop = 0.0
		shake_time = 0.0
		damage_popups.clear()
		launch_flash.clear()
		hud.last_power = -1.0
		last_shot = "Đã đặt lại bia và đổi gió."
		_snap_camera()
		_refresh_hud()
		queue_redraw()
		return
	reward_match_id = Profile.new_id()
	selected_reward_card = -1
	reward_claimed = false
	if purchased_loadouts.size() == 2:
		purchased_loadouts = [[], []]
	hud.close_rewards()
	hud.clear_balloon_rewards()
	angle = 45.0
	_start_rules()
	intro_turn = -1
	intro_seat = -1
	intro_extra = false
	intro_remaining = 0.0
	power = 0.0
	charge_source = ChargeSource.NONE
	impact_time = 0.0
	blasts.clear()
	_clear_lightning()
	nuke_fx.clear()
	hit_stop = 0.0
	shake_time = 0.0
	damage_popups.clear()
	launch_flash.clear()
	last_shot = "Bấm ? hoặc H để xem hướng dẫn."
	hud.last_power = -1.0
	_make_rigs()
	_snap_camera()
	trail.clear()
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner:
		focus_owner.release_focus()
	_refresh_hud()
	queue_redraw()


func _return_to_hub() -> void:
	var room: Control = load(HUB).instantiate()
	room.mode = 1 if practice else room_mode
	room.selected_map = room_map if room_map >= 0 else map_id
	room.duel_items_enabled = duel_items_enabled
	room.fair_mode = fair_mode
	get_tree().change_scene_to_node(room)


## Detect playable turns by turn number, including consecutive turns for the same seat.
func _sync_turn_intro() -> void:
	if not practice and match_state.phase == MatchRules.Phase.AIM and intro_turn != match_state.turn:
		intro_turn = match_state.turn
		intro_extra = intro_seat == match_state.active
		intro_seat = match_state.active
		intro_remaining = TURN_INTRO_DURATION
		_cancel_aim_input()
		var focus_owner := get_viewport().gui_get_focus_owner()
		if focus_owner:
			focus_owner.release_focus()
	if match_state.phase != MatchRules.Phase.AIM:
		intro_remaining = 0.0


func _refresh_hud() -> void:
	_sync_turn_intro()
	hud.show_turn_intro(intro_remaining, TURN_INTRO_DURATION, match_state.active, Rig.reduced_motion, intro_extra)
	hud.view_rect = view_rect()
	hud.camera_look = (hud.CameraLook.OPPONENT if camera_peek
			else hud.CameraLook.FIELD if camera_manual else hud.CameraLook.SEAT)
	hud.refresh(match_state, angle, snappedf(power, POWER_STEP), charge_source != ChargeSource.NONE, last_shot)
	if match_state.phase == MatchRules.Phase.AIM and charge_source == ChargeSource.NONE and not rigs.is_empty():
		if rigs[match_state.active]._walk > 0.15 and not hud.help_open():
			var direction := "trái" if _facing(match_state.active) < 0.0 else "phải"
			hud.status_label.text = "Lượt %d/%d  ·  P%d  ·  Bò %s" % [match_state.turn, MatchRules.MAX_TURNS, match_state.active + 1, direction]


## Field rectangle the camera shows.
## SD-11 MB-18 P2: read-only aim gauge beside the fighter who aims (an arc 0–90° with a needle and the
## rounded angle). The weapon keeps a fixed pose, so this is where the aim shows on the field; the dock
## dial stays the control. Shown while aiming and while +1/+2 rounds can be re-aimed, hidden in flight,
## at the end and when the shooter is outside the view. Local seats all read as the player's own turn.
func _draw_aim_gauge() -> void:
	var seat := -1
	var value := angle
	if match_state.phase == MatchRules.Phase.AIM:
		seat = match_state.active
	elif _can_aim_next_round():
		seat = volley_shooter
		value = match_state.next_round_angle()
	if seat < 0 or match_state.health[seat] <= 0 or (practice and seat == 1):
		return
	var facing := _facing(seat)
	var feet: Vector2 = rigs[seat].visual_feet(_feet(seat))
	var view := view_rect()
	if not view.has_point(feet):
		return
	var own := true
	var layout := _aim_gauge_layout(seat, feet, facing, view)
	var pivot: Vector2 = layout.pivot
	var label: Vector2 = layout.label
	var tilt: float = layout.tilt
	var ink := AIM_GAUGE_OWN if own else AIM_GAUGE_MUTED
	# SD-12 GM-17: the gun angle is read from the body, so the arc turns with the body on a slope, as the
	# DDTank41 aim sector does; the needle then points along the real shot.
	var arc := _aim_gauge_arc(pivot, facing, tilt)
	draw_polyline(arc, AIM_GAUGE_EDGE, 3.0, true)
	draw_polyline(arc, AIM_GAUGE_MUTED, 1.0, true)
	for degrees in range(0, 91, 15):
		var direction := _gauge_direction(degrees, facing, tilt)
		var inner := pivot + direction * (17.0 if degrees % 45 == 0 else 19.5)
		draw_line(inner, pivot + direction * AIM_GAUGE_RADIUS, AIM_GAUGE_EDGE, 2.7, true)
		draw_line(inner, pivot + direction * AIM_GAUGE_RADIUS, AIM_GAUGE_MUTED, 1.0, true)
	var needle := _gauge_direction(value, facing, tilt) * AIM_GAUGE_NEEDLE
	draw_line(pivot, pivot + needle, AIM_GAUGE_EDGE, 4.0, true)
	draw_line(pivot, pivot + needle, ink, 2.0, true)
	draw_circle(pivot, 3.0, AIM_GAUGE_EDGE, true, -1, true)
	draw_circle(pivot, 1.8, ink, true, -1, true)
	var plate := StyleBoxFlat.new()
	plate.bg_color = AIM_GAUGE_PLATE
	plate.border_color = AIM_GAUGE_EDGE
	plate.set_border_width_all(1)
	plate.set_corner_radius_all(4)
	draw_style_box(plate, _aim_gauge_plate(label))
	# SD-12: the label reads the shot elevation (gun angle plus body tilt), as the dock dial does.
	var shown := match_state.shot_angle(seat, value, facing)
	draw_string(AIM_GAUGE_FONT, label + Vector2(-16, 5), "%d°" % roundi(shown), HORIZONTAL_ALIGNMENT_CENTER,
		32, 14, AIM_GAUGE_TEXT if own else AIM_GAUGE_MUTED)


func _gauge_direction(degrees: float, facing: float, tilt := 0.0) -> Vector2:
	return (Vector2.from_angle(-deg_to_rad(degrees)) * Vector2(facing, 1)).rotated(tilt)


func _aim_gauge_arc(pivot: Vector2, facing: float, tilt: float) -> PackedVector2Array:
	var arc := PackedVector2Array()
	for step in range(25):
		arc.append(pivot + _gauge_direction(step * 90.0 / 24.0, facing, tilt) * AIM_GAUGE_RADIUS)
	return arc


func _aim_gauge_plate(label: Vector2) -> Rect2:
	return Rect2(label - Vector2(16, 10), Vector2(32, 20))


## Where the field aim gauge sits: `pivot` of the arc, centre of the `label` plate and the body `tilt`.
## Playtest 2026-12-17: the gauge stays on the shooter's body, in front of the face, like the DDTank41
## aim sector. The pivot offset turns with the body on a slope (as `MatchRules.muzzle_at` does) and moves
## past a long weapon; the label keeps an upright offset from the pivot so it reads level. The gauge does
## not dodge fighters: it is drawn over them. Only the label moves, above the arc or past the 0° tick,
## when it would cover an HP badge. The group shifts as little as it must to stay inside the
## field, clear of the top bar and the dock.
func _aim_gauge_layout(seat: int, feet: Vector2, facing: float, view: Rect2) -> Dictionary:
	var tilt := match_state.ground_contact(seat).get_rotation()
	var reach: Rect2 = rigs[seat].fixed_pose().get("bounds", Rect2())
	var forward := Vector2(maxf(0.0, reach.end.x - 37.0), 0)
	var pivot := feet + ((AIM_GAUGE_PIVOT + forward) * Vector2(facing, 1)).rotated(tilt)
	var badges: Array[Rect2] = []
	for index in range(2):
		if practice and index == 1:
			continue
		badges.append(_hud_badge_rect(index))
	# Playtest 2026-12-17: walking up a steep slope the arc turns back with the body and its 90° end
	# crosses the shooter's own HP badge and level text. The group then slides forward, level, in 2 px
	# steps until the arc clears that badge.
	var own_badge := _hud_badge_rect(seat).grow(2)
	for step in range(AIM_GAUGE_CLEAR_STEPS):
		if not _aim_gauge_covers(pivot, facing, tilt, own_badge):
			break
		pivot.x += facing * 2.0
	var places: Array[Vector2] = [pivot + (AIM_GAUGE_LABEL - AIM_GAUGE_PIVOT) * Vector2(facing, 1),
		pivot + AIM_GAUGE_TOP_LABEL * Vector2(facing, 1),
		pivot + _gauge_direction(0.0, facing, tilt) * AIM_GAUGE_SIDE_LABEL]
	var label := places[0]
	for place in places:
		var clear := true
		for badge in badges:
			clear = clear and not _aim_gauge_plate(place).intersects(badge)
		if clear:
			label = place
			break
	var arc := _aim_gauge_arc(pivot, facing, tilt)
	var bounds := _aim_gauge_plate(label)
	for point in arc:
		bounds = bounds.expand(point)
	bounds = bounds.expand(pivot)
	var field := Rect2(view.position + Vector2(8, 102), view.size - Vector2(16, 184))
	var shift := Vector2(
		clampf(0.0, field.position.x - bounds.position.x, maxf(field.position.x - bounds.position.x, field.end.x - bounds.end.x)),
		clampf(0.0, field.position.y - bounds.position.y, maxf(field.position.y - bounds.position.y, field.end.y - bounds.end.y)))
	return {"pivot": pivot + shift, "label": label + shift, "tilt": tilt}


## Whether the arc, its ticks or the needle area of the gauge at `pivot` reach into `rect`.
func _aim_gauge_covers(pivot: Vector2, facing: float, tilt: float, rect: Rect2) -> bool:
	for step in range(25):
		var direction := _gauge_direction(step * 90.0 / 24.0, facing, tilt)
		for radius in [AIM_GAUGE_RADIUS, 12.0]:
			if rect.has_point(pivot + direction * radius):
				return true
	return rect.has_point(pivot)


## Centre of the P1/P2 disc above a fighter; the HP bar hangs below it and the level text to its right.
func _hud_badge_center(index: int) -> Vector2:
	return _hud_badge_base(index) - Vector2(0, badge_lift[index])


## Badge centre before the rise that keeps it off the other fighter's badge.
func _hud_badge_base(index: int) -> Vector2:
	var rig = rigs[index]
	var badge: Vector2 = rig.visual_feet(_feet(index)) + Vector2(0, -52 if rig._profile_look().is_empty() else -64)
	if rig.kneeling_throw():
		badge.y -= KNEEL_HUD_RISE
	return badge


## Area of a fighter's overhead badge: disc, HP bar and the level text when shown, 1 px around.
func _hud_badge_rect(index: int) -> Rect2:
	return _hud_badge_area(index, _hud_badge_center(index))


func _hud_badge_area(index: int, center: Vector2) -> Rect2:
	var width := 66.0 if seat_levels[index] > 0 else 54.0
	return Rect2(center + Vector2(-27, -12), Vector2(width, BADGE_ROW))


## Rise that puts the badge of the seat not on turn a full row above the other badge while the two
## overlap sideways; 0 for the seat on turn and when they are apart.
func _badge_lift_target(index: int) -> float:
	if practice or index == match_state.active:
		return 0.0
	var other := 1 - index
	var own := _hud_badge_base(index)
	var theirs := _hud_badge_base(other)
	var own_area := _hud_badge_area(index, own)
	var their_area := _hud_badge_area(other, theirs)
	if own_area.end.x <= their_area.position.x or their_area.end.x <= own_area.position.x:
		return 0.0
	return maxf(0.0, own.y - (theirs.y - BADGE_ROW))


func _advance_badge_lifts() -> void:
	for seat in range(2):
		var target := _badge_lift_target(seat)
		if absf(badge_lift[seat] - target) < 0.05:
			if badge_lift[seat] != target:
				badge_lift[seat] = target
				queue_redraw()
			continue
		badge_lift[seat] = lerpf(badge_lift[seat], target, 1.0 - exp(-MatchRules.STEP * BADGE_LIFT_RATE))
		queue_redraw()


func view_rect() -> Rect2:
	return Rect2(camera_center - VIEW / 2.0, VIEW)


func _field() -> Rect2:
	var view := view_rect()
	return Rect2(view.position + Vector2(0, FIELD_TOP_INSET), Vector2(VIEW.x, VIEW.y - FIELD_TOP_INSET - FIELD_BOTTOM_INSET))


func _clamp_center(point: Vector2) -> Vector2:
	var half := VIEW / 2.0
	return point.clamp(half, Vector2(Maps.WIDTH, Maps.HEIGHT) - half)


func _camera_target() -> Vector2:
	match match_state.phase:
		MatchRules.Phase.FLIGHT:
			if match_state.flights.is_empty():
				return camera_center
			var flight: Dictionary = match_state.flights[match_state.flights.size() >> 1]
			return flight.position + flight.velocity * CAMERA_LEAD
		MatchRules.Phase.AIM:
			if camera_hold > 0.0:
				return camera_center
			if camera_manual:
				return camera_manual_center
			var seat := 1 - match_state.active if camera_peek else match_state.active
			return _feet(seat) + Vector2(_facing(seat) * CAMERA_LOOK_AHEAD, -CAMERA_LIFT)
	return camera_center


func _update_camera(delta: float) -> void:
	camera_hold = maxf(0.0, camera_hold - delta)
	var target := _clamp_center(_camera_target())
	if Rig.reduced_motion:
		camera_center = target
	else:
		var rate := CAMERA_FLIGHT_RATE if match_state.phase == MatchRules.Phase.FLIGHT else CAMERA_AIM_RATE
		camera_center = camera_center.lerp(target, 1.0 - exp(-rate * delta))
	_apply_camera()


func _apply_camera() -> void:
	position = VIEW / 2.0 - camera_center + _shake_offset()


## Decaying shake after a Nuclear impact, plus the light Sấm Sét shake (2 px, Pow 4 px).
## Deterministic per frame so captures repeat.
func _shake_offset() -> Vector2:
	if Rig.reduced_motion:
		return Vector2.ZERO
	var offset := Vector2.ZERO
	for blast in blasts:
		if blast.get("id", "") == "lightning":
			offset += LightningArt.shake(IMPACT_DURATION - blast.time, blast.get("pow", false))
	if shake_time <= 0.0:
		return offset
	var strength := NUKE_SHAKE_PIXELS * shake_time / NUKE_SHAKE
	var phase := (NUKE_SHAKE - shake_time) * 60.0
	return offset + Vector2(sin(phase * 2.3), cos(phase * 1.7)) * strength


## Jump straight to the seat on turn, for a new match or a practice reset.
func _snap_camera() -> void:
	camera_hold = 0.0
	_release_camera()
	camera_center = _clamp_center(_camera_target())
	_apply_camera()


func _release_camera() -> void:
	camera_manual = false
	camera_peek = false


func _look_at_point(point: Vector2) -> void:
	if match_state.phase != MatchRules.Phase.AIM or charge_source != ChargeSource.NONE or hud.help_open():
		return
	camera_hold = 0.0
	camera_peek = false
	camera_manual = true
	camera_manual_center = point


func _toggle_peek() -> void:
	if match_state.phase != MatchRules.Phase.AIM or charge_source != ChargeSource.NONE or hud.help_open():
		return
	camera_hold = 0.0
	camera_peek = not camera_peek and not camera_manual
	camera_manual = false


func _claim_duel_reward(card: int) -> void:
	if match_state.finish_reason == "surrender" and match_state.winner != 0:
		return
	if not hud.reward_open() or reward_claimed or card < 0 or card >= reward_bonuses.size():
		return
	if selected_reward_card >= 0 and card != selected_reward_card:
		return
	selected_reward_card = card
	var bonus := int(reward_bonuses[card])
	var result := Economy.reward_duel(reward_match_id, bonus)
	var gold := 0
	if result == OK:
		gold = Economy.REWARD_GOLD + bonus
	elif result == ERR_ALREADY_EXISTS:
		gold = Economy.paid_duel_gold(reward_match_id)
	reward_claimed = gold > 0
	hud.show_reward_result(card, gold, Economy.REWARD_SHARDS,
		Economy.paid_duel_stones(reward_match_id) if reward_claimed else 0)


func _draw() -> void:
	_draw_lightning_marks(self, false)
	if practice:
		_draw_ghost()
	_draw_admin_path()
	# SD-12 playtest 2026-12-15: the seat on turn draws last, so when the fighters overlap its body,
	# weapon and badge stay on top instead of hiding under the other fighter.
	var order := [1, 0] if match_state.active == 0 else [0, 1]
	for index: int in order:
		if practice and index == 1:
			_draw_target(match_state.fighter(1))
			continue
		var color: Color = UI.PLAYERS[index]
		# The badge and HP bar show the team, like DDTank41's HP strip and name (SD-12 GM-18).
		var team_color: Color = UI.TEAMS[match_state.teams[index]]
		var alive := match_state.health[index] > 0
		var current := match_state.active == index
		var facing := _facing(index)
		var rig = rigs[index]
		var feet: Vector2 = rig.visual_feet(_feet(index))
		if match_state.guarding[index] and alive:
			draw_circle(feet + Vector2(0, -25), 35, Color(color, 0.16), true, -1, true)
			draw_arc(feet + Vector2(0, -25), 35, 0, TAU, 48, color, 2, true)
		var frozen: bool = match_state.frozen[index] > 0
		var finished := match_state.phase == MatchRules.Phase.FINISHED
		var aiming := current and match_state.phase == MatchRules.Phase.AIM
		var charging := aiming and charge_source != ChargeSource.NONE
		var contact := match_state.ground_contact(index)
		PowAura.draw(self, feet, POW_AURA_HEIGHT, pow_time + index * 0.37, pow_strength[index], false)
		rig.draw(self, feet, facing, angle if current else Rig.REST_ANGLE, 1.0, {
			"ground_contact": contact,
			"aiming": aiming,
			"charging": charging,
			"charge": power if charging else 0.0,
			"pow": current and match_state.rage_armed,
			"volley_pending": match_state.phase == MatchRules.Phase.FLIGHT
				and index == volley_shooter and match_state.rounds_left > 0,
			"frozen": frozen,
			"finished": finished,
			"winner": finished and alive and match_state.winner == index,
			"muzzle_world": match_state.muzzle_at(index, facing),
			})
		PowAura.draw(self, feet, POW_AURA_HEIGHT, pow_time + index * 0.37, pow_strength[index], true)
		PowAura.burst(self, feet, POW_AURA_HEIGHT, pow_burst[index])
		if not teleport_visual.is_empty() and teleport_visual.seat == index:
			var flash: float = teleport_visual.age / TELEPORT_FLASH_DURATION
			_draw_teleport_streaks(teleport_visual.from, flash)
			_draw_teleport_streaks(teleport_visual.to, flash)
		if frozen and alive:
			_draw_ice(Rect2(feet + Vector2(-27, -24), Vector2(54, 24)), match_state.frozen[index])
		var badge := _hud_badge_center(index)
		draw_circle(badge, 11, Color("#17263c"), true, -1, true)
		if current and match_state.phase != MatchRules.Phase.FINISHED:
			draw_arc(badge, 11, 0, TAU, 24, team_color, 1.5, true)
		draw_string(ThemeDB.fallback_font, badge + Vector2(-8, 4), "P%d" % (index + 1),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, team_color)
		if seat_levels[index] > 0:
			var level_text := "Lv%d" % seat_levels[index]
			draw_string_outline(ThemeDB.fallback_font, badge + Vector2(14, 4), level_text,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 3, Color("#17263c"))
			draw_string(ThemeDB.fallback_font, badge + Vector2(14, 4), level_text,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#fff4da"))
		var health_bar := Rect2(badge + Vector2(-25, 13), Vector2(50, 4))
		draw_rect(health_bar, Color("#17263c"))
		var full := health_bar.size.x
		health_bar.size.x *= float(match_state.health[index]) / match_state.max_hp[index]
		var trail_end := full * health_trail[index]
		if trail_end > health_bar.size.x + 0.5:
			draw_rect(Rect2(health_bar.end.x, health_bar.position.y, trail_end - health_bar.size.x, health_bar.size.y),
				HEALTH_TRAIL_COLOR)
		draw_rect(health_bar, team_color)

	_draw_aim_gauge()
	if match_state.phase == MatchRules.Phase.AIM:
		var origin := match_state.muzzle()
		var facing := _facing(match_state.active)
		var active_color: Color = UI.PLAYERS[match_state.active]
		if match_state.ammo == MatchRules.Ammo.FREEZE:
			active_color = FREEZE_COLOR
		if match_state.spread or match_state.pow_spread():
			var elevation := match_state.shot_angle(match_state.active, angle, facing)
			for offset in [-MatchRules.SPREAD_DEGREES, MatchRules.SPREAD_DEGREES]:
				var side := deg_to_rad(elevation + offset)
				var tip := origin + Vector2(cos(side) * facing, -sin(side)) * 44.0
				draw_dashed_line(origin + (tip - origin).normalized() * 5.0, tip, Color(active_color, 0.55), 1.5, 4.0, true, true)
	elif match_state.phase == MatchRules.Phase.FLIGHT:
		_draw_projectile()
	_draw_lightning(self, false)
	if not launch_flash.is_empty():
		WeaponArt.launch_flash(self, launch_flash.id, launch_flash.point, launch_flash.direction,
			launch_flash.time / launch_flash.duration, launch_flash.duration - launch_flash.time,
			Rig.reduced_motion, launch_flash.pow)
	for blast in blasts:
		var progress: float = 1.0 - blast.time / IMPACT_DURATION
		if blast.has("ice_thaw"):
			var center: Vector2 = blast.point + Vector2(0, -25)
			var fade := 1.0 - progress
			if blast.ice_thaw == "melt":
				draw_circle(center, 24, Color(0.6, 0.9, 1.0, fade * 0.16), true, -1.0, true)
				draw_arc(center, 24, 0, TAU, 32, Color(0.6, 0.9, 1.0, fade * 0.85), 3.0, true)
				if not Rig.reduced_motion:
					for x in [-17, 0, 17]:
						draw_circle(center + Vector2(x, progress * IMPACT_DURATION * 40.0), 2.0, Color(0.7, 0.95, 1.0, fade))
			else:
				for i in 6:
					var direction := Vector2.from_angle(TAU * i / 6.0)
					if Rig.reduced_motion:
						draw_line(center + direction * 14.0, center + direction * 24.0, Color(0.7, 0.95, 1.0, fade), 2.0, true)
					else:
						var shard := center + direction * (15.0 + progress * IMPACT_DURATION * 55.0)
						draw_colored_polygon(PackedVector2Array([shard + direction * 6.0,
							shard + direction.orthogonal() * 3.0, shard - direction * 3.0]), Color(0.7, 0.95, 1.0, fade))
		elif blast.get("id", "") == "lightning":
			LightningArt.blast(self, blast.point, progress, blast.get("pow", false), false)
		elif WeaponArt.ITEMS.has(blast.get("id", "")):
			WeaponArt.blast(self, blast.id, blast.point, progress, blast.crater, blast.terrain_hit,
				IMPACT_DURATION - blast.time, Rig.reduced_motion, blast.get("pow", false))
		else:
			var ring: Color = blast.color
			draw_arc(blast.point, maxf(4.0, progress * float(blast.get("radius", MatchRules.FREEZE_RADIUS))), 0.0, TAU, 40,
				Color(ring, 1.0 - progress), 3.0, true)
	_draw_nuke()
	_draw_damage_popups()


## Rising streaks over a Bay spot; `flash` runs 0 → 1 over TELEPORT_FLASH_DURATION and fades them out.
func _draw_teleport_streaks(feet: Vector2, flash: float) -> void:
	var intensity := clampf(1.0 - flash, 0.0, 1.0)
	for particle in 7:
		var x := feet.x - 24.0 + particle * 8.0
		var travel := fposmod(flash * 90.0 + particle * 17.0, 60.0)
		var y := feet.y - 8.0 - travel
		var length := 10.0 + (particle % 3) * 5.0
		draw_line(Vector2(x, y - length), Vector2(x, y + length), Color(0.55, 1.0, 0.92, intensity * 0.4), 1.5, true)


## Nuclear shell in flight: dark casing, warning band and a red glow that pulses (steady with reduced motion).
func _draw_nuke_shell(point: Vector2, velocity: Vector2) -> void:
	var pulse := 0.5 if Rig.reduced_motion else 0.5 + 0.5 * sin(round_age * TAU * 4.0)
	draw_circle(point, 11.0 + 4.0 * pulse, Color(1.0, 0.2, 0.15, 0.18 + 0.22 * pulse), true, -1.0, true)
	var heading := velocity.normalized()
	draw_set_transform(point, heading.angle(), Vector2.ONE)
	draw_rect(Rect2(-8, -4.5, 16, 9), Color("#2b3340"))
	draw_circle(Vector2(8, 0), 4.5, Color("#2b3340"), true, -1.0, true)
	draw_rect(Rect2(-2, -4.5, 3, 9), Color("#ffcf4a"))
	draw_colored_polygon(PackedVector2Array([Vector2(-8, -4.5), Vector2(-13, -7), Vector2(-13, 7), Vector2(-8, 4.5)]),
		Color("#5b6675"))
	draw_set_transform(Vector2.ZERO)
	draw_circle(point + heading * 9.0, 1.8, Color(1.0, 0.3 + 0.5 * pulse, 0.2), true, -1.0, true)


## Nuclear impact: flash, shockwave to the damage radius, fireball and mushroom cloud.
func _draw_nuke() -> void:
	if nuke_fx.is_empty():
		return
	var point: Vector2 = nuke_fx.point
	var radius: float = nuke_fx.radius
	var age: float = nuke_fx.age
	var view := view_rect()
	if Rig.reduced_motion:
		var fade := 1.0 - age / NUKE_REDUCED_RING
		draw_rect(view, Color(1, 1, 1, 0.18 * fade))
		draw_circle(point, radius, Color(NUKE_COLOR, 0.12 * fade), true, -1.0, true)
		draw_arc(point, radius, 0.0, TAU, 64, Color(NUKE_COLOR, fade), 3.0, true)
		return
	# Fireball first, then the cloud and the shockwave over it, with the flash on top.
	if age < NUKE_FIREBALL:
		var burn := age / NUKE_FIREBALL
		var size := radius * (0.3 + 0.3 * _ease_out(burn))
		var core := Color("#fff3b0").lerp(Color("#ff7a1a"), burn)
		draw_circle(point, size * 1.25, Color(Color("#ff4a1a"), 0.35 * (1.0 - burn)), true, -1.0, true)
		draw_circle(point, size, Color(core, 1.0 - burn * 0.6), true, -1.0, true)
		draw_circle(point, size * 0.55, Color(Color("#ffffff"), 0.9 * (1.0 - burn)), true, -1.0, true)
	var cloud_age := age - 0.15
	if cloud_age > 0.0:
		var rise := _ease_out(clampf(cloud_age / (NUKE_DURATION - 0.15), 0.0, 1.0))
		var fade := 1.0 - clampf((age - 0.7) / (NUKE_DURATION - 0.7), 0.0, 1.0)
		var top := point + Vector2(0, -radius * (0.4 + 0.8 * rise))
		var smoke := Color("#6d5a52")
		var stem_width := radius * 0.18
		draw_colored_polygon(PackedVector2Array([point + Vector2(-stem_width, 0), point + Vector2(stem_width, 0),
			top + Vector2(stem_width * 0.6, 0), top + Vector2(-stem_width * 0.6, 0)]), Color(smoke, 0.75 * fade))
		var cap := radius * (0.25 + 0.3 * rise)
		for puff in [Vector2(-0.8, 0.15), Vector2(0.8, 0.15), Vector2(-0.4, -0.25), Vector2(0.4, -0.25), Vector2(0, 0)]:
			draw_circle(top + puff * cap, cap * 0.62, Color(smoke.lerp(Color("#a8897a"), 0.3), 0.85 * fade), true, -1.0, true)
		draw_circle(top + Vector2(0, cap * 0.1), cap * 0.4, Color(Color("#ff8a3d"), 0.5 * fade * (1.0 - rise)), true, -1.0, true)
	if age < NUKE_WAVE:
		var wave := _ease_out(age / NUKE_WAVE)
		draw_arc(point, maxf(6.0, radius * wave), 0.0, TAU, 72, Color(1.0, 0.95, 0.8, 1.0 - wave * 0.8),
			6.0 - 4.0 * wave, true)
	if age < NUKE_FLASH + NUKE_HIT_STOP:
		var flash := clampf((age - NUKE_HIT_STOP) / NUKE_FLASH, 0.0, 1.0)
		draw_rect(view, Color(1, 1, 1, 0.85 * (1.0 - flash)))


static func _ease_out(t: float) -> float:
	return 1.0 - (1.0 - t) * (1.0 - t)


func _spawn_damage_popup(seat: int, amount: int, crit: bool) -> void:
	var stacked := 0
	var lift := 0.0
	# Review R1: bullets of one volley land a few frames apart, so stack above every number of the seat still on
	# screen, not only the young ones, or a later bullet reuses an earlier slot.
	for popup in damage_popups:
		if popup.seat == seat:
			stacked += 1
			lift += CRIT_POPUP_STACK if popup.crit else POPUP_STACK
	var head := _feet(seat) + Vector2(0, -POPUP_HEAD_OFFSET)
	var view := view_rect()
	if practice and seat == 1:
		var feet := match_state.feet[1]
		var card_x := clampf(feet.x - PRACTICE_CARD_LEFT, view.position.x + 8.0, view.position.x + PRACTICE_CARD_MAX_X)
		head = Vector2(card_x - PRACTICE_POPUP_GAP, feet.y - PRACTICE_CARD_TOP + PRACTICE_CARD_HEIGHT * 0.5)
	var anchor := head + Vector2(POPUP_JITTER[stacked % POPUP_JITTER.size()], -lift)
	if not (practice and seat == 1):
		anchor.x = clampf(anchor.x, view.position.x + POPUP_SIDE_MARGIN, view.end.x - POPUP_RIGHT_MARGIN)
	anchor.y = maxf(anchor.y, view.position.y + POPUP_TOP + (CRIT_POPUP_SIZE if crit else POPUP_SIZE))
	damage_popups.append({"seat": seat, "amount": amount, "crit": crit, "own": seat == volley_shooter and not practice,
		"anchor": anchor, "age": 0.0, "duration": CRIT_POPUP_DURATION if crit else POPUP_DURATION})


func _draw_damage_popups() -> void:
	var font := ThemeDB.fallback_font
	for popup in damage_popups:
		var age: float = popup.age
		var crit: bool = popup.crit
		var alpha := clampf((popup.duration - age) / POPUP_FADE, 0.0, 1.0)
		var zoom := 1.0
		var rise := 0.0
		if not Rig.reduced_motion:
			if crit:
				if age < CRIT_POP_IN:
					zoom = lerpf(0.5, CRIT_POP_PEAK, ease(age / CRIT_POP_IN, 0.4))
				elif age < CRIT_POP_SETTLE:
					zoom = lerpf(CRIT_POP_PEAK, 1.0, ease((age - CRIT_POP_IN) / (CRIT_POP_SETTLE - CRIT_POP_IN), 0.4))
				rise = CRIT_POPUP_RISE * ease(clampf(age / popup.duration, 0.0, 1.0), 0.5)
			else:
				rise = POPUP_RISE * ease(clampf(age / popup.duration, 0.0, 1.0), 0.4)
		var size := CRIT_POPUP_SIZE if crit else (SELF_POPUP_SIZE if popup.own else POPUP_SIZE)
		var color := CRIT_POPUP_COLOR if crit else (SELF_POPUP_COLOR if popup.own else POPUP_COLOR)
		var outline := CRIT_POPUP_OUTLINE if crit else POPUP_OUTLINE
		var text := "-%d" % popup.amount
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var origin: Vector2 = popup.anchor - Vector2(0, rise)
		draw_set_transform(origin, 0.0, Vector2(zoom, zoom))
		if crit:
			_draw_crit_burst(width * 0.5 + CRIT_BURST_PAD, alpha)
		var baseline := Vector2(-width / 2.0, size * 0.35)
		draw_string_outline(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 8 if crit else 5, Color(outline, alpha))
		if crit:
			# Bottom band, middle band and top band, each lifted a little: reads as a vertical gradient.
			draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(CRIT_POPUP_BOTTOM, alpha))
			draw_string(font, baseline + Vector2(0, -size * 0.07), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(color, alpha))
			draw_string(font, baseline + Vector2(0, -size * 0.14), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(CRIT_POPUP_TOP, alpha * 0.9))
		else:
			draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(color, alpha))
	draw_set_transform(Vector2.ZERO)


## Gunny-style frame behind a critical number, centred on the current transform origin.
func _draw_crit_burst(radius: float, alpha: float) -> void:
	var outer := PackedVector2Array()
	var core := PackedVector2Array()
	for index in CRIT_BURST_POINTS * 2:
		var turn := TAU * index / (CRIT_BURST_POINTS * 2)
		var reach := radius if index % 2 == 0 else radius * CRIT_BURST_INNER
		outer.append(Vector2(cos(turn) * reach, sin(turn) * reach * CRIT_BURST_SQUASH))
		core.append(Vector2(cos(turn), sin(turn) * CRIT_BURST_SQUASH) * radius * 0.58)
	draw_colored_polygon(outer, Color(CRIT_BURST_FILL, alpha * 0.95))
	draw_colored_polygon(core, Color(CRIT_BURST_CORE, alpha * 0.9))
	outer.append(outer[0])
	draw_polyline(outer, Color(CRIT_BURST_RIM, alpha), 3.0, true)


func _draw_ghost() -> void:
	if ghost_path.size() < 2:
		return
	var field := _field()
	var color := Color("#fff4da", 0.6)
	for index in range(0, ghost_path.size() - 1, 4):
		var a := ghost_path[index]
		var b := ghost_path[mini(index + 2, ghost_path.size() - 1)]
		if field.has_point(a) and field.has_point(b):
			draw_line(a, b, color, 2.0, true)
	var end := ghost_path[ghost_path.size() - 1]
	if not field.has_point(end):
		return
	var mark := Color("#fff4da", 0.9)
	draw_line(end + Vector2(-6, -6), end + Vector2(6, 6), mark, 2.0, true)
	draw_line(end + Vector2(-6, 6), end + Vector2(6, -6), mark, 2.0, true)
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(ghost_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 16
	var box := Rect2(end + Vector2(-width / 2.0, -38), Vector2(width, 22))
	box.position.x = clampf(box.position.x, field.position.x + 4.0, field.end.x - width - 4.0)
	draw_style_box(UI.panel_style(Color("#15243a", 0.88), Color("#fff4da", 0.45), 7), box)
	draw_string(font, box.position + Vector2(8, 16), ghost_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#fff4da"))


## Red dashed path of the admin preview with a cross at the predicted impact.
func _draw_admin_path() -> void:
	if admin_path.size() < 2:
		return
	var field := _field()
	var color := Color("#ff3b3b", 0.9)
	var shadow := Color("#2a0608", 0.55)
	for index in range(0, admin_path.size() - 1, 2):
		var a := admin_path[index]
		var b := admin_path[index + 1]
		if field.has_point(a) or field.has_point(b):
			draw_line(a, b, shadow, 4.0, true)
			draw_line(a, b, color, 2.0, true)
	if not admin_impact.is_finite() or not field.has_point(admin_impact):
		return
	var end := admin_impact
	for offset: Vector2 in [Vector2(7, 7), Vector2(7, -7)]:
		draw_line(end - offset, end + offset, shadow, 4.5, true)
		draw_line(end - offset, end + offset, color, 2.5, true)
	draw_arc(end, 11.0, 0.0, TAU, 24, color, 1.5, true)


func _advance_health_trails() -> void:
	for seat in range(2):
		var ratio := float(match_state.health[seat]) / match_state.max_hp[seat]
		if health_seen[seat] < 0.0 or ratio >= health_trail[seat]:
			health_trail[seat] = ratio
			health_hold[seat] = 0.0
		elif ratio < health_seen[seat] - 0.0001:
			health_hold[seat] = HEALTH_TRAIL_HOLD
		health_seen[seat] = ratio
		if health_trail[seat] <= ratio:
			continue
		if health_hold[seat] > 0.0:
			health_hold[seat] = maxf(0.0, health_hold[seat] - MatchRules.STEP)
		else:
			health_trail[seat] = lerpf(health_trail[seat], ratio, 1.0 - exp(-MatchRules.STEP * HEALTH_TRAIL_RATE))
			if health_trail[seat] - ratio < 0.002:
				health_trail[seat] = ratio
		queue_redraw()


func _draw_target(body: Rect2) -> void:
	var feet := Vector2(body.get_center().x, body.end.y)
	var center := feet + Vector2(0, -42)
	draw_line(feet + Vector2(0, -24), feet, Color("#203d50"), 4.0)
	draw_rect(Rect2(feet + Vector2(-12, -5), Vector2(24, 5)), Color("#416975"))
	draw_circle(center, 21, Color("#203d50"), true, -1, true)
	var rings := [[19.0, Color("#fff4da")], [15.0, Color("#e2685a")], [11.0, Color("#fff4da")],
		[7.0, Color("#e2685a")], [3.0, Color("#fff4da")]]
	for ring: Array in rings:
		draw_circle(center, ring[0], ring[1], true, -1, true)
	if match_state.health[1] < match_state.max_hp[1]:
		draw_polyline(PackedVector2Array([center + Vector2(4, -14), center + Vector2(9, -6),
			center + Vector2(6, 1)]), Color("#17263c"), 1.5, true)
	if match_state.health[1] == 0:
		draw_line(center + Vector2(-14, -14), center + Vector2(14, 14), Color("#17263c"), 3.0, true)
		draw_line(center + Vector2(-14, 14), center + Vector2(14, -14), Color("#17263c"), 3.0, true)


func _draw_projectile() -> void:
	var id := _volley_weapon() if match_state.ammo == MatchRules.Ammo.NORMAL else ""
	var power_shot := match_state.pow_spread()
	var pow_shot := match_state.rage_armed
	var field := _field()
	# Sấm Sét draws its particle trail and head in _draw_lightning instead.
	for index in range(0 if id == "lightning" else trail.size()):
		var alpha := float(index + 1) / trail.size()
		for key: Vector2i in trail[index]:
			var lane := key.y
			var point: Vector2 = trail[index][key]
			if not field.has_point(point):
				continue
			if match_state.ammo == MatchRules.Ammo.TELEPORT:
				if not Rig.reduced_motion and index % 2 == 0:
					var radius := 3.0 + alpha * 2.0
					draw_circle(point, radius, Color(0.56, 0.91, 1.0, alpha * 0.22), true, -1.0, true)
					draw_arc(point, radius, 0.0, TAU, 16, Color(0.64, 0.94, 1.0, alpha * 0.85), 1.3, true)
					draw_circle(point + Vector2(-radius * 0.3, -radius * 0.35), 0.9, Color(1.0, 1.0, 1.0, alpha))
				continue
			if match_state.ammo == MatchRules.Ammo.FREEZE:
				if not Rig.reduced_motion and index % 3 == 0:
					draw_circle(point, 1.4, Color(Color("#b8efff"), alpha))
				continue
			var previous: Variant = null
			if index > 0 and trail[index - 1].has(key) and field.has_point(trail[index - 1][key]):
				previous = trail[index - 1][key]
			WeaponArt.trail_point(self, id, previous, point, alpha, index, trail.size(), lane, pow_shot,
				power_shot, round_age, Rig.reduced_motion)

	for flight in match_state.flights:
		var point: Vector2 = flight.position
		var color := Color("#ffedba")
		if flight.ammo == MatchRules.Ammo.FREEZE:
			color = FREEZE_COLOR
		if not field.has_point(point):
			var marker := point.clamp(field.position + Vector2(16, 18), field.end - Vector2(16, 18))
			draw_circle(marker, 11.0, Color("#172938"))
			draw_string(ThemeDB.fallback_font, marker + Vector2(-6, 5), "↑", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)
		elif flight.ammo == MatchRules.Ammo.NUCLEAR:
			_draw_nuke_shell(point, flight.velocity)
		elif flight.ammo == MatchRules.Ammo.TELEPORT:
			draw_set_transform(point, flight.velocity.angle(), Vector2.ONE * flight.scale)
			draw_texture_rect_region(Rig.BAY_PLANE, Rect2(-16, -9, 32, 18), Rig.BAY_PLANE_REGION)
			draw_set_transform_matrix(Transform2D.IDENTITY)
		elif flight.ammo == MatchRules.Ammo.FREEZE:
			if Rig.reduced_motion:
				draw_circle(point, 6, Color("#17284b"))
				draw_circle(point, 4, Color("#b8efff"))
			else:
				draw_set_transform(point, flight.velocity.angle(), Vector2.ONE * flight.scale)
				draw_texture_rect(FREEZE_PROJECTILE, Rect2(-32, -10, 40, 20), false)
				draw_set_transform_matrix(Transform2D.IDENTITY)
		elif flight.ammo == MatchRules.Ammo.NORMAL and id == "lightning":
			pass
		elif flight.ammo == MatchRules.Ammo.NORMAL and WeaponArt.ITEMS.has(id):
			var spin: float = 0.0 if Rig.reduced_motion else round_age * 12.0 * signf(flight.velocity.x)
			WeaponArt.shot(self, id, point, flight.velocity, flight.lane, flight.scale, pow_shot, power_shot,
				not match_state.damage_items.is_empty(), spin, Rig.reduced_motion)
		else:
			draw_circle(point, 5.0 if flight.scale >= 1.0 else 4.0, color)


## Sấm Sét v2: trail particles and, in flight, the plasma heads. Runs on the arena (real colour) and on the
## additive glow layer. Particles outlive the flight, so _draw calls this outside the flight phase too.
func _draw_lightning(canvas: CanvasItem, additive: bool) -> void:
	if additive:
		_draw_lightning_marks(canvas, true)
	if not lightning_particles.is_empty():
		LightningArt.trail(canvas, lightning_particles, lightning_clock, additive)
	var id := _volley_weapon() if match_state.ammo == MatchRules.Ammo.NORMAL else ""
	if id == "lightning" and match_state.phase == MatchRules.Phase.FLIGHT:
		var tick := 0 if Rig.reduced_motion else int(lightning_clock / LightningArt.CRACKLE_STEP)
		var field := _field()
		for flight in match_state.flights:
			if flight.ammo == MatchRules.Ammo.NORMAL and field.has_point(flight.position):
				LightningArt.head(canvas, flight.position, match_state.rage_armed, tick, additive)
	if additive:
		for blast in blasts:
			if blast.get("id", "") == "lightning":
				LightningArt.blast(canvas, blast.point, 1.0 - blast.time / IMPACT_DURATION, blast.get("pow", false), true)


## Burnt rim and cracks of every Sấm Sét crater, shape cached until the terrain changes.
func _draw_lightning_marks(canvas: CanvasItem, additive: bool) -> void:
	for mark in lightning_marks:
		if not mark.has("shape"):
			mark.shape = LightningArt.crater_shape(mark.point, mark.radius, MatchRules.CRATER_DEPTH_RATIO,
				mark.pow, _solid_ground)
		LightningArt.crater(canvas, mark.point, mark.shape, mark.pow, lightning_volley - int(mark.volley), additive)


func _solid_ground(point: Vector2) -> bool:
	for shape in match_state.terrain:
		if shape is Rect2 and shape.has_point(point):
			return true
	return false


## Emit Sấm Sét trail particles every LightningArt.EMIT seconds per flight and drop the expired ones.
func _advance_lightning() -> void:
	lightning_clock += MatchRules.STEP
	if _volley_weapon() == "lightning" and match_state.ammo == MatchRules.Ammo.NORMAL \
			and match_state.phase == MatchRules.Phase.FLIGHT:
		for flight in match_state.flights:
			var key := Vector2i(flight.get("round", 0), flight.lane)
			if lightning_clock - float(lightning_emit.get(key, -1.0)) >= LightningArt.EMIT - 0.001:
				lightning_emit[key] = lightning_clock
				lightning_particles.append({"pos": flight.position, "born": lightning_clock,
					"pow": match_state.rage_armed, "dir": flight.velocity.normalized(), "key": key})
	elif not lightning_emit.is_empty():
		lightning_emit.clear()
	if not lightning_particles.is_empty():
		lightning_particles = lightning_particles.filter(func(p: Dictionary) -> bool:
			return lightning_clock - p.born < LightningArt.life(p.pow))
	if _lightning_glow != null:
		_lightning_glow.queue_redraw()


func _clear_lightning() -> void:
	lightning_particles.clear()
	lightning_emit.clear()
	lightning_marks.clear()


func _draw_ice(body: Rect2, turns: int) -> void:
	var feet_y := body.end.y
	var center := body.get_center().x
	var half := body.size.x / 2.0
	var height := 67.0
	var points := PackedVector2Array([
		Vector2(center - half + 2, feet_y), Vector2(center - half - 3, feet_y - height * 0.66),
		Vector2(center - 15, feet_y - height), Vector2(center + 14, feet_y - height),
		Vector2(center + half + 3, feet_y - height * 0.66), Vector2(center + half - 2, feet_y)])
	draw_colored_polygon(points, Color(0.47, 0.85, 1.0, 0.25))
	var border := points.duplicate()
	border.append(points[0])
	draw_polyline(border, Color("#a8eaff"), 2.0, true)
	draw_line(Vector2(center - 22, feet_y - 45), Vector2(center - 13, feet_y - 60), Color(1, 1, 1, 0.8), 1.5, true)
	draw_line(Vector2(center + 18, feet_y - 14), Vector2(center + 25, feet_y - 31), Color(1, 1, 1, 0.6), 1.5, true)
	var badge := Vector2(body.end.x + 2.0, feet_y - height * 0.55)
	draw_circle(badge, 9.0, Color("#17284b"))
	draw_string(ThemeDB.fallback_font, badge + Vector2(-3.5, 4), str(turns), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
