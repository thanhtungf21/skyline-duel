extends "res://battle/rainbow_art.gd"

var decor_mode := 0

func _balloon(canvas: Node2D, center: Vector2, radius: float, color: Color) -> void:
	if decor_mode == 0:
		super._balloon(canvas, center, radius, color)
	elif decor_mode == 1:
		super._balloon(canvas, Vector2(center.x, 70.0 + center.x * 0.025), minf(radius, 8.0), color)
