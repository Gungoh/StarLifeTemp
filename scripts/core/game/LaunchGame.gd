extends Node

var ui_manager: UIManager 

var _cur_main_view_id: int = -1

func _ready() -> void:
	ui_manager = UIManager.get_instance()
	ui_manager.open_view("TopView")
	
	ui_manager.open_view("BottomBar", _on_main_view_change)

func _on_main_view_change(view_name: StringName) -> void:
	if _cur_main_view_id >= 0:
		ui_manager.close_view(_cur_main_view_id)
	_cur_main_view_id = ui_manager.open_view(view_name)
	pass
