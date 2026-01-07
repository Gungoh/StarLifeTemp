extends Node
class_name BaseUIView

var ui_config: UIViewConfig
var view_instance_id: int = -1

var _ui_manager: UIManager
var _control_map: Dictionary = {}
#key:只用于显示不需要代码控制的控件的名称，一般是默认控件名，也可以自定义添加
static var _default_name: Dictionary = {
	"Control" = true,
	"Label" = true,
	"TextureRect" = true,
	"ColorRect" = true,
	"Panel" = true,
	"HBoxContainer" = true,
	"VBoxContainer" = true,
	"ScrollContainer" = true,
	"GridContainer" = true,
	"PanelContainer" = true,
	"MarginContainer" = true,
	"CenterContainer" = true,
	"TabContainer" = true,
	"HSeparator" = true,
	"VSeparator" = true,
	"VSplitContainer" = true,
	"HSplitContainer" = true,
	"Background" = true,
}

func _ready() -> void:
	_search_controls()
	_ui_manager = UIManager.get_instance()

func _open(value = null):
	pass

func _close():
	pass

func _on_button_click(btn_name: StringName):
	pass

func _on_option_select(index: int, opt_name: StringName):
	pass

func _on_toggle_changed(tg_on: bool, tg_name: StringName):
	pass

func _on_slider_changed(sld_name: StringName):
	pass

func _on_text_edit_confirm():
	pass

func _add_listener(control: Control):
	var control_name: StringName = control.name
	if control is OptionButton:
		control.item_selected.connect(_on_option_select.bind(control_name))
	if control is CheckButton:
		control.toggled.connect(_on_toggle_changed.bind(control_name))
	elif control is Button:
		control.pressed.connect(_on_button_click.bind(control_name))
	elif control is Slider:
		pass
	elif control is TextEdit:
		pass
	elif control is LineEdit:
		pass
	pass

func _search_controls():
	var controls: Array[Node] = find_children("*")
	var count: int = 0
	for ctrl in controls:
		if (ctrl is Control && !_control_map.has(ctrl.name) &&
			!_default_name.has(ctrl.name)):
			_control_map[ctrl.name] = ctrl
			_add_listener(ctrl)
			count += 1
	print("记录可操作控件数: ", count)

func set_control_visibal(control_name: StringName, visibal: bool):
	get_control(control_name).visible = visibal

func get_control(control_name: StringName) -> Control:
	assert(_control_map.has(control_name), "目标不存在:" + control_name)
	return _control_map[control_name]

func open(value = null):
	_open(value)
	pass

func close():
	_close()
	pass

func close_self():
	_ui_manager.close_view(view_instance_id)
