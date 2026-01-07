extends ColorRect

@onready var _icon: TextureRect = $Icon
@onready var _cargo_name: Label = $Name
@onready var _number: Label = $Number
@onready var _hold: Label = $Hold
@onready var _price: Label = $Price
@onready var _change: Label = $Change

var _cargo: BaseItem
var _location: int

func _ready() -> void:
	# 启用鼠标和触碰检测
	mouse_filter = Control.MOUSE_FILTER_PASS

func setup(cargo: BaseItem, count: int, price: float, change: int, loc: int) -> void:
	_cargo = cargo
	#icon.texture = cargo.icon
	_cargo_name.text = cargo.item_name
	update(count, price, change, loc)
	pass

func update(count: int, price: float, change: int, loc: int) -> void:
	_number.text = "X{number}".format({"number": count})
	_hold.text = "占用{hold}".format({"hold": int(ceil(_cargo.density * count))})
	_price.text = "{price}/个".format({"price": price})
	
	var sign: String = ""
	if change < 0:
		sign = "▼"
	elif change > 0:
		sign = "▲"
	_change.text = sign + "{change}%".format({"change": change})
	
	if loc == 0:
		_hold.visible = true
		_price.visible = false
		_change.visible = false
	else:
		_hold.visible = false
		_price.visible = true
		_change.visible = true
	_location = loc
	pass

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		if !event.pressed && event.button_index == MOUSE_BUTTON_LEFT:
			#print("信息")
			if get_global_rect().has_point(event.global_position):
				UIManager.get_instance().open_view("CargoInfoPanel", [_cargo, _location])
	
	
	pass # Replace with function body.
