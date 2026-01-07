@tool
extends Control

enum {EMPTY, CORE, ALLOW}

@export var grid_size := Vector2(32, 32)
@export var zoom_level := 1.5
@export var zoom_step := 0.1
@export var min_zoom := 0.5
@export var max_zoom := 3

var _grid_state_color_map := {
	ALLOW = Color.WHITE,
}
var cell_color_map := {}  # 存储网格颜色的字典 {(x,y): Color}
var is_painting := false
var last_processed_cell := Vector2i(-1, -1)  # 记录上次处理的单元格
var cur_button_index: int = -1
var _is_draw_grid_line: bool = false

signal grid_state_changed(coord: Vector2i, state: int)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_handle_mouse_button(event)
	if event is InputEventMouseMotion and is_painting:
		_handle_mouse_move(event)

func _draw():
	# 绘制颜色块
	_draw_color_rect()
	# 绘制网格线
	_draw_grid()

func _draw_color_rect():
	for pos in cell_color_map:
		var rect = Rect2(
			(pos as Vector2) * grid_size * zoom_level,
			grid_size * zoom_level
		)
		draw_rect(rect, cell_color_map[pos], true)

func _draw_grid():
	if _is_draw_grid_line:
		for x in range(0, size.x, grid_size.x * zoom_level):
			draw_line(Vector2(x, 0), Vector2(x, size.y), Color.GRAY)
		for y in range(0, size.y, grid_size.y * zoom_level):
			draw_line(Vector2(0, y), Vector2(size.x, y), Color.GRAY)
	

func _handle_mouse_move(event: InputEventMouseMotion):
	if is_painting:
		_paint_grid(event.position)

func _handle_mouse_button(event: InputEventMouseButton):
	# 转换坐标到网格空间
	is_painting = event.pressed
	cur_button_index = event.button_index
	_paint_grid(event.position)

func _paint_grid(pos: Vector2):
	var grid_pos: Vector2i = get_grid_position(pos)
	if grid_pos != last_processed_cell:
		match cur_button_index:
			MOUSE_BUTTON_LEFT:
				cell_color_map[grid_pos] = Color.WHITE
				grid_state_changed.emit(grid_pos, ALLOW)
			MOUSE_BUTTON_RIGHT:
				cell_color_map.erase(grid_pos)
				grid_state_changed.emit(grid_pos, EMPTY)
			#MOUSE_BUTTON_WHEEL_UP:
				#_adjust_zoom(1, pos)
			#MOUSE_BUTTON_WHEEL_DOWN:
				#_adjust_zoom(-1, pos)
			-1: return
		queue_redraw()

func _adjust_zoom(direction: int, mouse_pos: Vector2):
	# 计算基于鼠标位置的缩放中心
	var old_zoom = zoom_level
	var new_zoom = zoom_level * (1 + direction * zoom_step)
	new_zoom = clamp(new_zoom, min_zoom, max_zoom)
	
	# 计算缩放中心偏移
	var local_mouse_pos = (mouse_pos - position) / old_zoom
	var zoom_ratio = new_zoom / old_zoom
	var new_offset = (local_mouse_pos * old_zoom - local_mouse_pos * new_zoom)
	
	# 使用Tween平滑过渡
	var tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "zoom_level", new_zoom, 0.15)
	tween.parallel().tween_property(self, "position", position + new_offset, 0.15)
	
	queue_redraw()

func set_draw_line_state(state: bool):
	_is_draw_grid_line = state
	queue_redraw()

func set_start_draw():
	_is_draw_grid_line = true

func set_cell_color_map(ship_grid: ShipGrid):
	var key: String = ""
	cell_color_map.clear()
	var grid: Dictionary = ship_grid.get_grid()
	for coord in grid.keys():
		match grid[coord]:
			0:
				key = ""
			1: 
				key = ""
			2:
				key = "ALLOW"
		cell_color_map[coord] = _grid_state_color_map["ALLOW"]
	queue_redraw()

func get_grid_position(screen_pos: Vector2) -> Vector2i:
	# 将屏幕坐标转换为本地坐标
	var local_pos := get_local_mouse_position()
	# 计算网格坐标（考虑缩放）
	return (local_pos / (grid_size * zoom_level)).floor()
