extends Control
## A yes-or-no question in the bag theme (the wood window with gold trim, a parchment sheet, cream
## Hủy and the glossy gold main button), in front of a dark veil that blocks the page behind it.
## It keeps the small part of ConfirmationDialog the bag uses: title, dialog_text, popup_centered,
## hide and the confirmed signal. Esc or Hủy closes it, Enter confirms.

const Bag = preload("res://ui/equipment.gd")
const S = preload("res://ui/player_ui.gd")

signal confirmed

const VEIL := Color("#160b03", 0.6)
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
	var font := get_theme_default_font()
	var lines := 0
	for line in dialog_text.split("\n"):
		lines += maxi(1, ceili(font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x / text_width))
	var sheet_height := maxf(lines * 24.0 + 24, 64)
	var height := maxf(box.y, 42 + 12 + sheet_height + 14 + BUTTON_HEIGHT + 14)
	window = Bag.bag_window(self, Rect2((size - Vector2(width, height)) * 0.5, Vector2(width, height)))
	heading = Bag.bag_title(window, title)
	heading.add_theme_font_size_override("font_size", 20)
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var sheet := S.panel(window, Rect2(14, 54, width - 28, height - 54 - BUTTON_HEIGHT - 28),
		Bag.BAG_PARCH, Bag.BAG_PARCH_EDGE, 10)
	message = S.label(sheet, Rect2(14, 10, sheet.size.x - 28, sheet.size.y - 20), dialog_text, 15, Bag.BAG_INK)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var bottom := height - BUTTON_HEIGHT - 14
	cancel_button = Bag.bag_button(window, Rect2(14, bottom, 130, BUTTON_HEIGHT), cancel_text, 16)
	cancel_button.pressed.connect(hide)
	ok_button = Bag.bag_button(window, Rect2(156, bottom, width - 170, BUTTON_HEIGHT), ok_text, 18, true)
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
