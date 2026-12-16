extends RefCounted

const INK := Color("#ecf4f5")
const MUTED := Color("#a9c0cb")
const PANEL := Color("#15243a")
const EDGE := Color("#405876")
const P1 := Color("#72e1ce")
const P2 := Color("#ffc17d")
const PLAYERS := [P1, P2]
## In-match team colours for HP bars and seat names (SD-12 GM-18): Đội Xanh, Đội Cam. Lighter than the
## room chips (RoomKit.TEAMS) so a 4 px bar reads on the dark field; in 1v1 they match the seat colours.
const TEAMS := [P1, P2]


static func panel_style(fill: Color, border: Color, radius := 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	return style


static func panel(parent: Control, bounds: Rect2, fill := PANEL) -> Panel:
	var control := Panel.new()
	control.position = bounds.position
	control.size = bounds.size
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.add_theme_stylebox_override("panel", panel_style(fill, EDGE))
	parent.add_child(control)
	return control


static func label(parent: Control, bounds: Rect2, value: String, font_size: int, color := INK) -> Label:
	var control := Label.new()
	control.position = bounds.position
	control.size = bounds.size
	control.text = value
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.add_theme_font_size_override("font_size", font_size)
	control.add_theme_color_override("font_color", color)
	parent.add_child(control)
	return control


static func button(parent: Control, bounds: Rect2, value: String, primary := false) -> Button:
	var control := Button.new()
	control.position = bounds.position
	control.size = bounds.size
	control.text = value
	control.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	control.add_theme_font_size_override("font_size", 17)
	var fill := Color("#256759") if primary else Color("#243953")
	control.add_theme_stylebox_override("normal", panel_style(fill, EDGE, 8))
	control.add_theme_stylebox_override("hover", panel_style(fill.lightened(0.15), P1, 8))
	control.add_theme_stylebox_override("pressed", panel_style(fill.darkened(0.15), P1, 8))
	control.add_theme_stylebox_override("disabled", panel_style(Color("#203541"), EDGE, 8))
	var focus := panel_style(Color.TRANSPARENT, P1, 8)
	focus.set_border_width_all(2)
	control.add_theme_stylebox_override("focus", focus)
	parent.add_child(control)
	return control


static func meter(parent: Control, bounds: Rect2, fill: Color) -> ProgressBar:
	var control := ProgressBar.new()
	control.position = bounds.position
	control.show_percentage = false
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.add_theme_stylebox_override("background", panel_style(Color("#0c1829"), Color.TRANSPARENT, 4))
	control.add_theme_stylebox_override("fill", panel_style(fill, Color.TRANSPARENT, 4))
	parent.add_child(control)
	control.size = bounds.size
	return control
