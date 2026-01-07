extends Camera2D

var drag := false
var drag_start_pos := Vector2.ZERO
@export_category("缩放参数")
@export var min_zoom := 0.5
@export var max_zoom := 2.0
@export var zoom_step := 0.1

func _input(event):
	# 鼠标拖拽处理
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_MIDDLE:
			drag = event.pressed
			drag_start_pos = event.position
			
	elif event is InputEventMouseMotion and drag:
		position -= event.relative / zoom.x
		
	# 鼠标滚轮缩放
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_camera(zoom_step)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_camera(-zoom_step)
	
	# 移动端的手势支持
	if event is InputEventMagnifyGesture: 	#缩放
		_zoom_camera(event.factor - 1.0)
	elif event is InputEventPanGesture:		#平移
		position -= event.delta * 10

func _zoom_camera(delta: float):
	var new_zoom = zoom + Vector2(delta, delta)
	new_zoom = new_zoom.clamp(Vector2(min_zoom, min_zoom), 
							 Vector2(max_zoom, max_zoom))
	zoom = new_zoom
