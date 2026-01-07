extends BaseUIView

class CargoInfo:
	var cargo_bar: Node
	var cargo: BaseItem
	var count: int
	
	func _init(_cargo_bar: Node, _cargo: BaseItem, _count: int) -> void:
		cargo_bar = _cargo_bar
		cargo = _cargo
		count = _count

const CARGO_BAR = preload("res://scenes/ui/CabinUI/CargoBar.tscn")
const METAL = preload("res://resource/Items/Metal.tres")
const FUEL = preload("res://resource/Items/Fuel.tres")

enum Location{CABIN, MARKET}

@onready var cargo_container: VBoxContainer = $CabinRect/CargoContainer/Container

@export var change: int = 5
@export var ratio: float = 1.2

var _location: = Location.CABIN
var _cargos_array: Array[CargoInfo]
var _cur_location_tab: int = 0
var _cur_filter_tab: int = 0

var _order_list: Dictionary = {
	#BaseItem : "金属 x10 ▏-$120 税-$6.00"
}

func open(value = null) -> void:
	_generate_cargo_infos()
	_cur_location_tab = $CabinRect/TradeTabBar.current_tab
	pass

func _generate_cargo_infos() -> void:
	_create_cargo_bar(METAL, 1890)
	_create_cargo_bar(FUEL, 890)
	_update_cargo_info_bars(_cur_filter_tab)
	pass

# 向上取整到指定小数位
func _ceil_to_decimal(value: float, decimal_places: int) -> float:
	var multiplier = pow(10, decimal_places)
	return ceil(value * multiplier) / multiplier

func _create_cargo_bar(cargo: BaseItem, count: int) -> void:
	var cargo_bar: Node = CARGO_BAR.instantiate()
	cargo_container.add_child(cargo_bar)
	
	var price: float = _ceil_to_decimal(ratio * cargo.value_per_unit, 1)
	cargo_bar.setup(cargo, count, price, change, _location)
	_cargos_array.append(CargoInfo.new(cargo_bar, cargo, count))
	pass

func _update_cargo_info_bars(tab: int) -> void:
	for cargo_info in _cargos_array:
		match tab:
			0:
				#print("全部")
				cargo_info.cargo_bar.set_deferred("visible", true)
			1:
				#print("材料")
				if cargo_info.cargo.type == BaseItem.ItemType.RESOURCE:
					cargo_info.cargo_bar.set_deferred("visible", true)
				else:
					cargo_info.cargo_bar.set_deferred("visible", false)
			2:
				#print("武器")
				if cargo_info.cargo.type == BaseItem.ItemType.WEAPON:
					cargo_info.cargo_bar.set_deferred("visible", true)
				else:
					cargo_info.cargo_bar.set_deferred("visible", false)
			3:	
				#print("模块")
				if cargo_info.cargo.type == BaseItem.ItemType.MODULE:
					cargo_info.cargo_bar.set_deferred("visible", true)
				else:
					cargo_info.cargo_bar.set_deferred("visible", false)
			4:
				#print("其他")
				if cargo_info.cargo.type == BaseItem.ItemType.OTHER:
					cargo_info.cargo_bar.set_deferred("visible", true)
				else:
					cargo_info.cargo_bar.set_deferred("visible", false)
	pass

func _clear_cargo_info_bars() -> void:
	for cargo_info in _cargos_array:
		cargo_info.cargo_bar.queue_free()
	_cargos_array.clear()
	pass

func _on_filter_tab_bar_tab_clicked(tab: int) -> void:
	_cur_filter_tab = tab
	_update_cargo_info_bars(_cur_filter_tab)
	pass # Replace with function body.

func _on_trade_tab_bar_tab_clicked(tab: int) -> void:
	if _cur_location_tab == tab:
		return
	_cur_location_tab = tab
	_clear_cargo_info_bars()
	match tab:
		0:
			print("货舱")
			_location = Location.CABIN
			_generate_cargo_infos()
		1:
			print("市场")
			_location = Location.MARKET
			_generate_cargo_infos()
		2:
			print("黑市")
			_location = Location.MARKET
	pass # Replace with function body.


func _on_order_confirm_button_pressed() -> void:
	_ui_manager.get_instance().open_view("OrderConfirmPanel")
	pass # Replace with function body.
