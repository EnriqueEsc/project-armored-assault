extends Decal
class_name Decal_Effect

signal finished()

func _ready() -> void:
	layers = 1

func deactivate() -> void:
	visible = false
	#finished.emit()
	#process_mode = Node.PROCESS_MODE_DISABLED
