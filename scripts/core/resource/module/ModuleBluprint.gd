extends Resource
class_name ModuleBlueprint

enum ModuleType {
	WEAPON,         # 武器模块
	ARMOR,          # 装甲模块
	SHIELD,         # 护盾模块
	CARGO_HOLD,     # 货舱模块
	CREW_QUARTERS,  # 船员宿舍
	FACTORY,        # 工厂模块
	POWER,          # 能源模块
	PROPULSION,     # 推进器
	BUFF,           # 增益模块
	CONNECTOR       # 连接模块
}

# 基础属性

@export var module_name: StringName = "未命名模块"
@export var module_type: ModuleType = ModuleType.WEAPON
@export var icon: Texture2D        # 模块图标

# 网格配置
@export var grid_shape: GridShape = GridShape.new() : 
	set(value):
		grid_shape = value
		grid_shape.update_rotations()

# 核心属性
@export_range(0, 1000) var power_consumption: float = 10.0  # 电量需求
@export var core_position: Vector2i = Vector2i.ZERO         # 中心位置（相对坐标）

# 维护需求
@export var crew_requirement: int = 0         # 需要船员数量
@export var supply_cost: int = 0			  # 维护补给消耗

# 经济属性
@export var base_price: int = 1000            # 基础售价
@export var install_cost: int = 1000          # 安装费用
@export var mass: float = 1000.0              # 质量(kg)

# 扩展属性: 根据具体的模块自定义
@export var meta_datas: Dictionary  

static var removal_ratio: float = 0.6		  # 拆卸返还费用比例,统一设置
# 蓝图状态
var is_blueprint_learned: bool = false        # 是否已学习该蓝图
