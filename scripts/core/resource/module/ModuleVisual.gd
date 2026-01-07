extends Node2D
class_name ModuleVisual 

@export var debug_draw: bool = false
var _shape_polygon: Polygon2D

# 动态生成网格形状
func update_shape(shape: GridShape, rot: int):
	var points = shape.get_rotated_shape(rot).to_polygon()
	_shape_polygon.polygon = points
