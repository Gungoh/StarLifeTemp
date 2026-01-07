extends Resource
class_name ShipGrid

@export var _grid: Dictionary = {}

func update_cell(coord: Vector2i, state):
	if state == 0:
		_grid.erase(coord)
	elif _grid.has(coord):
		_grid[coord].set_cell_state(state)
	else:
		_grid[coord] = ShipGridCell.new()
		_grid[coord].set_cell(coord, state)

func clear():
	_grid.clear()

func get_duplicate_grid() -> ShipGrid:
	var new_grid: ShipGrid = ShipGrid.new()
	new_grid = self.duplicate(true)
	new_grid.set_grid(_grid)
	return new_grid

func set_grid(grid: Dictionary):
	_grid = grid.duplicate(true)

func get_grid() -> Dictionary:
	return _grid
