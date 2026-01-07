extends BaseUIView

signal Confirm(cargo: BaseItem, sale_count: int)

@onready var _icon: TextureRect = $Panel/Introduction/ColorRect/Icon
@onready var _cargo_name: Label = $Panel/Introduction/ColorRect/Name
@onready var _price: Label = $Panel/Introduction/ColorRect/Price
@onready var _cur_count_label: Label = $Panel/Introduction/ColorRect/CurCount
@onready var _trade_count_label: Label = $Panel/Introduction/ColorRect/TradeCount
@onready var _market_count: Label = $Panel/Introduction/ColorRect/MarketCount
@onready var _count_input: LineEdit = $Panel/Introduction/ColorRect/CountInput

var _cargo: BaseItem
var _cur_count: int = 100
var _trade_count: int
var _old_input_text: String

func setup(cargo: BaseItem, cur_count: int, price: int, market_count: int) -> void:
	_icon.texture = cargo.icon
	_cur_count = cur_count
	_cargo_name.text = cargo.item_name
	_price.text = "单价:{price}".format({"price": price})
	_market_count.text = "市场库存:{count}".format({"count": market_count})
	pass

func _set_cursor_to_end():
	_count_input.caret_column = _count_input.text.length()

func _on_confirm_button_pressed() -> void:
	Confirm.emit(_cargo, _trade_count)
	close_self()
	pass # Replace with function body.

func _on_count_input_text_changed(new_text: String) -> void:
	if new_text.is_empty():
		return
	if !new_text.is_valid_int() || new_text.to_int() > _cur_count:
		new_text = str(_cur_count)
		_count_input.text = _old_input_text
		_set_cursor_to_end()
	else:
		_old_input_text = _count_input.text
	pass # Replace with function body.


func _on_count_input_text_submitted(new_text: String) -> void:
	if new_text.to_int() == 0:
		new_text = "0"
	_trade_count_label.text = "出售数量:" + new_text
	pass # Replace with function body.
