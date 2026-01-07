extends BaseUIView

enum {SHIP, MODULE}

var _mode = MODULE

signal zoom_changed(zoom: bool)
signal open_map

func _ready() -> void:
	super._ready()
	_exchange_view_mode()

func _on_button_click(btn_name: StringName):
	match btn_name:
		"SwitchViewButton","ShipViewButton":
			_exchange_view_mode()
		"ZoomInButton":
			zoom_changed.emit(true)
			print("ZoomInButton")
		"ZoomOutButton":
			zoom_changed.emit(false)
			print("ZoomOutButton")

func _exchange_view_mode():
	match _mode:
		SHIP:
			set_control_visibal("ModuleViewUI", true)
			set_control_visibal("ShipViewUI", false)
			_mode = MODULE
		MODULE:
			set_control_visibal("ModuleViewUI", false)
			set_control_visibal("ShipViewUI", true)
			_mode = SHIP
