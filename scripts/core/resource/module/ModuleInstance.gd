extends RefCounted							# 模块实例数据类
class_name ModuleInstance 


var blueprint: ModuleBlueprint              # 关联的蓝图
var rotation: int = 0                       # 当前旋转角度
var position: Vector2i                      # 舰船上的坐标
var connections: Array[ModuleInstance]      # 连接的模块

func _init(blueprint: ModuleBlueprint, position: Vector2i, rotation: int) -> void:
	pass
