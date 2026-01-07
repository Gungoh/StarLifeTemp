extends BaseUIView

signal BottomBarClick(view_name: StringName)

var _on_main_view_change: Callable

func _open(value = null):
	if value is Callable:
		_on_main_view_change = value
	
	get_control("ShipButton").button_group.pressed.\
		connect(_on_button_group_pressed)
	get_control("ShipButton").button_pressed = true
	

func _on_button_group_pressed(button: BaseButton):
	match button.name:
		"ShipButton":
			#print("ShipButton")
			_on_main_view_change.call("ShipView")
		"CabinButton":
			#print("CabinButton")
			_on_main_view_change.call("CabinView")
		"TerminalButton":
			print("TerminalButton")
		"OtherButton":
			print("OtherButton")
		"SettingButton":
			print("SettingButton")
