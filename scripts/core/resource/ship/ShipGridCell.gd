class_name ShipGridCell

enum CellState {EMPTY, ALLOW}

var _coord: Vector2i
var _state: CellState

func set_cell(new_coord: Vector2i, new_state: CellState) -> void:
	_coord = new_coord
	_state = new_state

func set_cell_state(state):
	_state = state

func get_coord():
	return _coord

func get_state():
	return _state
