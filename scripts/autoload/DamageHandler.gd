extends Node

var shield_multiplier: Dictionary = {
	GlobalEnum.DamageType.KINETIC : 2,
	GlobalEnum.DamageType.EXPLOSIVE : 0.5,
	GlobalEnum.DamageType.ENERGY : 1.0
}

var armor_multiplier: Dictionary = {
	GlobalEnum.DamageType.KINETIC : 0.5,
	GlobalEnum.DamageType.EXPLOSIVE : 2,
	GlobalEnum.DamageType.ENERGY : 1.0
}

# 护盾吸收伤害计算
func shield_absorb_damage(damage: float, type: GlobalEnum.DamageType) -> float:
	var shield_multiplier = shield_multiplier[type]
	return damage * shield_multiplier

# 装甲造成伤害计算
func armor_take_damage(damage: float, type: GlobalEnum.DamageType) -> float:
	var armor_multiplier = armor_multiplier[type]
	return damage * armor_multiplier

# 结构伤害计算
func apply_structure_damage(damage: float) -> float:
	return damage
