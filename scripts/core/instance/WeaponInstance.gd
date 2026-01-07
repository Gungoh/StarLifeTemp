extends Node
class_name WeaponInstance

# 武器状态
enum WeaponStats{
	NORMAL,			# 正常
	OFFLINE,		# 下线
	BREAKDOWN,		# 损坏
	OVERHEATING		# 过热
}

const OVERHEATING_RATE: float = 2.0		# 武器过热后热值倍率

var data: WeaponItem
var fire_cooldown: float = 0.0
var cur_heat_value: float = 0.0
var weapon_state: WeaponStats = WeaponStats.NORMAL
var target: Node2D = null

signal weapon_state_changed(state : WeaponStats)

# 主更新循环（在舰船_process中调用）
func update(delta: float, ship: Node):
	fire_cooldown = max(fire_cooldown - delta, 0.0)
	_change_heat_value(-data.cool_speed * delta)
	if _can_fire(ship):
		if fire_cooldown <= 0:
			_fire_weapon(ship)
			fire_cooldown = 1.0 / data.fire_rate
			_change_heat_value(data.heat_value)
	pass

func _init(weapon_data: WeaponItem):
	data = weapon_data
	pass

# 计算武器距离目标的距离
func _calculate_distance(target: Node2D) -> float:
	# 距离 = 武器所在位置 - 目标所在位置
	return 0.0

func _change_heat_value(value: float):
	if cur_heat_value > 0:
		cur_heat_value += value
		if cur_heat_value <= 0:
			cur_heat_value = 0
			_change_state(WeaponStats.NORMAL)
		if cur_heat_value > data.max_heat_value:
			cur_heat_value = data.max_heat_value * OVERHEATING_RATE
			_change_state(WeaponStats.OVERHEATING)
		# 更新热值显示条
	pass

func _change_state(state : WeaponStats):
	weapon_state = state
	weapon_state_changed.emit(weapon_state)
	pass

func _can_fire(target: Node2D) -> bool:
	var flag: bool = false
	# 判断目标是否在射程内
	if _calculate_distance(target) <= data.range:
		flag = true
	# 判断当前武器状态 -> 是否过热,损坏或者下线
	flag = flag && weapon_state == WeaponStats.NORMAL
	return flag

# 武器攻击逻辑
func _fire_weapon(ship: Node):
	match data.weapon_type:
		WeaponItem.WeaponType.PROJECTILE:
			_fire_projectile(ship.global_position)
		WeaponItem.WeaponType.BEAM:
			_fire_beam(ship.global_position)
		WeaponItem.WeaponType.MISSILE:
			_fire_missile(ship.global_position)
	ship.consume_energy(data.energy_cost)
	pass

# 弹道武器实现
func _fire_projectile(pos: Vector2):
	# 创建子弹
	var proj = data.projectile_scene.instantiate()
	#proj.init(pos, ship.target_position, data)
	get_tree().current_scene.add_child(proj)
	pass

# 光束武器实现（需持续调用）
func _fire_beam(pos: Vector2):
	pass

# 导弹武器实现
func _fire_missile(pos: Vector2):
	pass
