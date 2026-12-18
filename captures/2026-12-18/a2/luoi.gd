extends Control
## Grid of front figures through FigureStage (A2): one cell per case.
const Stage = preload("res://equipment/figure_stage.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
var cells: Array = []

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#efe6d2"))
	var font := ThemeDB.fallback_font
	var w := size.x / 6.0
	var h := size.y / 2.0
	for i in cells.size():
		var area := Rect2((i % 6) * w, (i / 6) * h, w, h)
		var fit := Stage.layout(area.grow_side(SIDE_BOTTOM, -28), 9.0, 1.0)
		Stage.disc(self, fit, Color("#f8f1df"), Color("#b89d70"))
		Stage.draw(self, cells[i].rig, fit, 0, {"hide_shadow": true})
		draw_string(font, Vector2(area.position.x + 8, area.end.y - 8), cells[i].label, HORIZONTAL_ALIGNMENT_LEFT, w - 16, 16, Color.BLACK)
