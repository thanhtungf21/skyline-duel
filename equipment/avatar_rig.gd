extends RefCounted
## Layered chibi rig with its own pose state. Keep one instance per fighter or preview, call
## `advance` every frame and `draw` from the owner's draw callback.
##
## Bones (catalog "skeleton"): root → body → arm, root → head → hat / tail, root → weapon. Each
## slot attaches its art anchor onto a named skeleton anchor of one bone, so hair, face and
## glasses move with the head, the hat and the hair cut move with the hat bone, and new items
## line up by rule. Draw order, back to front: shadow, ponytail, body, shirt, weapon, weapon arm,
## hat lining, head, hair (cut by the hat), glasses, hat, item glow. Poses come from timers and
## springs (hat offset and tilt, ponytail), so every outfit shares the same animation.
## [Design](res://docs/design/avatar-layering-and-animation.md)

const Catalog = preload("res://equipment/catalog.gd")
const Wardrobe = preload("res://equipment/wardrobe_art.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const StyleB = preload("res://equipment/style_b_art.gd")
const PILOT_PROFILE = preload("res://art/equipment/outfit_male_pilot_battle.png")
const INK := Color("#182338")
const HURT_TINT := Color("#ff9d80")
const KO_TINT := Color("#9d948a")
const FROZEN_TINT := Color("#bfe6ff")
const FLASH_TINT := Color(1.6, 1.6, 1.6)
## Upper-arm joint drawn from the shoulder while the weapon arm is raised.
const ELBOW := Vector2(0.6, 7.5)
const MUZZLE := Vector2(22, -37)
const REST_ANGLE := 27.0
## Depth of the grounded battle sprite along the terrain normal, in battle units.
const GROUND_SINK := 2.0
## Decoration slots that may be hidden, as in Gunny's hide-hat and hide-glasses switches.
const HIDEABLE := ["hat", "glasses", "outfit", "wing"]

const BREATH_PERIOD := 3.2
const STEP_PERIOD := 0.3
const FIRE_KICK := 0.07
const FIRE_RETURN := 0.2
const HIT_LIGHT := 0.25
const HIT_HEAVY := 0.4
const HIT_CRIT_POWER := 1.4
# Lying down, a hit slides the body along the ground and throws the head back. Frames are never
# squashed (MB-16): drawn art only moves, turns and scales evenly.
const PRONE_KNOCK := 0.75
const PRONE_HEAD_JOLT := 0.16
# Idle loop, after DDTank 4.1's stand action (90 frames at 25 fps): one head shake and two blinks.
const IDLE_PERIOD := 3.6
const IDLE_SHAKE_START := 0.6
const IDLE_SHAKE_TIME := 0.64
const IDLE_SHAKE_ANGLE := 0.1
const IDLE_BLINKS: Array[float] = [2.36, 3.36]
const BLINK_TIME := 0.24
# Crying after a hit, as DDTank's cry action (30 frames), with a fading head tremble.
const CRY_TIME := 1.2
const CRY_TREMBLE := 0.035
const CRY_TREMBLE_RATE := 7.0
const FLASH_TIME := 0.06
const ITEM_TIME := 0.3
const KO_TIME := 0.5
const KO_GREY_TIME := 0.3
const FLY_CROUCH := 0.12
const FLY_LAND := 0.1
## SD-09 falls: gravity in px/s² for the drawn drop, its time limits and the landing squash.
const FALL_GRAVITY := 1800.0
const FALL_MIN_TIME := 0.12
const FALL_MAX_TIME := 0.8
const FALL_LAND := 0.12
const WIN_PERIOD := 0.8
const HAT_SPRING := 260.0
const HAT_DAMPING := 15.0
const HAT_TILT_SPRING := 200.0
const HAT_TILT_DAMPING := 12.0
const HAT_TILT_LIMIT := 0.16
const SHAKE_TIME := 0.32
const TAIL_SPRING := 120.0
const TAIL_DAMPING := 9.0

## True when the player asked for less motion. On the web this follows prefers-reduced-motion.
static var reduced_motion := _detect_reduced_motion()

var loadout: Dictionary
## Slots the player chose to hide (see HIDEABLE). Hidden gear keeps its stats; only the look
## changes, and hair is no longer cut by a hidden hat.
var hidden: PackedStringArray = []
## Some fitted hats cover the ear in profile without extending their visible sprite.
var show_side_ear := true
var accent: Color
var time := 0.0
var phase := 0.0
var alive := true

var _fire := INF
var _fire_angle := REST_ANGLE
var _hit := INF
var _hit_heavy := false
var _hit_side := 1.0
var _hit_power := 1.0
var _item := INF
var _item_color := Color.WHITE
var _ko := INF
var _fly := INF
var _fly_from := Vector2.ZERO
var _fly_to := Vector2.ZERO
var _fly_time := 0.45
var _fall := INF
var _fall_from := Vector2.ZERO
var _fall_to := Vector2.ZERO
var _fall_time := 0.3
var _walk := 0.0
var _walk_phase := 0.0
var _hat_offset := Vector2.ZERO
var _hat_velocity := Vector2.ZERO
var _hat_tilt := 0.0
var _hat_spin := 0.0
var _shake := INF
var _tail := 0.0
var _tail_velocity := 0.0


func _init(outfit: Dictionary = {}, color := Color.WHITE, phase_offset := 0.0) -> void:
	loadout = outfit
	accent = color
	phase = phase_offset


## Moves timers and springs forward. `walking` is true while the fighter slides along the floor.
func advance(delta: float, is_alive := true, walking := false) -> void:
	time += delta
	_fire += delta
	_hit += delta
	_item += delta
	_ko += delta
	_fly += delta
	_fall += delta
	_shake += delta
	if is_alive != alive:
		alive = is_alive
		_ko = 0.0 if not alive else INF
		if not alive:
			_kick(Vector2(-30, -60), -4.0, -3.0)
	_walk = move_toward(_walk, 1.0 if walking and alive else 0.0, delta * 8.0)
	_walk_phase += delta * TAU / STEP_PERIOD * _walk
	if reduced_motion:
		_hat_offset = Vector2.ZERO
		_hat_velocity = Vector2.ZERO
		_tail = 0.0
		_tail_velocity = 0.0
		_hat_tilt = 0.0
		_hat_spin = 0.0
		return
	var bounce := Vector2(0, -absf(cos(_walk_phase)) * 18.0 * _walk)
	_hat_velocity += (-HAT_SPRING * _hat_offset - HAT_DAMPING * _hat_velocity + bounce) * delta
	_hat_offset += _hat_velocity * delta
	_hat_offset = _hat_offset.limit_length(3.5)
	var step_torque := cos(_walk_phase) * 3.0 * _walk
	_hat_spin += (-HAT_TILT_SPRING * _hat_tilt - HAT_TILT_DAMPING * _hat_spin + step_torque) * delta
	_hat_tilt = clampf(_hat_tilt + _hat_spin * delta, -HAT_TILT_LIMIT, HAT_TILT_LIMIT)
	var sway := sin(time * TAU / BREATH_PERIOD + phase - 0.9) * deg_to_rad(1.2) if alive else 0.0
	_tail_velocity += (-TAIL_SPRING * (_tail - sway) - TAIL_DAMPING * _tail_velocity) * delta
	_tail += _tail_velocity * delta
	_tail = clampf(_tail, -0.6, 0.6)


## Art drawn for a slot after the player's hide switches.
func visible_art(slot: String) -> String:
	if slot in HIDEABLE and slot in hidden:
		return ""
	return Catalog.visible_art(loadout, slot)


func play_fire(angle := REST_ANGLE) -> void:
	_fire = 0.0
	_fire_angle = angle
	_kick(Vector2(-20, -18), -1.5, -1.2)


## `side` is the world direction the blast pushes the fighter: -1 left, +1 right.
## A critical hit pushes harder than a heavy one (SD-12 crit numbers stay in the HUD).
func play_hit(heavy: bool, side: float, facing: float, crit := false) -> void:
	_hit = 0.0
	_hit_heavy = heavy or crit
	_hit_power = HIT_CRIT_POWER if crit else 1.0
	_hit_side = signf(side * facing) if side != 0.0 else -1.0
	_kick(Vector2(_hit_side * 30.0, -90.0 if heavy else -40.0), _hit_side * (5.0 if heavy else 2.5),
		_hit_side * (6.0 if heavy else 3.0))


## Short head shake, for a missed shot or hitting yourself.
func play_shake() -> void:
	_shake = 0.0
	_kick(Vector2.ZERO, 1.0, 2.0)


func play_item(color: Color) -> void:
	_item = 0.0
	_item_color = color
	_kick(Vector2(0, 25), 1.0)


func start_fly(from: Vector2, to: Vector2) -> void:
	_fly = 0.0
	_fly_from = from
	_fly_to = to
	_fly_time = clampf(from.distance_to(to) / 520.0, 0.35, 0.7)


## SD-09: drop from `from` to `to` under gravity after the rules moved the feet (a crater or a pit).
## Falling out of the map uses a `to` below the field, so the fighter leaves the screen.
## A delay holds the fighter at `from` first, e.g. until a Nuclear flash has passed.
func start_fall(from: Vector2, to: Vector2, delay := 0.0) -> void:
	_fall = -delay
	_fall_from = from
	_fall_to = to
	_fall_time = clampf(sqrt(2.0 * maxf(0.0, to.y - from.y) / FALL_GRAVITY), FALL_MIN_TIME, FALL_MAX_TIME)


func is_falling() -> bool:
	return _fall < _fall_time + FALL_LAND


func is_flying() -> bool:
	return _fly < FLY_CROUCH + _fly_time + FLY_LAND


## Where the feet are drawn this frame. Differs from the rules' feet only while flying.
func visual_feet(feet: Vector2) -> Vector2:
	if is_falling():
		var t := clampf(_fall / _fall_time, 0.0, 1.0)
		return _fall_from.lerp(_fall_to, t * t)
	if not is_flying() or _fly < FLY_CROUCH:
		return _fly_from if is_flying() else feet
	var air := clampf((_fly - FLY_CROUCH) / _fly_time, 0.0, 1.0)
	if air >= 1.0:
		return _fly_to
	var height := maxf(40.0, _fly_from.distance_to(_fly_to) * 0.3)
	return _fly_from.lerp(_fly_to, air) + Vector2(0, -sin(air * PI) * height)


## Bone transforms and draw state for one frame, in rig space (facing right) plus `world`.
## Ground contact, when supplied, sets the root for a grounded battle pose.
func pose(feet: Vector2, facing := 1.0, angle := REST_ANGLE, scale_factor := 1.0, options := {}) -> Dictionary:
	var frozen: bool = options.get("frozen", false)
	var muzzle: Vector2 = options.get("muzzle", MUZZLE)
	var outfit := visible_art("outfit")
	var frame: String = loadout.get("frame", "")
	var still := frozen or not alive or reduced_motion
	var breath := 0.0 if still else sin(time * TAU / BREATH_PERIOD + phase)
	var lift := 0.0
	var offset := Vector2.ZERO
	var lean := 0.0
	var squash := Vector2.ONE
	var head_rot := 0.0
	var recoil := 0.0
	var tint := Color.WHITE
	var expression := ""
	var motion := 0.5 if reduced_motion else 1.0
	var charging: bool = options.get("charging", false)
	var firing := _fire < FIRE_KICK + FIRE_RETURN
	var can_attack: bool = alive and not frozen and not is_flying() and not options.get("finished", false)

	if _walk > 0.0:
		lift -= absf(sin(_walk_phase)) * 1.5 * _walk
		lean += sin(_walk_phase) * 0.05 * _walk
	var charge: float = options.get("charge", 0.0)
	if charging and can_attack:
		lean -= 0.06 * charge
		if charge > 0.9 and not reduced_motion:
			offset.x += sin(time * 70.0) * 0.35
	if options.get("aiming", false) and alive:
		head_rot = -deg_to_rad(clampf(angle - REST_ANGLE, -30.0, 60.0)) * 0.18
	if _shake < SHAKE_TIME and alive:
		var shake := _shake / SHAKE_TIME
		head_rot += sin(shake * TAU * 2.0) * 0.12 * (1.0 - shake) * motion
	if firing and can_attack:
		var kick := _fire / FIRE_KICK if _fire < FIRE_KICK else 1.0 - _ease_out((_fire - FIRE_KICK) / FIRE_RETURN)
		offset.x -= 2.5 * kick * motion
		recoil = 4.0 * kick
	if _item < ITEM_TIME:
		lift -= 2.0 * sin(PI * _item / ITEM_TIME) * motion
	if options.get("winner", false) and alive:
		expression = "happy"
		lift -= 3.0 * absf(sin(time * PI / WIN_PERIOD)) * motion
	var hit_time := HIT_HEAVY if _hit_heavy else HIT_LIGHT
	var hit_env := 0.0
	var hit_x := 0.0
	if _hit < hit_time and alive:
		var envelope := minf(1.0, _hit / 0.03) * (1.0 - _ease_out(_hit / hit_time))
		hit_env = envelope * _hit_power * motion
		hit_x = _hit_side * (8.0 if _hit_heavy else 4.0) * hit_env
		offset.x += hit_x
		squash *= Vector2(1.0 + 0.08 * envelope, 1.0 - 0.08 * envelope)
		lean += _hit_side * 0.12 * envelope * motion
		tint = FLASH_TINT if _hit < FLASH_TIME else Color.WHITE.lerp(HURT_TINT, envelope)
		expression = "hurt"
	# The pained face outlasts the knock-back: every fighter cries for CRY_TIME, whatever its health.
	if is_crying():
		expression = "hurt"
	if is_flying():
		if _fly < FLY_CROUCH:
			squash *= Vector2(1.08, 0.9)
		elif _fly < FLY_CROUCH + _fly_time:
			squash *= Vector2(0.94, 1.06)
		else:
			var land := 1.0 - (_fly - FLY_CROUCH - _fly_time) / FLY_LAND
			squash *= Vector2(1.0 + 0.1 * land, 1.0 - 0.12 * land)
	if is_falling():
		if _fall < _fall_time:
			squash *= Vector2(1.0 - 0.06 * motion, 1.0 + 0.06 * motion)
		else:
			var landing := 1.0 - (_fall - _fall_time) / FALL_LAND
			squash *= Vector2(1.0 + 0.1 * landing * motion, 1.0 - 0.12 * landing * motion)
	if frozen:
		tint = FROZEN_TINT
		expression = ""
	if not alive:
		var fall := _ease_in(clampf(_ko / KO_TIME, 0.0, 1.0))
		lean -= 0.82 * fall
		var grey := clampf(_ko / KO_GREY_TIME, 0.0, 1.0)
		tint = Color.WHITE.lerp(KO_TINT, grey)
		expression = "ko"

	var neck := Catalog.skeleton_anchor("neck")
	var brow := Catalog.skeleton_anchor("brow")
	var shoulder_local := Catalog.skeleton_anchor("shoulder")
	var drawn_feet := visual_feet(feet)
	var contact: Transform2D = options.get("ground_contact", Transform2D(0.0, drawn_feet))
	if is_flying() or (is_falling() and _fall < _fall_time):
		contact = Transform2D(0.0, drawn_feet)
	var battle_pose: int = options.get("battle_pose", -1)
	var prone := battle_pose >= 0
	var draw_contact := contact
	if prone and not is_flying() and not is_falling():
		draw_contact = contact.translated_local(Vector2(0.0, GROUND_SINK))
	var world := draw_contact.scaled_local(Vector2(facing, 1.0) * scale_factor)
	var root := Transform2D(lean, squash, 0.0, offset + Vector2(0, lift))
	var body := root
	var head := root * Transform2D(0.0, Vector2(0, -0.18 * breath)) \
		* Transform2D(head_rot, neck) * Transform2D(0.0, -neck)
	var hand_local := Catalog.skeleton_anchor("hand")
	if not outfit.is_empty():
		neck = Catalog.anchor(outfit, "neck")
		shoulder_local = Catalog.anchor(outfit, "shoulder")
		hand_local = Catalog.anchor(outfit, "hand")
		body *= Transform2D(0.0, Vector2(1.0, 1.0 + 0.004 * breath), 0.0, Vector2.ZERO)
		head = body * Transform2D(head_rot * 0.45, neck) * Transform2D(0.0, -neck)
	if outfit.is_empty() and not frame.is_empty():
		neck = Wardrobe.NECK
		shoulder_local = Wardrobe.SHOULDER
		hand_local = Wardrobe.HAND
		head = body * Transform2D(head_rot * 0.45, neck) * Transform2D(0.0, -neck)
	var stride := sin(_walk_phase) * _walk if battle_pose == 1 else 0.0
	var palm := Vector2(14.0 + stride * 8.0, -3.4 - maxf(0.0, stride) * 0.8)
	var far_palm := Vector2(14.0 - stride * 8.0, -4.5 + minf(0.0, stride) * 0.8)
	if prone:
		var rise: float = options.get("rise", 0.0)
		var pitch := 1.52 - rise * 0.075 + stride * 0.022
		breath = 0.0
		lift = 0.0
		root = prone_root(offset.x, hit_x)
		body = root * Transform2D(pitch, Vector2(0.64, 1.07), 0.0, Vector2(7.0, -6.1))
		body.origin.x -= body.basis_xform(neck).x
		var glance := maxf(0.0, sin((time + phase) * 1.25 - 1.5))
		var idle_turn := sin(time * 3.6) * pow(glance, 9.0) * 0.045 if not still else 0.0
		head = Transform2D(0.09 + idle_turn - rise * 0.04 - hit_env * PRONE_HEAD_JOLT,
			Vector2(0.86, 0.83), 0.0, body * neck)
		head *= Transform2D(0.0, -neck)
	# The hat bone pivots on the brow, where the brim rests on the forehead.
	var hat_local := Transform2D(_hat_tilt, brow + _hat_offset) * Transform2D(0.0, -brow)
	var hair := visible_art("hair")
	var tail_pivot := Catalog.anchor(hair, "pivot")
	var tail := head * Transform2D(_tail, tail_pivot) * Transform2D(0.0, -tail_pivot)

	var weapon := ""
	var weapon_x := Transform2D.IDENTITY
	var arm := body
	var far_arm := body
	if can_attack and (firing or charging) and not options.get("external_weapon", false):
		weapon = visible_art("weapon")
		if weapon.is_empty():
			# An empty equipment slot still uses the default weapon in local matches.
			weapon = Catalog.item(Catalog.DEMO_DEFAULT_WEAPON).appearance_id
		var radians := -deg_to_rad(angle if charging else _fire_angle)
		var tip := muzzle if prone else offset + Vector2(0, lift) + muzzle - Vector2.from_angle(radians) * recoil
		weapon_x = Transform2D(radians, tip)
		var rest := hand_local - shoulder_local
		var shoulder := body * shoulder_local
		var reach := weapon_x * Catalog.anchor(weapon, "grip") - shoulder
		arm = _reach_arm(shoulder_local, shoulder, rest, reach)
	elif prone:
		arm = _prone_arm(body, shoulder_local, hand_local, palm, false)
		far_arm = _prone_arm(body, shoulder_local, hand_local, far_palm, true)
	return {
		"world": world, "root": root, "body": body, "head": head, "hat": head * hat_local,
		"hat_local": hat_local, "tail": tail, "arm": arm, "far_arm": far_arm,
		"palm": palm, "far_palm": far_palm,
		"weapon": weapon_x, "weapon_art": weapon, "prone": prone, "stride": stride,
		"tint": tint, "expression": expression, "lift": lift,
		"neck": neck, "hand": hand_local, "show_weapon": not options.get("hide_held_weapon", false),
		"crawling": prone and not charging and not firing,
		"drawn_feet": contact.origin, "contact": contact,
		"shoulder": shoulder_local, "outfit": outfit, "frame": frame,
		"breath": breath, "hit": hit_env,
	}


## Ground-level body transform while lying: other motion keeps its small sway, a hit slides
## the body along the ground. Translation only.
static func prone_root(offset_x: float, hit_x: float) -> Transform2D:
	var slide := (offset_x - hit_x) * 0.35 + hit_x * PRONE_KNOCK
	return Transform2D(0.0, Vector2(slide, 0.0))


## The front figure (Hub, Equipment) takes only the turn and the shift of the root, never its squash.
static func front_actor(world: Transform2D, root: Transform2D) -> Transform2D:
	return world * Transform2D(root.get_rotation(), root.origin)


func _reach_arm(local: Vector2, shoulder: Vector2, rest: Vector2, reach: Vector2, min_stretch := 0.85) -> Transform2D:
	var stretch := clampf(reach.length() / rest.length(), min_stretch, 1.45)
	return Transform2D(reach.angle(), shoulder) * Transform2D(0.0, Vector2(stretch, 1.0), 0.0, Vector2.ZERO) \
		* Transform2D(-rest.angle(), Vector2.ZERO) * Transform2D(0.0, -local)


func _prone_arm(body: Transform2D, shoulder: Vector2, hand: Vector2, palm: Vector2, far: bool) -> Transform2D:
	if far:
		shoulder.x = -shoulder.x
		hand.x = -hand.x
	var start := body * shoulder
	if far:
		start += Vector2(1.6, 3.4)
	var reach := palm - start
	var rest := hand - shoulder
	var length := maxf(rest.length(), 0.1)
	var width := 0.70 if far else 0.84
	return Transform2D(reach.angle(), start) \
		* Transform2D(0.0, Vector2(maxf(0.12, reach.length() / length), width), 0.0, Vector2.ZERO) \
		* Transform2D(-rest.angle(), -shoulder.rotated(-rest.angle()))


func _draw_prone_arm(canvas: CanvasItem, p: Dictionary, palm: Vector2, far: bool, tint: Color) -> void:
	var transform: Transform2D = p.world * _prone_arm(p.body, p.shoulder, p.hand, palm, far)
	var layer := "far_arm" if far else "arm"
	if not p.outfit.is_empty():
		if far:
			_draw_outfit_pieces(canvas, transform, p.outfit, Catalog.prone_layers(p.outfit).far_arm, tint)
		else:
			_draw_layer(canvas, transform, p.outfit, layer, tint)
	elif not p.frame.is_empty():
		_draw_garment(canvas, transform, "shirt", layer, tint)
	else:
		_draw_layer(canvas, transform, "base_body", "arm", tint)
		_draw_layer(canvas, transform, visible_art("shirt"), "arm", tint)


func draw(canvas: CanvasItem, feet: Vector2, facing := 1.0, angle := REST_ANGLE,
		scale_factor := 1.0, options := {}) -> void:
	var p := pose(feet, facing, angle, scale_factor, options)
	if not options.get("hide_shadow", false):
		_draw_shadow(canvas, p.contact, scale_factor, p.lift)
	var look := _profile_look()
	if not p.prone and not look.is_empty():
		if StyleB.applies(look):
			StyleB.draw_front(canvas, front_actor(p.world, p.root), look, p.tint)
		else:
			ProfileArt.draw_front(canvas, front_actor(p.world, p.root), look, p.tint)
		return
	if not p.frame.is_empty() or not p.outfit.is_empty():
		if not p.outfit.is_empty():
			_draw_outfit(canvas, p, options.get("frozen", false), not options.get("hide_battle_arm", false))
		else:
			_draw_mixed(canvas, p, options)
		_draw_item_glow(canvas, p.drawn_feet, scale_factor)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	var world: Transform2D = p.world
	var tint: Color = p.tint
	var show_arm: bool = not options.get("hide_battle_arm", false)
	var hair := visible_art("hair")
	var shirt := visible_art("shirt")
	var cap := visible_art("hat")
	var glasses := visible_art("glasses")
	_draw_layer(canvas, world * p.tail, hair, "back", tint)
	_draw_layer(canvas, world * p.body, "base_body", "main", tint)
	_draw_layer(canvas, world * p.body, shirt, "main", tint)
	if show_arm and (not p.weapon_art.is_empty() or p.crawling):
		if p.show_weapon and not p.weapon_art.is_empty():
			_draw_layer(canvas, world * p.weapon, p.weapon_art, "main", Color.WHITE)
		# Upper-arm joint covers the gap the raised arm leaves at the shoulder.
		var sleeve := Catalog.color(shirt, "joint_color") if Catalog.layers(shirt).has("arm") else Catalog.color("base_body", "joint_color")
		var shoulder: Vector2 = p.shoulder
		canvas.draw_set_transform_matrix(world * p.body)
		for layer in [[4.3, INK * tint], [3.3, sleeve * tint]]:
			canvas.draw_circle(shoulder, layer[0], layer[1], true, -1.0, true)
			canvas.draw_circle(shoulder + ELBOW, layer[0], layer[1], true, -1.0, true)
			canvas.draw_line(shoulder, shoulder + ELBOW, layer[1], layer[0] * 2.0, true)
	if show_arm:
		_draw_layer(canvas, world * p.arm, "base_body", "arm", tint)
		_draw_layer(canvas, world * p.arm, shirt, "arm", tint)
	_draw_layer(canvas, world * p.hat, cap, "back", tint)
	var face: String = "base_head" if p.expression.is_empty() else "face_" + p.expression
	_draw_layer(canvas, world * p.head, face, "main", tint)
	_draw_hair(canvas, world * p.head, hair, cap, p.hat_local, tint)
	if not glasses.is_empty():
		_draw_layer(canvas, world * p.head, glasses, "main", tint * Catalog.tint(glasses))
	_draw_layer(canvas, world * p.hat, cap, "main", tint)
	_draw_item_glow(canvas, p.drawn_feet, scale_factor)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func _profile_look() -> Dictionary:
	var visible := loadout
	if not hidden.is_empty():
		visible = loadout.duplicate()
		for slot: String in HIDEABLE:
			if slot in hidden:
				visible.erase(slot)
	# A hidden Set shows the garments under it; with no shirt worn, the default one as fitting_look does.
	if "outfit" in hidden and not visible.has("shirt"):
		visible.merge(Catalog.clothing_parts("shirt_pilot"))
	# A Set is its own designed look (SD-11, 2026-12-16): hiding hats leaves the Set's own hat on.
	var look := ProfileArt.look(Catalog.battle_look(visible) if not Catalog.avatar_items(loadout).is_empty() else visible)
	if not look.is_empty() and not show_side_ear:
		look.show_side_ear = false
	return look


func _draw_mixed(canvas: CanvasItem, p: Dictionary, options: Dictionary) -> void:
	var world: Transform2D = p.world
	var body: Transform2D = world * p.body
	var head: Transform2D = world * p.head
	var chest := Transform2D(0.0, Vector2(1.0, 1.0 + p.breath * 0.008), 0.0, Vector2(0, p.breath * 0.13))
	var tint: Color = p.tint
	var hair := Wardrobe.hairstyle(visible_art("hair"))
	_draw_wardrobe_tail(canvas, head, hair, tint, p.prone)
	if p.prone:
		for side: float in [-1.0, 1.0]:
			var layer := "left" if side < 0.0 else "right"
			var leg_tint := tint.darkened(0.17) if side < 0.0 else tint
			var thigh := body * _crawl_leg(p.stride, side, -16.7)
			var shin := thigh * _crawl_shin(p.stride, side, Wardrobe.KNEE)
			_draw_garment(canvas, thigh, "pants", layer + "_thigh", leg_tint)
			_draw_garment(canvas, shin, "pants", layer + "_shin", leg_tint)
			_draw_garment(canvas, shin, "boots", layer, leg_tint)
	else:
		_draw_garment(canvas, body, "pants", "main", tint)
		_draw_garment(canvas, body, "boots", "main", tint)
	_draw_garment(canvas, body * chest, "shirt", "main", tint)
	if p.show_weapon and not p.weapon_art.is_empty():
		_draw_layer(canvas, world * p.weapon, p.weapon_art, "main", Color.WHITE)
	if not options.get("hide_battle_arm", false):
		var far_tint := tint.darkened(0.15) if p.prone else tint
		_draw_garment(canvas, world * p.far_arm * chest, "shirt", "far_arm", far_tint)
		var arm: Transform2D = world * p.arm * chest
		if p.arm != p.body:
			var shade := Catalog.color(visible_art("shirt"), "joint_color")
			if shade.a == 0.0:
				shade = Color("#efca93")
			canvas.draw_set_transform_matrix(body)
			canvas.draw_circle(p.shoulder, 2.6, INK * tint, true, -1, true)
			canvas.draw_circle(p.shoulder, 1.9, shade * tint, true, -1, true)
		_draw_garment(canvas, arm, "shirt", "arm", tint)
	var shirt := visible_art("shirt")
	if not shirt.is_empty() and not Wardrobe.is_piece(shirt):
		_draw_fitting_accessory(canvas, body, shirt, Rect2(-12.7, -28.9, 25.4, 14.4), tint)
	if p.prone:
		_draw_prone_head(canvas, p, head, p.frame, hair, visible_art("hat"), visible_art("glasses"))
		return
	canvas.draw_set_transform_matrix(head)
	canvas.draw_texture_rect_region(Wardrobe.FACES, Wardrobe.FACE_TARGET,
		Wardrobe.FEMALE_FACE if p.frame == "female" else Wardrobe.MALE_FACE, tint, false, true)
	_draw_blink(canvas, p)
	Wardrobe.draw_meshes(canvas, head, hair.texture, hair.main, tint)
	var hat := visible_art("hat")
	var brow := Vector2(0, -46.0)
	var cap_transform := head * Transform2D(_hat_tilt * 0.45, brow + _hat_offset * 0.22) * Transform2D(0.0, -brow)
	if Wardrobe.is_piece(hat):
		_draw_garment(canvas, cap_transform, "hat", "main", tint)
	elif not hat.is_empty():
		var cap_rect := Rect2(-13.5, -56.2, 27.0, 12.8)
		if hat == "hat_aviator":
			cap_rect = Rect2(-13.5, -56.8, 27.0, 15.5)
		_draw_fitting_accessory(canvas, cap_transform, hat, cap_rect, tint)
	var glasses := visible_art("glasses")
	if not glasses.is_empty():
		var goggles := Rect2(-10.4, -52.2 if hat.is_empty() else -55.9, 20.8, 8.9)
		_draw_fitting_accessory(canvas, cap_transform, glasses, goggles, tint * Catalog.tint(glasses))


func _draw_wardrobe_tail(canvas: CanvasItem, head: Transform2D, hair: Dictionary, tint: Color, prone: bool) -> void:
	var pivot := Vector2(6.6, -52.0)
	var tail := head * Transform2D(_tail * 0.18, pivot) * Transform2D(0.0, -pivot)
	if prone:
		tail = tail.translated_local(Vector2(-5.0, -0.5))
	Wardrobe.draw_meshes(canvas, tail, hair.texture, hair.back, tint)


func _draw_prone_head(canvas: CanvasItem, p: Dictionary, head: Transform2D, frame: String,
		hair: Dictionary, hat: String, glasses: String) -> void:
	var tint: Color = p.tint
	var hair_transform := head.translated_local(Vector2(-3.2, -0.35))
	Wardrobe.draw_meshes(canvas, hair_transform, hair.texture, hair.main, tint)
	_draw_profile_face(canvas, head, frame == "female", tint, p.expression)
	Wardrobe.draw_meshes(canvas, hair_transform, hair.texture, hair.profile_bangs, tint)
	var brow := Vector2(-1.4, -46.6)
	var cap := head * Transform2D(_hat_tilt * 0.45, brow + _hat_offset * 0.22) * Transform2D(0.0, -brow)
	cap = cap.translated_local(Vector2(-1.4, -0.6))
	if Wardrobe.is_piece(hat):
		var garment := Wardrobe.garment("hat", hat)
		Wardrobe.draw_meshes(canvas, cap, garment.texture, garment.main, tint)
	elif not hat.is_empty():
		var bounds := Rect2(-13.5, -56.8, 27.0, 15.5) if hat == "hat_aviator" else Rect2(-13.5, -56.2, 27.0, 12.8)
		_draw_fitting_accessory(canvas, cap, hat, bounds, tint)
	if not glasses.is_empty():
		_draw_fitting_accessory(canvas, head, glasses, Rect2(-7.6, -52.5, 18.3, 7.9), tint * Catalog.tint(glasses))


func _draw_profile_face(canvas: CanvasItem, head: Transform2D, lashes: bool, tint: Color, expression: String) -> void:
	canvas.draw_set_transform_matrix(head)
	var silhouette := PackedVector2Array([Vector2(-12, -40), Vector2(-11.3, -45.1), Vector2(-8.4, -49.5),
		Vector2(-4, -52), Vector2(1.8, -52.4), Vector2(7, -50.1), Vector2(10.1, -46.7),
		Vector2(11.2, -42.1), Vector2(11.2, -39.3), Vector2(13, -37.6), Vector2(13.3, -35.9),
		Vector2(12, -34.6), Vector2(11.1, -32.5), Vector2(9.1, -30.2), Vector2(6, -28.8),
		Vector2(2, -28.3), Vector2(-1.7, -28.8), Vector2(-5.4, -30.5), Vector2(-9.7, -31.4),
		Vector2(-11.5, -33), Vector2(-12.5, -35.8)])
	var colors := PackedColorArray()
	for vertex in silhouette:
		colors.append(Color("#ffe0b5").lerp(Color("#f3ac79"), clampf((-vertex.x + vertex.y + 51.0) / 41.0, 0.0, 1.0)) * tint)
	canvas.draw_polygon(silhouette, colors)
	silhouette.append(silhouette[0])
	canvas.draw_polyline(silhouette, Color("#3c2421") * tint, 0.9, true)
	var ear := Vector2(-8.3, -36.0)
	canvas.draw_arc(ear, 2.1, 2.6, 5.55, 14, Color("#c67a58") * tint, 0.85, true)
	var eye := Vector2(7.3, -39.8)
	var closed := expression in ["hurt", "ko"]
	if closed:
		canvas.draw_arc(eye, 1.55, 0.2, 2.9, 13, Color("#382423") * tint, 0.8, true)
	else:
		canvas.draw_ellipse(eye, 1.75, 3.25, Color("#301d1c") * tint, true, -1.0, true)
		canvas.draw_circle(eye + Vector2(0.43, -1.51), 0.62, Color("#fff1d7") * tint, true, -1.0, true)
		if lashes:
			canvas.draw_line(eye + Vector2(-0.7, -2.6), eye + Vector2(-2.2, -3.7), Color("#301d1c") * tint, 0.68, true)
	canvas.draw_ellipse(Vector2(7.9, -35.6), 1.75, 0.86, Color("#ed9369") * tint, true, -1.0, true)
	canvas.draw_line(Vector2(9.5, -33.6), Vector2(10.4, -33.7), Color("#a96954") * tint, 0.55, true)


## Seconds into this fighter's idle loop; `phase` keeps fighters from blinking together.
func idle_time() -> float:
	return fposmod(time + phase, IDLE_PERIOD)


## True while the eyes close: twice per idle loop, never while crying.
func is_blinking(tint: Color) -> bool:
	if reduced_motion or not alive or tint == FROZEN_TINT or is_crying():
		return false
	var t := idle_time()
	for start: float in IDLE_BLINKS:
		if t >= start and t < start + BLINK_TIME:
			return true
	return false


## True for CRY_TIME after a hit while alive.
func is_crying() -> bool:
	return alive and _hit < CRY_TIME


## Head turn of the idle loop (radians): a small shake once per loop, two swings that fade in and out.
func idle_head_turn() -> float:
	if not alive or is_crying():
		return 0.0
	var u := (idle_time() - IDLE_SHAKE_START) / IDLE_SHAKE_TIME
	if u <= 0.0 or u >= 1.0:
		return 0.0
	return sin(u * TAU * 2.0) * sin(u * PI) * IDLE_SHAKE_ANGLE


## Head tremble while crying (radians), fading out over CRY_TIME.
func cry_tremble() -> float:
	if not is_crying():
		return 0.0
	return sin(_hit * TAU * CRY_TREMBLE_RATE) * CRY_TREMBLE * (1.0 - _hit / CRY_TIME)


func _draw_blink(canvas: CanvasItem, p: Dictionary) -> void:
	if not is_blinking(p.tint):
		return
	var skin: Color = Color("#ffd1ad") * p.tint
	for index in [-1, 1]:
		var eye := Vector2(index * 4.67, -38.05)
		canvas.draw_circle(eye, 3.23, skin, true, -1, true)
		canvas.draw_arc(eye + Vector2(0, -0.48), 1.47, 0.05, PI - 0.05, 12, INK * p.tint, 0.48, true)


func _draw_garment(canvas: CanvasItem, transform: Transform2D, slot: String, layer: String, tint: Color) -> void:
	var garment := Wardrobe.garment(slot, visible_art(slot))
	Wardrobe.draw_meshes(canvas, transform, garment.texture, garment[layer], tint)


func _draw_fitting_accessory(canvas: CanvasItem, transform: Transform2D, art: String, bounds: Rect2,
		tint: Color) -> void:
	canvas.draw_set_transform_matrix(transform)
	canvas.draw_texture_rect(Catalog.texture(art), bounds, false, tint)


func _draw_outfit(canvas: CanvasItem, p: Dictionary, frozen: bool, show_arm := true) -> void:
	var outfit: String = p.outfit
	var world: Transform2D = p.world
	var body: Transform2D = world * p.body
	var head: Transform2D = world * p.head
	var tint: Color = p.tint
	var profile_parts := {}
	var profile_hair := {}
	if p.prone and outfit != "outfit_male_pilot":
		profile_parts = Wardrobe.set_head(outfit)
		profile_hair = Wardrobe.hairstyle(profile_parts.hair)
		head = head.translated_local(p.neck - Wardrobe.NECK)
		_draw_wardrobe_tail(canvas, head, profile_hair, tint, true)
	elif not p.prone:
		var pivot := Catalog.anchor(outfit, "pivot")
		var sway := _tail * 0.35 if alive and not frozen else 0.0
		var tail := head * Transform2D(sway, pivot) * Transform2D(0.0, -pivot)
		_draw_layer(canvas, tail, outfit, "back", tint)
	if p.prone:
		var pieces := Catalog.prone_layers(outfit)
		var hip: float = pieces.hip
		for side: float in [-1.0, 1.0]:
			var layer := "left" if side < 0.0 else "right"
			var leg_tint := tint.darkened(0.17) if side < 0.0 else tint
			var thigh := body * _crawl_leg(p.stride, side, hip)
			var shin := thigh * _crawl_shin(p.stride, side, pieces.knee)
			_draw_outfit_pieces(canvas, thigh, outfit, pieces[layer + "_thigh"], leg_tint)
			_draw_outfit_pieces(canvas, shin, outfit, pieces[layer + "_shin"], leg_tint)
		_draw_outfit_pieces(canvas, body, outfit, pieces.torso, tint)
	else:
		_draw_layer(canvas, body, outfit, "main", tint)
	if show_arm:
		if p.prone:
			_draw_prone_arm(canvas, p, p.far_palm, true, tint.darkened(0.15))
		else:
			_draw_layer(canvas, world * p.far_arm, outfit, "far_arm", tint)
	if show_arm and (not p.weapon_art.is_empty() or p.crawling):
		if p.show_weapon and not p.weapon_art.is_empty():
			_draw_layer(canvas, world * p.weapon, p.weapon_art, "main", Color.WHITE)
		canvas.draw_set_transform_matrix(body)
		canvas.draw_circle(p.shoulder, 2.9, INK * tint, true, -1.0, true)
		canvas.draw_circle(p.shoulder, 2.1, Catalog.color(outfit, "joint_color") * tint, true, -1.0, true)
	if show_arm:
		_draw_layer(canvas, world * p.arm, outfit, "arm", tint)
	if p.prone and outfit == "outfit_male_pilot":
		canvas.draw_set_transform_matrix(head)
		canvas.draw_texture_rect_region(PILOT_PROFILE, Rect2(-13.8, p.neck.y - 24.7, 26.4, 24.7),
			Rect2(78, 109, 253, 232), tint, false, true)
	elif not profile_parts.is_empty():
		_draw_prone_head(canvas, p, head, profile_parts.frame, profile_hair, profile_parts.hat, profile_parts.glasses)
	else:
		_draw_layer(canvas, head, outfit, "head", tint)


func _crawl_leg(stride: float, side: float, hip: float) -> Transform2D:
	var joint := Vector2(side * 4.0, hip)
	var bend := maxf(0.0, -side * stride)
	return Transform2D(bend * 0.71, Vector2(0.94, 1.0 - bend * 0.18), 0.0,
		joint + Vector2(3.6 if side < 0.0 else 0.0, 0.0)) \
		* Transform2D(0.0, -joint)


func _crawl_shin(stride: float, side: float, knee: float) -> Transform2D:
	var joint := Vector2(side * 4.0, knee)
	var bend := maxf(0.0, -side * stride)
	return Transform2D(-bend * 1.11, joint) * Transform2D(0.0, -joint)


func _draw_outfit_pieces(canvas: CanvasItem, transform: Transform2D, outfit: String,
		pieces: Array, tint: Color) -> void:
	canvas.draw_set_transform_matrix(transform)
	for polygon: PackedVector2Array in pieces:
		_draw_polygon(canvas, polygon, Catalog.uvs(outfit, polygon), Catalog.sheet(outfit), tint)


func _draw_shadow(canvas: CanvasItem, contact: Transform2D, scale_factor: float, lift: float) -> void:
	var ground := contact.origin
	if is_flying():
		var air := clampf((_fly - FLY_CROUCH) / _fly_time, 0.0, 1.0)
		ground = _fly_from.lerp(_fly_to, air)
	elif is_falling():
		ground = _fall_to
	var height := ground.y - contact.origin.y - lift * scale_factor
	var shrink := 1.0 - clampf(height / 60.0, 0.0, 0.45)
	canvas.draw_set_transform(ground - contact.y, contact.get_rotation(), Vector2(1.0, 0.2) * scale_factor * shrink)
	canvas.draw_circle(Vector2.ZERO, 13.0, INK, true, -1.0, true)
	canvas.draw_circle(Vector2.ZERO, 10.5, accent, true, -1.0, true)


func _draw_item_glow(canvas: CanvasItem, feet: Vector2, scale_factor: float) -> void:
	if _item >= ITEM_TIME:
		return
	var progress := _item / ITEM_TIME
	canvas.draw_set_transform(feet + Vector2(0, -1), 0.0, Vector2(1.0, 0.3) * scale_factor)
	var color := Color(_item_color, 1.0 - progress)
	canvas.draw_arc(Vector2.ZERO, lerpf(10.0, 24.0, _ease_out(progress)), 0.0, TAU, 32, color, 2.5, true)


## Hair rides the head bone. The hat's cut follows the hat bone, so it is moved by `hat_local`.
func _draw_hair(canvas: CanvasItem, xform: Transform2D, hair: String, cap: String, hat_local: Transform2D,
		tint: Color) -> void:
	var cover := Catalog.local_points(cap, "hair_cover")
	if cover.is_empty():
		_draw_layer(canvas, xform, hair, "main", tint)
		return
	cover = hat_local * cover
	var polygons: Array[PackedVector2Array] = []
	for piece: Dictionary in Catalog.layers(hair).get("main", []):
		polygons.append(piece.points)
	canvas.draw_set_transform_matrix(xform)
	for polygon in Catalog.subtract(polygons, cover):
		_draw_polygon(canvas, polygon, Catalog.uvs(hair, polygon), Catalog.sheet(hair), tint)


func _draw_layer(canvas: CanvasItem, xform: Transform2D, part: String, key: String, tint: Color) -> void:
	if part.is_empty():
		return
	var pieces: Array = Catalog.layers(part).get(key, [])
	if pieces.is_empty():
		return
	canvas.draw_set_transform_matrix(xform)
	var texture := Catalog.sheet(part)
	for piece: Dictionary in pieces:
		_draw_polygon(canvas, piece.points, piece.uvs, texture, tint)


static func _draw_polygon(canvas: CanvasItem, points: PackedVector2Array, coords: PackedVector2Array,
		texture: Texture2D, tint: Color) -> void:
	var indices := Geometry2D.triangulate_polygon(points)
	if indices.is_empty():
		return
	var colors := PackedColorArray()
	colors.resize(points.size())
	colors.fill(tint)
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), indices, points, colors,
		coords, PackedInt32Array(), PackedFloat32Array(), texture.get_rid())


func _kick(hat_impulse: Vector2, tail_impulse: float, hat_spin := 0.0) -> void:
	if reduced_motion:
		return
	_hat_velocity += hat_impulse
	_tail_velocity += tail_impulse
	_hat_spin += hat_spin


static func _ease_out(value: float) -> float:
	var t := clampf(value, 0.0, 1.0)
	return 1.0 - pow(1.0 - t, 3.0)


static func _ease_in(value: float) -> float:
	var t := clampf(value, 0.0, 1.0)
	return t * t * t


static func _detect_reduced_motion() -> bool:
	if not OS.has_feature("web"):
		return false
	return bool(JavaScriptBridge.eval("window.matchMedia('(prefers-reduced-motion: reduce)').matches", true))
