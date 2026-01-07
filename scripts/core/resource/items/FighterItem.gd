class_name FighterItem
extends EquipmentItem

@export_category("Fighter Specific")
@export var fighter_prefab: PackedScene  # 战斗机预制体
@export var deploy_time: float = 5.0     # 部署时间（秒）
@export var max_squadron: int = 6        # 最大编队数量
@export var fighter_capacity: int = 0     # 战斗机搭载量

var active_fighters: Array = []          # 已部署战斗机

func _init():
	equip_type = EquipType.FIGHTER
