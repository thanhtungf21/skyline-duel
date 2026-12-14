extends Node2D
## SD-07 reward balloon on the field (Giọt tím 22×40, gate B approved 2026-12-14). Draws the 280 ms bloom
## (rays → glow → body overshooting to 1.15 then 1.00), the 1.6 s ±2.5 px bob and the 120 ms burst when a
## bullet picks it. Only the look lives here: where it floats and who picks it come from match_rules.gd.
## Atlases are 256 px cells centred on the pickup box, drawn as 64 field px (approved sheets in
## captures/2026-12-14/bong-bay-thuong/out/ingame/).

const Rules = preload("res://battle/match_rules.gd")
const BALLOON := preload("res://art/items/reward_balloon/balloon.png")
const FLARE := preload("res://art/items/reward_balloon/balloon_flare.png")
const BURST := preload("res://art/items/reward_balloon/balloon_burst.png")
const CELL := 256
const SIDE := 64.0
## balloon.png holds 13 string poses from -0.75 to +0.75 px; cell 6 is the middle one.
const NEUTRAL_POSE := 6
const SPAWN_TIMES := [0.0, 55.0, 118.0, 169.0, 280.0]
const BURST_TIMES := [0.0, 28.0, 55.0, 91.0, 119.0]
const SPAWN_MS := 280.0
## The body starts after the rays and grows with an out-back curve that peaks near 1.15.
const BODY_START_MS := 55.0
const BURST_MS := 120.0
const PERIOD_MS := 1600.0
const HOVER_PX := 2.5

var match_state: Rules
var _clock_ms := 0.0
var _spawn_ms := -1.0
var _bursts: Array[Dictionary] = []


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


## A new balloon blooms in place.
func bloom() -> void:
	_spawn_ms = 0.0
	queue_redraw()


## The balloon was picked: play the burst where it floated.
func pop(point: Vector2) -> void:
	_spawn_ms = -1.0
	_bursts.append({"point": point, "ms": 0.0})
	queue_redraw()


## A new match starts without leftovers.
func clear() -> void:
	_spawn_ms = -1.0
	_bursts.clear()
	queue_redraw()


func _process(delta: float) -> void:
	var step := delta * 1000.0
	_clock_ms = fmod(_clock_ms + step, PERIOD_MS)
	if _spawn_ms >= 0.0:
		_spawn_ms += step
		if _spawn_ms >= SPAWN_MS:
			_spawn_ms = -1.0
	for burst in _bursts:
		burst.ms += step
	_bursts = _bursts.filter(func(burst: Dictionary) -> bool: return burst.ms < BURST_MS)
	if not _bursts.is_empty() or (match_state != null and match_state.has_balloon()):
		queue_redraw()


func _draw() -> void:
	if match_state != null and match_state.has_balloon():
		var center := match_state.balloon
		if _spawn_ms >= 0.0:
			_paint_between(FLARE, SPAWN_TIMES, _spawn_ms, center)
			var factor := _bloom_scale(_spawn_ms)
			if factor > 0.001:
				_paint_cell(BALLOON, NEUTRAL_POSE, center, factor)
		else:
			var phase := TAU * _clock_ms / PERIOD_MS
			var pose := NEUTRAL_POSE + roundi(NEUTRAL_POSE * sin(phase))
			_paint_cell(BALLOON, pose, center + Vector2(0, -sin(phase) * HOVER_PX))
	for burst in _bursts:
		_paint_between(BURST, BURST_TIMES, burst.ms, burst.point)


## Out-back from 0 to 1 between 55 ms and 280 ms; the overshoot reaches about 1.15.
static func _bloom_scale(ms: float) -> float:
	var t := clampf((ms - BODY_START_MS) / (SPAWN_MS - BODY_START_MS), 0.0, 1.0) - 1.0
	return 1.0 + 3.164 * t * t * t + 2.164 * t * t


func _paint_cell(texture: Texture2D, frame: int, pivot: Vector2, factor := 1.0, opacity := 1.0) -> void:
	var side := Vector2.ONE * SIDE * factor
	draw_texture_rect_region(texture, Rect2(pivot - side / 2.0, side), Rect2(frame * CELL, 0, CELL, CELL),
		Color(1, 1, 1, opacity))


## Cross-fade the two key frames around `ms`.
func _paint_between(texture: Texture2D, times: Array, ms: float, pivot: Vector2) -> void:
	for index in range(1, times.size()):
		if ms <= times[index]:
			var blend := inverse_lerp(float(times[index - 1]), float(times[index]), ms)
			_paint_cell(texture, index - 1, pivot, 1.0, 1.0 - blend)
			_paint_cell(texture, index, pivot, 1.0, blend)
			return
	_paint_cell(texture, times.size() - 1, pivot)
