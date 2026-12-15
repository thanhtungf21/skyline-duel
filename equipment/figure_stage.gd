extends RefCounted

## One place that stands a rig inside a frame, so every screen that shows the player's figure (bag,
## character card, shop, waiting room) sizes it the same way and shows the same weapon-rank light.
## Change the fit or the light here and every screen follows.
##
## Sizes are in rig pixels at scale 1.0, measured from rendered rigs over every catalog hat and
## hair (see docs/plan/sd-11-equipment.md, "Khung nhân vật"). The tallest is the Chieftain headdress
## at 63 px above the feet and about 26 px to each side; every other hat stays under 54 px.
const HEAD_TOP := 64.0
## Half the width the figure and its rank light need. Wide enough for bubbles; a lightning bolt
## that flashes past it for a moment is clipped by the frame, which is fine.
const REACH := 30.0
## The rank light is sized from a regular figure, not the hat: this many pixels per unit of scale.
const LIGHT_UNIT := 50.0
## How far the ground pool of the rank light reaches below the feet, per unit of scale.
const POOL_DEPTH := 6.5
## Free pixels kept between the figure plus light and the frame edge.
const MARGIN := 4.0
## The bag's approved size (3/4 of the earlier 3.3): the largest any frame draws the figure.
const DEFAULT_MAX_SCALE := 2.475
## Share of the fitted size actually drawn, so the figure sits a little smaller inside every frame.
## The one knob for "avatars look too big": 0.75 = three quarters of the largest size that fits.
const FIT_SHARE := 0.75
const DEFAULT_ANGLE := 26.0
## Parchment or mint disc under the feet, relative to the scale.
const DISC_LIFT := 17.8
const DISC_RADIUS := 18.2

const GearRank = preload("res://equipment/gear_rank.gd")


## Where and how large to draw the figure so the tallest hat and the rank light fit in `area`.
## Returns {"feet": Vector2, "scale": float}. The figure stands on the bottom of the area.
## `share` overrides FIT_SHARE for a frame that wants the figure larger (1.0 = the largest that fits).
static func layout(area: Rect2, max_scale := DEFAULT_MAX_SCALE, share := FIT_SHARE) -> Dictionary:
	var by_height := (area.size.y - 2.0 * MARGIN) / (HEAD_TOP + POOL_DEPTH)
	var by_width := (area.size.x - 2.0 * MARGIN) / (2.0 * REACH)
	var fit := maxf(0.1, minf(max_scale, minf(by_height, by_width)) * share)
	return {
		"scale": fit,
		"feet": Vector2(area.position.x + area.size.x * 0.5, area.end.y - MARGIN - POOL_DEPTH * fit),
	}


## Round floor under the figure (the bag's parchment, the shop's mint stage).
static func disc(canvas: CanvasItem, fit: Dictionary, fill: Color, edge: Color) -> void:
	var scale: float = fit.scale
	var center: Vector2 = fit.feet + Vector2(0, -DISC_LIFT * scale)
	canvas.draw_circle(center, DISC_RADIUS * scale, fill, true, -1, true)
	canvas.draw_arc(center, (DISC_RADIUS + 1.6) * scale, 0, TAU, 64, edge, 1.25, true)


## Draws the rank light behind, the rig, then the rank light in front. `options` goes to the rig
## (for example hide_shadow); "facing" and "angle" are read here.
static func draw(canvas: CanvasItem, rig: RefCounted, fit: Dictionary, tier := 0, options := {}) -> void:
	var feet: Vector2 = fit.feet
	var scale: float = fit.scale
	var time := Time.get_ticks_msec() / 1000.0
	GearRank.figure_aura(canvas, feet, LIGHT_UNIT * scale, tier, time, false)
	rig.draw(canvas, feet, options.get("facing", 1.0), options.get("angle", DEFAULT_ANGLE), scale, options)
	GearRank.figure_aura(canvas, feet, LIGHT_UNIT * scale, tier, time, true)
