extends BaseUIView

@onready var _cargo_name: Label = $Panel/Introduction/ColorRect/Name
@onready var _type: Label = $Panel/Introduction/ColorRect/Type
@onready var _text_edit: TextEdit = $Panel/Introduction/ColorRect/TextEdit
@onready var icon: TextureRect = $Panel/Introduction/ColorRect/Icon
@onready var trade_button: Button = $Panel/TradeButton


enum{SALE, BUY}

var trade_type: = SALE

func open(value = null) -> void:
	if value != null && value[0] is ResourceItem:
		_cargo_name.text = "名称:" + value[0].item_name
		_text_edit.text = value[0].description
		match value[0].type:
			BaseItem.ItemType.RESOURCE:
				_type.text = "类型:资源"
			BaseItem.ItemType.WEAPON:
				_type.text = "类型:武器"
			BaseItem.ItemType.MODULE:
				_type.text = "类型:模块"
			BaseItem.ItemType.BLUEPRINT:
				_type.text = "类型:蓝图"
			BaseItem.ItemType.OTHER:
				_type.text = "类型:其他"
		if value[1] == SALE:
			trade_type = SALE
			trade_button.text = "出售"
		if value[1] == BUY:
			trade_type = BUY
			trade_button.text = "购买"
			
	pass

func _on_close_button_pressed() -> void:
	close_self()
	pass # Replace with function body.

func _on_trade_button_pressed() -> void:
	_ui_manager.get_instance().open_view("TradeQuantityPanel")
	pass # Replace with function body.
