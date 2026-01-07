# custom_inspector_window.gd
@tool
extends Window

class_name CustomInspectorWindow

# 单例引用
static var instance: CustomInspectorWindow = null

# 内部检查器引用
var inspector: EditorInspector

func _enter_tree():
	instance = self
	title = "高级属性检查器"
	size = Vector2i(400, 600)
	
	# 创建检查器实例
	inspector = EditorInspector.new()
	add_child(inspector)

# 设置被检查对象
func set_inspected_object(obj: Object):
	inspector.edit(obj)  # 关键方法：将对象绑定到检查器

func _exit_tree():
	instance = null
