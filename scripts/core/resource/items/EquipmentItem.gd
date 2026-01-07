extends BaseItem
class_name EquipmentItem

# 可装备类型枚举（简化版）
enum EquipType {
	WEAPON,      # 直接攻击型武器
	FIGHTER,     # 舰载战斗机/无人机
	AI_CORE      # AI控制核心
}
# 基础属性（所有装备共有）
@export_category("Equipment Base")
@export var equip_type: EquipType = EquipType.WEAPON

# 序列化扩展
func serialize() -> Dictionary:
	var data = super()
	data["equip_type"] = equip_type
	return data
