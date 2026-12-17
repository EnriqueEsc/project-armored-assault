extends Control
class_name  Menu


func _ready() -> void:
	_set_buttons()
	
	LocalizationManager.localization_changed.connect(update_localization_texts)
	LocalizationManager.localization_changed.emit()

func _set_buttons() -> void:
	pass

func update_localization_texts() -> void:
	pass
