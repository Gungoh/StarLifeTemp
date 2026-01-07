@tool
extends EditorPlugin

var blueprint_editor: Control = preload("res://addons/ship_designer/scenes/BlueprintDesigner.tscn").instantiate()

func _enter_tree():
	# 创建编辑器界面
	add_control_to_dock(EditorPlugin.DOCK_SLOT_LEFT_UL, blueprint_editor)
	#add_inspector_plugin(CustomInspectorPlugin.new())
	#EditorInterface.get_editor_main_screen().add_child(blueprint_editor)

func _exit_tree():
	if blueprint_editor:
		remove_control_from_docks(blueprint_editor)
		blueprint_editor.queue_free()

func has_main_screen():
	return true

func get_plugin_name():
	return "Ship Blueprint"

func get_plugin_icon():
	return get_editor_interface().get_base_control().get_theme_icon("Grid", "EditorIcons")

func _make_visible(visible: bool) -> void:
	if blueprint_editor:
		#remove_control_from_docks(blueprint_editor)
		blueprint_editor.visible

# ---------------------------
# 自定义检查器插件
# ---------------------------
class CustomInspectorPlugin extends EditorInspectorPlugin:
	func _can_handle(object):
		return true  # 处理所有对象
	
	func _parse_begin(object):
		# 将属性转发到自定义窗口
		if CustomInspectorWindow.instance:
			CustomInspectorWindow.instance.set_inspected_object(object)
