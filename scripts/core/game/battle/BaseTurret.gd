extends Node2D

class_name BaseTurret

const BULLET = preload("res://scenes/instance/Bullet.tscn")

# 炮塔状态
enum TurretState{
	IDEL,
	FIGHTING
}

# 信号
signal bullet_fired(bullet_instance: Node2D)

@export var bullet_scene: PackedScene
@export_group("基础")
@export var attack_range: float = 400.0  # 攻击范围
@export var stop_threshold: float = 0.5  # 停止阈值（度）

@export_group("子弹")
## 发射间隔（秒）
@export var fire_rate: float = 0.5  
## 子弹速度
@export var bullet_speed: float = 300.0
## 每次射击发射子弹数量
@export var bullets_per_shot: int = 1	
## 子弹连发间隔
@export var burst_delay: float = 0.1
## 是否开启子弹散布
@export var enable_spread: bool = true
## 散布角度（度）
@export var spread_angle: float = 5.0 

@export_group("旋转")
## 最大旋转角度（左右各45度）
@export var max_rotation_degrees: float = 90.0:  
	set(value):
		max_rotation_degrees = value
		_rotation_limit = value / 2
	get: 
		return max_rotation_degrees
## 旋转速度（度/秒）
@export var rotate_speed: float = 90.0  
@export var idle_rotate_limit: float = 30
@export var idle_rotate_delay: float = 5

@onready var _fire_marker: Marker2D = $FireMarker
@onready var _turret_sprite: Sprite2D = $Sprite

# 状态变量
var _can_fire: bool = true
var _base_rotation: float = 0.0  # 基础朝向（右侧为0度）
var _turret_direction: Vector2

var _rotation_limit: float
var _current_angle: float = 0.0
var _target_angle: float = 0.0

var _current_burst_count: int = 0
var _can_shoot: bool = true

var _is_idle: bool = true
var _is_idle_rotating: bool = false
var _can_idle_rotate: bool = true
var _turret_state: TurretState = TurretState.IDEL

func _ready() -> void:
	# 初始化基础朝向
	_base_rotation = rotation_degrees
	_turret_direction = _get_turret_direction()
	_rotation_limit = max_rotation_degrees / 2
	_current_burst_count = bullets_per_shot
	pass

func _process(delta: float) -> void:
	#_handle_idle_rotation(delta)
	pass

func _set_turret_state(state: TurretState) -> void:
	_turret_state = state
	match state:
		TurretState.IDEL:
			get_tree().create_timer(idle_rotate_delay).timeout.connect(
				func(): _is_idle = true)
		TurretState.FIGHTING:
			_is_idle = false
	pass

func set_idel_state() -> void:
	_set_turret_state(TurretState.IDEL)
	pass

func _handle_idle_rotation(delta: float):
	if _is_idle && _can_idle_rotate:
		# 随机生成新的目标角度
		if !_is_idle_rotating:
			_target_angle = _current_angle + randf_range(-idle_rotate_limit, idle_rotate_limit)
		_rotate_with_fixed_speed(rotate_speed / 4, delta)
		rotation_degrees = _current_angle + _base_rotation
			
		_is_idle_rotating = !is_equal_approx(_current_angle, _target_angle)
		if !_is_idle_rotating:
			_can_idle_rotate = false
			get_tree().create_timer(idle_rotate_delay).timeout.connect(
				func (): _can_idle_rotate = true)


func _get_turret_direction() -> Vector2:
	return _fire_marker.global_position - global_position

func _aim_at_target(target: Node2D, delta: float) -> void:
	# 获取鼠标位置
	#var mouse_pos = get_global_mouse_position()
	_set_turret_state(TurretState.FIGHTING)
	var rad: = _turret_direction.angle_to(target.global_position - global_position)
	# 计算目标角度（相对于炮塔自身）
	_target_angle = rad_to_deg(rad) - _base_rotation
	
	# 限制旋转角度范围
	_target_angle = clamp(_target_angle, -_rotation_limit, _rotation_limit)
	_rotate_with_fixed_speed(rotate_speed, delta)
	
	# 应用旋转（加上基础朝向）
	rotation_degrees = _current_angle + _base_rotation

func _return_to_default_position(delta: float):
	# 缓慢回归到0度位置
	_target_angle = 0
	_rotate_with_fixed_speed(rotate_speed, delta)

func _rotate_with_fixed_speed(fixed_speed: float, delta: float):
	var angle_diff = _target_angle - _current_angle

	# 如果角度差很小，直接到达目标
	if abs(angle_diff) <= stop_threshold:
		_current_angle = _target_angle
		return

	# 计算旋转方向
	var rotation_direction = sign(angle_diff)

	# 计算这一帧应该旋转的角度
	var rotation_amount = fixed_speed * delta

	# 如果剩余角度小于这一帧的旋转量，直接到达目标
	if abs(angle_diff) <= rotation_amount:
		_current_angle = _target_angle
	else:
		# 固定速度旋转
		_current_angle += rotation_direction * rotation_amount

func _is_target_in_fire_angle(target: Node2D) -> bool:
	var direction_to_target = (target.global_position - global_position).normalized()
	var angle_to_target = rad_to_deg(_get_turret_direction().angle_to(direction_to_target))
	return abs(angle_to_target) <= 5.0  # 5度误差范围内



func _fire_bullet() -> void:
	if !_can_fire || !_can_shoot:
		return
	#if not bullet_scene:
		#push_error("子弹场景未设置！")
		#return
	var bullet_instance : Node2D = BULLET.instantiate()
	get_tree().current_scene.add_child(bullet_instance )

	var turret_dir: Vector2 = _fire_marker.global_position - global_position
	var spread_direction = _apply_spread(turret_dir.normalized())

	bullet_instance.setup(_fire_marker.global_position, \
				spread_direction, bullet_speed, attack_range, self)
	
	_current_burst_count -= 1
	_can_shoot = false
	get_tree().create_timer(burst_delay).timeout.connect(_enable_shoot)
	
	if _current_burst_count <= 0:
	# 发射冷却
		_can_fire = false
		_current_burst_count = bullets_per_shot
		get_tree().create_timer(fire_rate).timeout.connect(_enable_fire)
	pass

func _apply_spread(base_direction: Vector2) -> Vector2:
	if not enable_spread:
		return base_direction
	# 计算散布角度（随机或基于索引）
	var spread_rad: float
	spread_rad = deg_to_rad(randf_range(-spread_angle, spread_angle))
	
	# 应用散布
	return base_direction.rotated(spread_rad)

func _enable_fire():
	_can_fire = true

func _enable_shoot():
	_can_shoot = true
