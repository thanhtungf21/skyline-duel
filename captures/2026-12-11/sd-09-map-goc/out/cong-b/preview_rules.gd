extends "res://battle/match_rules.gd"

var indestructible: Dictionary = {}


func _cut_platform(point: Vector2, radius: float, depth := 0.0) -> bool:
	var updated: Array = []
	var floor_shape := Maps.floor_bounds(map_id)
	for shape: Rect2 in terrain:
		if shape in indestructible or (shape == floor_shape and not _floor_breakable()) or point.distance_to(point.clamp(shape.position, shape.end)) >= radius:
			updated.append(shape)
			continue
		var left := maxf(shape.position.x, floorf((point.x - radius) / 4.0) * 4.0)
		var right := minf(shape.end.x, ceilf((point.x + radius) / 4.0) * 4.0)
		if left > shape.position.x:
			updated.append(Rect2(shape.position, Vector2(left - shape.position.x, shape.size.y)))
		if right < shape.end.x:
			updated.append(Rect2(Vector2(right, shape.position.y), Vector2(shape.end.x - right, shape.size.y)))
		while left < right:
			var width := minf(4.0, right - left)
			var dx := left + width / 2.0 - point.x
			var cut_top := point.y
			var cut_base := point.y
			if depth > 0.0:
				cut_top = point.y - depth * TRAPEZOID_RISE
				var slope := radius * (1.0 - TRAPEZOID_FLOOR)
				cut_base = cut_top + depth * clampf((radius - absf(dx)) / slope, 0.0, 1.0)
			else:
				var height := sqrt(maxf(0.0, radius * radius - dx * dx))
				cut_top = point.y - height
				cut_base = point.y + height
			var top := clampf(cut_top, shape.position.y, shape.end.y)
			var base := clampf(cut_base, shape.position.y, shape.end.y)
			if cut_base <= cut_top:
				updated.append(Rect2(Vector2(left, shape.position.y), Vector2(width, shape.size.y)))
			else:
				if top > shape.position.y:
					updated.append(Rect2(Vector2(left, shape.position.y), Vector2(width, top - shape.position.y)))
				if base < shape.end.y:
					updated.append(Rect2(Vector2(left, base), Vector2(width, shape.end.y - base)))
			left += width
	if updated == terrain:
		return false
	terrain = updated
	craters.append(Vector4(point.x, point.y, radius, depth))
	events.append({"type": "terrain_changed"})
	for index in 2:
		_settle(index)
	return true
