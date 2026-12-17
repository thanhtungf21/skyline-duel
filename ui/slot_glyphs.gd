extends RefCounted

## Line glyphs for worn-slot kinds in the bag (SD-15 Pha E, approved 2026-12-10 to stay as code
## drawings, no art). Drawn twice by the caller, a dark copy 1 px lower and a light copy on top, so
## they read as engraved into the slot like the Gunny concept's labels.


static func draw(c: CanvasItem, kind: String, o: Vector2, col: Color) -> void:
	var w := 2.0
	match kind:
		"hat":
			c.draw_arc(o + Vector2(0, 3), 10, PI, TAU, 16, col, w, true)
			c.draw_line(o + Vector2(-14, 3), o + Vector2(14, 3), col, w, true)
		"glasses":
			c.draw_arc(o + Vector2(-7, 0), 5.5, 0, TAU, 16, col, w, true)
			c.draw_arc(o + Vector2(7, 0), 5.5, 0, TAU, 16, col, w, true)
			c.draw_line(o + Vector2(-1.5, -1), o + Vector2(1.5, -1), col, w, true)
		"hair":
			c.draw_arc(o + Vector2(0, 4), 11, PI, TAU, 16, col, w, true)
			for x in [-6, 0, 6]:
				c.draw_line(o + Vector2(x, -6), o + Vector2(x - 3, 2), col, 1.5, true)
		"eyes":
			c.draw_arc(o + Vector2(0, 7), 13, 3.7, 5.72, 16, col, w, true)
			c.draw_arc(o - Vector2(0, 7), 13, 0.56, 2.58, 16, col, w, true)
			c.draw_circle(o, 3.3, col)
		"face":
			c.draw_arc(o, 11, 0, TAU, 24, col, w, true)
			c.draw_circle(o + Vector2(-4, -2), 1.6, col)
			c.draw_circle(o + Vector2(4, -2), 1.6, col)
			c.draw_arc(o + Vector2(0, 2), 5, 0.3, PI - 0.3, 10, col, w, true)
		"accessory":
			c.draw_colored_polygon(PackedVector2Array([o, o + Vector2(-11, -7), o + Vector2(-11, 7)]), col)
			c.draw_colored_polygon(PackedVector2Array([o, o + Vector2(11, -7), o + Vector2(11, 7)]), col)
		"kit":
			_shirt(c, o, col, w)
		"outfit":
			_shirt(c, o + Vector2(0, 3), col, w)
			c.draw_arc(o + Vector2(0, -9), 6, PI, TAU, 10, col, w, true)
		"wing":
			for side in [-1, 1]:
				c.draw_polyline(PackedVector2Array([o, o + Vector2(side * 13, -10), o + Vector2(side * 12, 0),
					o + Vector2(side * 9, 6), o]), col, w, true)
		"bracelet":
			c.draw_arc(o, 11, 0, TAU, 28, col, 3.0, true)
		"ring", "wedding_ring":
			c.draw_arc(o + Vector2(0, 3), 8, 0, TAU, 24, col, w, true)
			if kind == "ring":
				c.draw_colored_polygon(PackedVector2Array([o + Vector2(0, -12), o + Vector2(4, -7), o + Vector2(0, -4),
					o + Vector2(-4, -7)]), col)
			else:
				c.draw_circle(o + Vector2(-2.5, -8), 2.8, col)
				c.draw_circle(o + Vector2(2.5, -8), 2.8, col)
				c.draw_colored_polygon(PackedVector2Array([o + Vector2(-5, -7), o + Vector2(5, -7), o + Vector2(0, -2)]), col)
		"necklace":
			c.draw_arc(o + Vector2(0, -10), 12, 0.25, PI - 0.25, 16, col, w, true)
			c.draw_colored_polygon(PackedVector2Array([o, o + Vector2(5, 6), o + Vector2(0, 12), o + Vector2(-5, 6)]), col)
		"balloon":
			c.draw_arc(o + Vector2(0, -4), 9, 0, TAU, 24, col, w, true)
			c.draw_polyline(PackedVector2Array([o + Vector2(0, 5), o + Vector2(-2, 9), o + Vector2(2, 12)]), col, 1.5, true)
		"other":
			for i in 3:
				c.draw_circle(o + Vector2(-8 + i * 8, 0), 2.4, col)
		"weapon":
			c.draw_line(o + Vector2(-11, 7), o + Vector2(9, -6), col, 5.0, true)
			c.draw_circle(o + Vector2(-9, 9), 3.5, col)
		"weapon2":
			c.draw_line(o + Vector2(-9, 9), o + Vector2(8, -8), col, 3.0, true)
			c.draw_line(o + Vector2(-8, 1), o + Vector2(-1, 8), col, w, true)
		"badge":
			var star := PackedVector2Array()
			for i in 10:
				star.append(o + Vector2.from_angle(-PI / 2 + i * PI / 5) * (12.0 if i % 2 == 0 else 5.0))
			star.append(star[0])
			c.draw_polyline(star, col, w, true)


static func _shirt(c: CanvasItem, o: Vector2, col: Color, w: float) -> void:
	c.draw_polyline(PackedVector2Array([o + Vector2(-5, -11), o + Vector2(-12, -6), o + Vector2(-9, 0),
		o + Vector2(-7, -2), o + Vector2(-7, 11), o + Vector2(7, 11), o + Vector2(7, -2), o + Vector2(9, 0),
		o + Vector2(12, -6), o + Vector2(5, -11), o + Vector2(-5, -11)]), col, w, true)
