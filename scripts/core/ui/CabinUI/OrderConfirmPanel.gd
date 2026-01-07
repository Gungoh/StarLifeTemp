extends BaseUIView

@onready var icon: TextureRect = $Panel/Introduction/ColorRect/ScrollContainer/VBoxContainer/CargoBar/Icon
@onready var info: Label = $Panel/Introduction/ColorRect/ScrollContainer/VBoxContainer/CargoBar/Info
@onready var number: Label = $Panel/Introduction/ColorRect/ScrollContainer/VBoxContainer/CargoBar/Number


func open(value = null) -> void:
	pass

func _on_confirm_button_pressed() -> void:
	close_self()
	pass # Replace with function body.
