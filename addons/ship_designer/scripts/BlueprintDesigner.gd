@tool
extends BaseUIView

enum PaintMode {EMPTY, CORE, ALLOW}
enum CreationType {SHIP_BLUEPRINT, MODULE}

# UI 节点引用
@onready var file_dialog := $FileDialog
@onready var confirm_dialog := $ConfirmationDialog
@onready var type_dialog := $TypeSelectionDialog
@onready var creation_type_btn := $TypeSelectionDialog/VBoxContainer/OptionButton

# 状态变量
var current_blueprint: Resource:
	set(v):
		current_blueprint = v
		_update_ui_visibility()
		_update_cur_edit_label(current_blueprint.name if current_blueprint else "")
var paint_mode: PaintMode = PaintMode.CORE
var _ship_grid: ShipGrid = ShipGrid.new()
var _has_unsaved_changes := false
var _pending_action := ""
var _pending_creation_type := CreationType.SHIP_BLUEPRINT
var _grid_canvas: Control

signal ship_blueprint_updated(grid: ShipGrid)
signal changed

func _ready():
	super._ready()
	_initialize_grid()
	_initialize_dialog_settings()
	_connect_signals()

#region 初始化相关
func _initialize_dialog_settings() -> void:
	file_dialog.current_dir = "res://resource/ship_blueprint/"
	file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE

func _connect_signals() -> void:
	_grid_canvas.grid_state_changed.connect(_on_ship_grid_changed)
	ship_blueprint_updated.connect(_grid_canvas.set_cell_color_map)
	confirm_dialog.confirmed.connect(_on_confirm_dialog_confirmed)
	confirm_dialog.canceled.connect(_on_confirm_dialog_canceled)

func _initialize_grid() -> void:
	_grid_canvas = get_control("GridCanvas")
	_ship_grid = ShipGrid.new()
	ship_blueprint_updated.emit(_ship_grid)
#endregion

#region 输入处理
func _input(event: InputEvent) -> void:
	if _grid_canvas != null && event is InputEventMouseMotion:
		_update_coordinates(event.position)

func _update_coordinates(pos: Vector2) -> void:
	var grid_pos = _grid_canvas.get_grid_position(pos)
	get_control("CoordLabel").text = "坐标: (%d,%d)" % [grid_pos.x, grid_pos.y]
#endregion

#region 主逻辑
func _on_button_click(btn_name: StringName) -> void:
	match btn_name:
		"NewButton":
			_handle_file_operation("New")
		"LoadButton":
			_handle_file_operation("Load")
		"SaveButton":
			_save_current_blueprint()
		"ClearButton":
			_confirm_grid_clear()

func _handle_file_operation(operation: String) -> void:
	if _has_unsaved_changes:
		_pending_action = operation
		_show_unsaved_changes_warning()
	else:
		_execute_file_operation(operation)

func _execute_file_operation(operation: String) -> void:
	match operation:
		"New":
			type_dialog.popup_centered(Vector2i(300, 150))
		"Load":
			file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
			file_dialog.popup_centered(Vector2i(600, 400))

func _confirm_grid_clear() -> void:
	_pending_action = "Clear"
	confirm_dialog.dialog_text = "是否清空当前已选的网格?"
	confirm_dialog.popup_centered()
#endregion

#region 网格操作
func _on_ship_grid_changed(coord: Vector2i, state) -> void:
	_ship_grid.update_cell(coord, state)
	_has_unsaved_changes = true
	changed.emit()
#endregion

#region 对话框处理

func _on_creation_type_confirmed() -> void:
	_pending_creation_type = creation_type_btn.get_selected_id()
	# 根据类型设置默认路径
	match _pending_creation_type:
		CreationType.SHIP_BLUEPRINT:
			file_dialog.current_dir = "res://resource/ship_blueprint/"
		CreationType.MODULE:
			file_dialog.current_dir = "res://resource/ship_module/"
	
	file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	file_dialog.popup_centered(Vector2i(600, 400))

func _on_file_dialog_file_selected(path: String) -> void:
	match file_dialog.file_mode:
		FileDialog.FILE_MODE_SAVE_FILE:
			_create_new_blueprint(path)
		FileDialog.FILE_MODE_OPEN_FILE:
			_load_blueprint(path)
	_grid_canvas.set_start_draw()

func _create_new_blueprint(path: String) -> void:
	var new_bp: Resource
	match _pending_creation_type:
		CreationType.SHIP_BLUEPRINT:
			new_bp = ShipBlueprint.new()
			
		CreationType.MODULE:
			new_bp = ModuleBlueprint.new()
	
	new_bp.resource_path = path
	current_blueprint = new_bp
	_reset_grid()
	_has_unsaved_changes = true

func _load_blueprint(path: String) -> void:
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is ShipBlueprint:
			current_blueprint = res
			_ship_grid = current_blueprint.ship_grid.get_duplicate_grid()
			ship_blueprint_updated.emit(_ship_grid)
		else:
			push_error("无效蓝图文件: ", path)
	else:
		push_error("文件不存在: ", path)
#endregion

#region 保存系统
func _save_current_blueprint() -> void:
	if not current_blueprint:
		return
	
	current_blueprint.ship_grid = _ship_grid.get_duplicate_grid()
	var error := ResourceSaver.save(current_blueprint)
	if error == OK:
		_has_unsaved_changes = false
		print("蓝图保存成功: ", current_blueprint.resource_path)
	else:
		push_error("保存失败，错误码：%d" % error)
#endregion

#region 状态管理
func _reset_grid() -> void:
	_ship_grid = ShipGrid.new()
	ship_blueprint_updated.emit(_ship_grid)

func _update_ui_visibility() -> void:
	get_control("GridCanvas").visible = current_blueprint != null
#endregion

#region 确认对话框处理
func _show_unsaved_changes_warning() -> void:
	confirm_dialog.dialog_text = "当前蓝图有未保存的修改，是否要保存？"
	confirm_dialog.popup_centered()

func _on_confirm_dialog_confirmed() -> void:
	match _pending_action:
		"ClearButton":
			_reset_grid()
		_:
			if _pending_action != "":
				_save_current_blueprint()
				_execute_file_operation(_pending_action)
	_has_unsaved_changes = false
	_pending_action = ""

func _on_confirm_dialog_canceled() -> void:
	if _pending_action != "ClearButton":
		_execute_file_operation(_pending_action)
	_pending_action = ""
	_has_unsaved_changes = false
#endregion

#region 工具函数
func _update_cur_edit_label(file_name: String) -> void:
	get_control("CurEditLabel").text = "当前编辑: %s" % file_name

func _set_paint_mode(mode: int) -> void:
	paint_mode = mode as PaintMode
	print("切换到绘制模式: ", PaintMode.keys()[paint_mode])
#endregion

#region UI回调
func _on_option_select(index: int, btn_name: StringName) -> void:
	if btn_name == "ModeSwitch":
		_set_paint_mode(index)

func _on_toggle_changed(tg_on: bool, tg_name: StringName) -> void:
	if tg_name == "GridButton":
		_grid_canvas.set_draw_line_state(tg_on)
#endregion
