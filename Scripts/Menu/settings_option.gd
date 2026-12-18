extends HBoxContainer
class_name SettingsOption

@export var label: RichTextLabel = null
@export var option: Control = null
@export var auto_apply_translation: bool = false
@export var auto_enable_bbcode: bool = true
@export var auto_enable_fit_font: bool = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	label.bbcode_enabled = auto_enable_bbcode
	if auto_apply_translation:
		set_label_text(LocalizationManager.get_text(get_label_text()))
	if auto_enable_fit_font:
		label.resize_font_to_fit = auto_enable_fit_font
		label.maximum_font_size = 10
		label.minimum_font_size = 16

func set_label_text(text: String) -> void:
	if text != label.text:
		label.text = text
func set_option_button_pressed(pressed: bool) -> void:
	option.button_pressed = pressed
func set_option_slider_value(value: float) -> void:
	option.value = value
func set_option_selection(selection: int) -> void:
	option.selected = selection
func set_option_selection_by_string(selection: String) -> void:
	for i in range(option.item_count):
		if option.get_item_text(i) == selection:
			option.selected = i
			return
	option.selected = -1



func get_label_text() -> String:
	return label.text
func get_option_button_pressed() -> bool:
	return option.button_pressed
func get_option_slider_value() -> float:
	return option.value
func get_option_selection() -> int:
	return option.selected

func get_option_selection_string() -> String:
	if option.selected < 0:
		return ""
	return option.get_item_text(option.selected)
