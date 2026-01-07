extends Resource
class_name GridShape

# 基础形状配置
@export var base_size: Vector2i = Vector2i(1, 1)
@export var base_shape: Array[Array] = [[true]] # 2D布尔数组

# 预计算旋转形状
var rotated_shapes: Dictionary = {
	0: {"size": Vector2i(0,0), "shape": []},
	90: {"size": Vector2i(0,0), "shape": []},
	180: {"size": Vector2i(0,0), "shape": []},
	270: {"size": Vector2i(0,0), "shape": []}
}

func update_rotations():
	rotated_shapes[0] = _calculate_rotation(0)
	rotated_shapes[90] = _calculate_rotation(90)
	rotated_shapes[180] = _calculate_rotation(180)
	rotated_shapes[270] = _calculate_rotation(270)

func _calculate_rotation(degrees: int) -> Dictionary:
	var rotated = []
	match degrees:
		0:
			rotated = base_shape.duplicate(true)
		90:
			rotated = _transpose_matrix(base_shape)
			rotated.reverse()
		180:
			rotated = base_shape.duplicate(true)
			rotated.reverse()
			for row in rotated: row.reverse()
		270:
			rotated = _transpose_matrix(base_shape)
			for row in rotated: row.reverse()
	return {
		"size": Vector2i(rotated[0].size(), rotated.size()),
		"shape": rotated
	}

# 矩阵变换
func _transpose_matrix(matrix: Array) -> Array:
	var transposed = []
	for x in matrix[0].size():
		var new_row = []
		for y in matrix.size():
			new_row.append(matrix[y][x])
		transposed.append(new_row)
	return transposed

# 是否在边界范围内
func is_within_bounds(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < base_size.x and pos.y >= 0 and pos.y < base_size.y
