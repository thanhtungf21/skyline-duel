extends Control
## A yes-or-no question in the wood kit (ui/wood_kit.gd), like the shop's dialogs: the wood window
## with a dark title strip, a cream paper sheet, cream Hủy and the glossy gold main button, in front of
## a dark veil that blocks the page behind it.
## It keeps the small part of ConfirmationDialog the bag uses: title, dialog_text, popup_centered,
## hide and the confirmed signal. Esc or Hủy closes it, Enter confirms.

const K = preload("res://ui/wood_kit.gd")

signal confirmed

const VEIL := Color("#160b03", 0.6)
## The shop dialogs' title strip (ShopPanel._dialog_box).
const TITLE_STRIP := Color("#4a2e14")
const BUTTON_HEIGHT := 34.0

var title := "":
	set(value):
		title = value
		if is_instance_valid(heading):
			heading.text = value
var dialog_text := "":
	set(value):
		dialog_text = value
		if is_instance_valid(message):
			message.text = value
var ok_text := "Xác nhận"
var cancel_text := "Hủy"

var window: Panel
var heading: Label
var message: Label
var ok_button: Button
var cancel_button: Button


func _init(page_size := Vector2(960, 540)) -> void:
	size = page_size
	z_index = 20
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _ready() -> void:
	var veil := ColorRect.new()
	veil.size = size
	veil.color = VEIL
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(veil)


## Opens the question centred on the page, at least `box` big; the sheet grows to fit the text.
func popup_centered(box := Vector2i(460, 200)) -> void:
	if is_instance_valid(window):
		remove_child(window)
		window.queue_free()
	var width := float(maxi(box.x, 380))
	var text_width := width - 56
	# Measure with the kit font the message is drawn in, so no line gets cut.
	var lines := 0
	for line in dialog_text.split("\n"):
		lines += maxi(1, ceili(K.FONT.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x / text_width))
	var sheet_height := maxf(lines * (K.FONT.get_height(15) + 2) + 24, 64)
	var height := maxf(box.y, 42 + 12 + sheet_height + 14 + BUTTON_HEIGHT + 14)
	window = K.window(self, Rect2((size - Vector2(width, height)) * 0.5, Vector2(width, height)))
	window.draw.connect(func() -> void:
		window.draw_style_box(K.box(TITLE_STRIP, K.OUTLINE, 8, 2), Rect2(6, 6, window.size.x - 12, 36)))
	heading = K.outlined(window, Rect2(18, 6, width - 36, 36), title, 20, K.LIGHT, 6, K.OUTLINE)
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var sheet := K.paper(window, Rect2(14, 54, width - 28, height - 54 - BUTTON_HEIGHT - 28))
	message = K.text(sheet, Rect2(14, 10, sheet.size.x - 28, sheet.size.y - 20), dialog_text, 15, K.INK)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var bottom := height - BUTTON_HEIGHT - 14
	cancel_button = K.button(window, Rect2(14, bottom, 130, BUTTON_HEIGHT), cancel_text, "cream", 16)
	cancel_button.pressed.connect(hide)
	ok_button = K.button(window, Rect2(156, bottom, width - 170, BUTTON_HEIGHT), ok_text, "gold", 18)
	ok_button.pressed.connect(_confirm)
	show()
	ok_button.grab_focus()


func _confirm() -> void:
	hide()
	confirmed.emit()


func _unhandled_key_input(event: InputEvent) -> void:
	if not visible or not event.is_pressed():
		return
	if event.is_action("ui_cancel"):
		hide()
		get_viewport().set_input_as_handled()
