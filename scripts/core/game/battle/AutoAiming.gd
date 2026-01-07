extends Node

class_name AutoAiming

## 目标优先级
enum TargetPriority {
	CLOSEST,        # 最近
	LOWEST_HEALTH,  # 血量最低
	HIGHEST_THREAT  # 威胁最高
}

## 目标优先类型
enum TargetPriorityType {
	SHIP,			# 舰船
	Flying			# 飞行物(导弹,战斗机,障碍物)
}

signal target_lost()
signal target_changed(new_target: Node2D, old_target: Node2D)
signal target_acquired(target: Node2D)

# 导出变量
@export var turret: BaseTurret
@export var target_priority: TargetPriority = TargetPriority.CLOSEST
@export var target_type: TargetPriorityType = TargetPriorityType.SHIP
## 目标锁定时间（秒）
@export var target_lock_time: float = 1.0  
## 目标刷新频率（秒）
@export var target_refresh_rate: float = 0.2  

# 潜在目标
@export var _potential_targets: Array[Node2D] = []
var _current_target: Node2D
var _target_refresh_timer: float = 0.0

func _process(delta):
	_update_target_selection(delta)
	_handle_auto_aiming(delta)

func _update_target_selection(delta) -> void:
	_target_refresh_timer += delta
	if _target_refresh_timer >= target_refresh_rate:
		_target_refresh_timer = 0.0
		_select_best_target()
	pass


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):  # 空格键通常映射到 ui_accept
		print("ui_accept 动作触发（空格键）")
		_potential_targets.clear()

func _select_best_target():
	if _potential_targets.is_empty():
		if _current_target != null:
			_lose_target()
		return

# 过滤无效目标
	_potential_targets = _potential_targets.filter(func(target): return is_instance_valid(target))

	if _potential_targets.is_empty():
		if _current_target != null:
			_lose_target()
		return
	
	# 选择最佳目标（最近的目标）
	var best_target: Node2D = _get_target_by_priority()
	
	# 如果找到新目标
	if best_target and best_target != _current_target:
		_acquire_target(best_target)

func _lose_target():
	var old_target = _current_target
	_current_target = null
	target_lost.emit()
	turret.set_idel_state()
	if old_target:
		target_changed.emit(null, old_target)
	
	print("失去目标")

func _acquire_target(target: Node2D):
	var old_target = _current_target
	_current_target = target
	target_acquired.emit(target)
	
	if old_target:
		target_changed.emit(target, old_target)
	
	print("锁定目标: ", target.name)

func _handle_auto_aiming(delta):
	if _current_target != null and is_instance_valid(_current_target):
		# 自动瞄准当前目标
		turret._aim_at_target(_current_target, delta)
		if turret._is_target_in_fire_angle(_current_target):
			turret._fire_bullet()
	pass

func _get_target_by_priority() -> Node2D:
	var target: Node2D = null
	match target_priority:
		TargetPriority.CLOSEST:
			target = _get_closest_target()
		TargetPriority.LOWEST_HEALTH:
			target = _get_lowest_health_target()
		TargetPriority.HIGHEST_THREAT:
			target = _get_highest_threat_target()
		_:
			target = _get_closest_target()
	return target

func _get_closest_target() -> Node2D:
	var best_target: Node2D = null
	var best_distance: float = INF
	
	for target in _potential_targets:
		var distance = turret.global_position.distance_to(target.global_position)
		if distance < best_distance:
			best_distance = distance
			best_target = target
	
	return best_target

func _get_lowest_health_target() -> Node2D:
	var best_target: Node2D = null
	var best_health: float = INF

	for target in _potential_targets:
		var health = INF
		if target.has_method("get_health"):
			health = target.get_health()
		
		if health < best_health:
			best_health = health
			best_target = target
	
	return best_target

func _get_highest_threat_target() -> Node2D:
	var best_target: Node2D = null
	var best_threat: float = -INF
	
	for target in _potential_targets:
		var threat = _calculate_threat_level(target)
		if threat > best_threat:
			best_threat = threat
			best_target = target
	
	return best_target

## 计算威胁等级
func _calculate_threat_level(target: Node2D) -> float:
	var threat: = 0.0
	# 距离因素
	
	# 血量因素
	
	# 舰船等级..
	
	return threat
