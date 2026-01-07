extends Resource
class_name ShipBlueprint

# 舰船规模
enum SHIP_CLASS { 
	FRIGATE, 		## 护卫舰
	DESTROYER, 		## 驱逐舰
	CRUISER, 		## 巡洋舰
	BATTLESHIP 		## 战列舰
}

# 具体功能类型（按实际用途定义）
enum SHIP_ROLE {
	# 军事类
	SCOUT,          # 侦察舰（隐身/高速）
	INTERCEPTOR,    # 截击舰（反小型目标）
	BATTLECRUISER,  # 战列巡洋舰（火力+机动）
	CARRIER,        # 航母（舰载机平台）
	SIEGE,          # 攻城舰（重炮/轨道轰炸）

	# 商业类
	FREIGHTER,      # 货船（通用货物运输）
	TANKER,         # 油轮（液态货物专用）
	PASSENGER,      # 客运船（人员运输）

	# 工业类
	MINER,          # 采矿船（小行星带作业）
	INDUSTRY,   	# 工业船（空间站建造）

	# 特殊类
	SCIENCE,        # 科研船（实验设备搭载）
	DIPLOMATIC,     # 外交舰（豪华配置/安全豁免）
	BLACKOPS        # 黑行动舰（非法改装/隐蔽行动）
}

# 基础属性
@export_group("Basic Attributes")
@export var name: StringName			## 舰船名
@export var structure: int             	## 基础结构值（舰船耐久度）
@export var daily_supply: float        	## 基础日常维护补给消耗量（单位：每日）
@export var fuel_per_distance: float   	## 基础常规燃料消耗（单位：每距离单位）
@export var jump_fuel_per_ly: float    	## 基础跃迁燃料消耗（单位：每光年）
@export var base_mass: float           	## 基础质量（单位：千克，不包含模块）
@export var base_speed: float          	## 基础速度（单位：米/秒，无质量影响时的速度）
@export var ship_class: SHIP_CLASS      ## 舰船规模（自动影响质量敏感系数）
#@export var tactical_system: Ability   ## 战术系统（需绑定Ability资源）

# 高级属性
@export_group("Advanced Attributes")
@export var mass_sensitivity: float   	## 质量敏感系数（越小受质量影响越弱）
@export var salvage_efficiency: float 	## 基础打捞效率（值越高打捞资源越多）
@export var ship_grid: ShipGrid			## 舰船网格
@export var ship_role: SHIP_ROLE		## 舰船用途分类

# 根据功能类型自动配置关键属性
func _validate_property(property: Dictionary) -> void:
	pass

func has_grid() -> bool:
	return ship_grid != null
