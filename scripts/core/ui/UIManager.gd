extends Node
class_name UIManager

static var instance: UIManager

static var gui_root: Node
var view_config_list: Array[UIViewConfig] = []

var _view_config_map: Dictionary = {}
var _view_instance_count: int = 0
var _view_id_instance_map: Dictionary = {}

## 获取单例实例
static func get_instance() -> UIManager:
	if instance == null:
		instance = UIManager.new()
		# 创建 CanvasLayer 作为 GUI 根节点
		gui_root = CanvasLayer.new()
		gui_root.name = "GUIRoot"
		gui_root.layer = 100  # 设置较高的层级，确保 UI 显示在最前面
		gui_root.follow_viewport_enabled = true
		# 手动添加到场景树
		if Engine.get_main_loop() is SceneTree:
			Engine.get_main_loop().current_scene.add_child(gui_root)

	return instance

# 确保正确清理
func _notification(what):
	if what == NOTIFICATION_PREDELETE:
		instance = null
		gui_root.queue_free()

func _init() -> void:
	if instance != null:
		push_error("UIManager已经存在单例实例!")
	else:
		instance = self
		_load_view_config_list()
		_build_view_config_map()

func _load_view_config_list() -> void:
	for config_path in load_all_files(UIViewConfig.UI_CONFIG_PATH):
		var config: UIViewConfig = load(config_path)
		if config.is_loaded:
			view_config_list.append(config)

# 加载文件夹中所有文件（包括子文件夹）
func load_all_files(path: String) -> Array:
	var files = []
	var dir = DirAccess.open(path)
	
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir():
				files.append(path.path_join(file_name))
			file_name = dir.get_next()
		dir.list_dir_end()
	return files

func _build_view_config_map():
	for config in view_config_list:
		if config == null or config.id.is_empty():
			continue
		_view_config_map[config.id] = config
	pass

func _get_view_config(view_id: StringName) -> UIViewConfig:
	assert(_view_config_map.has(view_id), "目标UI不存在:" + view_id)
	return _view_config_map[view_id]

func _get_new_view_instance_id() -> int:
	var v = _view_instance_count
	_view_instance_count += 1
	return v

func _get_view_instance(view_instance_id: int) -> BaseUIView:
	return _view_id_instance_map[view_instance_id]

func open_view(view_id: StringName, value = null) -> int:
	var config = _get_view_config(view_id)
	var view_instance_id := _get_new_view_instance_id()
	var prefab: PackedScene = config.prefab
	var v: BaseUIView = prefab.instantiate()
	v.ui_config = _get_view_config(view_id)
	v.view_instance_id = view_instance_id
	_view_id_instance_map[view_instance_id] = v
	gui_root.add_child(v)
	v.open(value)
	
	return view_instance_id

func close_view(view_instance_id: int):
	if view_instance_id < 0:
		# 表明当前是对场景的测试
		if Engine.get_main_loop() is SceneTree:
			Engine.get_main_loop().current_scene.queue_free()
		return
	var v := _get_view_instance(view_instance_id)
	v.close()
	_view_id_instance_map.erase(view_instance_id)
	v.queue_free()
	pass
