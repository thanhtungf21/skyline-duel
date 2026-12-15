extends RefCounted

## Nimbus (SD-11): the magic circle that turns behind a figure whose weapon is enhanced. Blue rune band
## at +4, green double ring with an eight-point star at +8, red rune ring with a hexagon seal at +12
## (two layers turning against each other). Appearance only, avatar frames only (FigureStage), never in
## battle. Approved at gate A and B on 2026-12-15: docs/plan/sd-11-equipment.md, "Hạng vũ khí theo
## cường hóa". The textures come from captures/2026-12-15/nimbus/v3-ba-moc/dung.py (normal blend, alpha
## from brightness, dark underlay on green and red so they read on parchment).

## Feet to hat top of a regular figure, in rig pixels at scale 1: the median over every hat and hair.
## Fixed so the circle does not change size with the hat (the Chieftain headdress pokes 2 px past it).
const HEIGHT := 53.0
## Visible circle diameter and its centre height above the feet, as shares of HEIGHT: the bottom sits
## 0.10 above the feet and the top 0.15 above the hat.
const DIAMETER := 1.05
const CENTRE := 0.625
## Seconds per turn for tiers 1–3. Positive turns clockwise; the +12 ring turns the other way.
const PERIODS := [22.0, 14.0, 9.0]
const TEXTURES := [
	[preload("res://art/equipment/nimbus/nimbus_lam.png")],
	[preload("res://art/equipment/nimbus/nimbus_la.png")],
	[preload("res://art/equipment/nimbus/nimbus_do_vanh.png"), preload("res://art/equipment/nimbus/nimbus_do_an.png")],
]
## Visible diameter (alpha > 25/255) as a share of the texture side. The +12 seal shares the ring's
## canvas, so both layers of a tier use one rect.
const VISIBLE := [0.83984375, 0.84375, 0.8828125]


## Draws the circle centred above `feet`. `scale` is the rig scale; `time` in seconds. The caller's
## filter applies: avatar screens use TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, and the PNGs carry mipmaps.
static func draw(canvas: CanvasItem, feet: Vector2, scale: float, tier: int, time: float) -> void:
	if tier < 1 or tier > 3:
		return
	var side: float = HEIGHT * DIAMETER * scale / VISIBLE[tier - 1]
	var rect := Rect2(Vector2.ONE * -side / 2.0, Vector2.ONE * side)
	var pivot := feet - Vector2(0, HEIGHT * CENTRE * scale)
	var layers: Array = TEXTURES[tier - 1]
	for i in layers.size():
		var turn: float = TAU * time / PERIODS[tier - 1]
		if tier == 3 and i == 0:
			turn = -turn
		canvas.draw_set_transform(pivot, turn)
		canvas.draw_texture_rect(layers[i], rect, false)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
