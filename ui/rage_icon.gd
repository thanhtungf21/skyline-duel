extends Control
## Nộ (Pow) icon for the buff strip: a gold disc with a white bolt and a deep-blue rim, in the colours of
## the in-match Pow aura (equipment/pow_aura.gd), drawn in code like the aura itself.

const LightningBolt = preload("res://equipment/lightning_bolt.gd")
const PowAura = preload("res://equipment/pow_aura.gd")

var edge := 28.0


func _init(pixels := 28.0) -> void:
	edge = pixels
	custom_minimum_size = Vector2(pixels, pixels)
	size = Vector2(pixels, pixels)
	mouse_filter = Control.MOUSE_FILTER_PASS
	tooltip_text = "Nộ (Pow)"


func _draw() -> void:
	var k := edge / 28.0
	var c := Vector2(edge, edge) * 0.5
	draw_circle(c, 14.0 * k, Color(PowAura.GOLD, 0.45), true, -1.0, true)
	draw_circle(c, 11.5 * k, PowAura.GOLD, true, -1.0, true)
	draw_circle(c + Vector2(-1, -1) * k, 7.5 * k, PowAura.GOLD_LIGHT, true, -1.0, true)
	draw_arc(c, 11.5 * k, 0.0, TAU, 32, Color("#8a5a00"), 1.5 * k, true)
	var bolt := PackedVector2Array([c + Vector2(3, -11) * k, c + Vector2(-4, -1) * k, c + Vector2(2, 0) * k,
		c + Vector2(-3, 11) * k])
	LightningBolt._ribbon(self, bolt, 6.2 * k, PowAura.BOLT_RIM)
	LightningBolt.draw(self, bolt, 3.6 * k, 1.0, PowAura.BOLT_BODY, PowAura.BOLT_RIM, PowAura.BOLT_CORE, PowAura.BOLT_GLOW)
