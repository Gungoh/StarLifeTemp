class_name WeaponItem
extends EquipmentItem
# 武器数据类

# 伤害类型
enum DamageType { 
	KINETIC, 	# 动能伤害
	EXPLOSIVE, 	# 爆炸
	ENERGY 		# 能量
}  

# 武器类型
enum WeaponType { 
	PROJECTILE, # 炮弹
	BEAM, 		# 光束
	MISSILE 	# 导弹
}    

enum ModuleSize { SMALL, MEDIUM, LARGE }         # 模块尺寸

@export_category("Base Settings")
@export var weapon_type: WeaponType = WeaponType.PROJECTILE
@export var damage_type: DamageType = DamageType.KINETIC
@export var module_size: ModuleSize = ModuleSize.SMALL

# 战斗属性（不同类型差异化）
@export_category("Combat Attributes")
@export var damage: int = 0.0           	# 伤害
@export var fire_rate: float = 1.0        	# 攻击频率（次/秒）
@export var launch_counts: int = 1			# 攻击发射量
@export var range: float = 500.0          	# 有效射程(单位)
@export var spread_angle: float = 0.0 		# 散射角度（0为精准）
@export var rotate_speed: float = 0.0		# 炮塔旋转速度
@export var is_overheating: bool = true		# 是否会过热
@export var heat_value: float = 0.0 		# 每发热值
@export var max_heat_value: float = 0.0		# 最大热值
@export var cool_speed: float = 0.0			# 散热速度
@export var projectile_speed: float = 100.0	# 炮弹射速(秒/单位)
@export var is_lock_auto_fire: bool = false # 是否锁定自动开火
@export var repair_time: float = 0.0		# 武器损坏下线后的修复时间

@export_category("Prefabs")
@export var projectile: PackedScene   		# 弹道预制体

var dps: float = 0 		# 每秒伤害

func _init():
	equip_type = EquipType.WEAPON
	dps = fire_rate * launch_counts * damage
