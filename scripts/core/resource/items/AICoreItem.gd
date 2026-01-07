class_name AICoreItem
extends EquipmentItem

@export_category("AI Core Specific")
@export var ai_level: int = 1            # AI等级（1-3）
@export var auto_combat: bool = false    # 是否允许自动战斗

func _init():
	equip_type = EquipType.AI_CORE
