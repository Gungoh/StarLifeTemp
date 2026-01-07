# 模块管理系统主类
extends Node
class_name ModuleSystem

signal module_added(module: ModuleInstance)
signal module_removed(position: Vector2i)

var _modules_map: Dictionary = {}	# 网格位置与模块对应信息
#var _spatial_index: SpatialIndexer = QuadTreeIndexer.new() # 空间索引

func install_module(blueprint: ModuleBlueprint, grid_pos: Vector2i, rotation: int) -> bool:
	# 验证基础条件
	if not _validate_installation(blueprint, grid_pos, rotation):
		return false
	
	# 创建模块实例
	var new_module = ModuleInstance.new(blueprint, grid_pos, rotation)
	
	# 执行安装前检查
	if not _precheck_installation(new_module):
		return false
	# 注册到空间索引中,进行空间占用检测
	var occupied_cells = new_module.get_occupied_cells()
	#if _spatial_index.check_collision(occupied_cells):
		#push_warning("安装位置冲突")
		#return false
	# 连接性验证
	
	# 提交安装
	_commit_installation(new_module)
	return true

func _validate_installation(blueprint: ModuleBlueprint, grid_pos: Vector2i, rotation: int) -> bool:
	return false

func _precheck_installation(blueprint: ModuleBlueprint) -> bool:
	return false

func _commit_installation(module: ModuleInstance):
	module_added.emit(module)
