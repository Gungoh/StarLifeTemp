extends Node

class_name ShipMovement

enum MovementMode {
	NORMAL,         # 正常模式
	DRIFT,          # 漂移模式
	PRECISE,        # 精确模式
	COMBAT          # 战斗模式
}

@export_group("基本参数")
@export var ship: CharacterBody2D
## 质量
@export var mass: float = 1.0
## 阻尼
@export var drag_coefficient: float = 0.3
## 转向阻尼
@export var angular_drag: float = 0.8

@export_group("速度参数")
## 最大航速
@export var max_speed: float = 300.0
## 加速度
@export var acceleration: float = 800.0
## 减速度
@export var deceleration: float = 600.0

@export_group("转向参数")
## 转向速度(度/秒)
@export var rotation_speed: float = 90.0 
## 转向加速度
@export var rotation_acceleration: float = 60.0
## 自动侧向移动
@export var auto_strafe: bool = false  

# 状态变量
var _current_velocity: Vector2 = Vector2.ZERO
var _current_angular_velocity: float = 0.0
var _target_rotation_speed: float = 0.0
var _cur_direction: Vector2 = Vector2.UP
var _movement_input: Vector2 = Vector2.ZERO
var _movement_mode: MovementMode = MovementMode.NORMAL

func _physics_process(delta):
	_handle_input()
	_update_physics(delta)
	ship.move_and_slide()

func _handle_input():
	# 移动输入 (WASD 或 箭头键)
	_movement_input = Vector2.ZERO
	if Input.is_action_pressed("ui_up"):
		_movement_input.y = 1.0
	if Input.is_action_pressed("ui_down"):
		_movement_input.y = -1.0

	# 旋转输入
	var rotation_input = 0.0
	if Input.is_action_pressed("ui_left"):
		rotation_input = -1.0
	if Input.is_action_pressed("ui_right"):
		rotation_input = 1.0

	_target_rotation_speed = rotation_input * rotation_speed

func _update_physics(delta):
	_update_rotation(delta)
	_update_movement(delta)

func _update_rotation(delta):
	# 应用旋转加速度
	_current_angular_velocity = move_toward(
		_current_angular_velocity, 
		_target_rotation_speed, 
		rotation_acceleration * delta
	)
	
	# 应用旋转
	var degrees: float = _current_angular_velocity * delta
	ship.rotation_degrees += degrees
	_cur_direction = _cur_direction.rotated(deg_to_rad(degrees))
	# 应用角阻力
	_current_angular_velocity *= (1.0 - angular_drag * delta)

func _update_movement(delta):
		
	var move_dir: = _movement_input.y * _cur_direction.normalized()
	
	_current_velocity += move_dir * acceleration * delta
	
	# 应用阻尼
	var drag_force = -_current_velocity * drag_coefficient
	_current_velocity += drag_force * delta
	
	if _current_velocity.length() > max_speed:
		_current_velocity = move_dir * max_speed

	print("_current_velocity", _current_velocity)
	ship.velocity = _current_velocity
	pass
