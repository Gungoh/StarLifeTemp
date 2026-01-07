extends Node2D

# 导出变量
@export var speed: float = 300.0
@export var max_distance: float = 400.0
@export var damage: int = 10

@onready var sprite: Sprite2D = $Sprite

# 状态变量
var _direction: Vector2 = Vector2.RIGHT
var _distance_traveled: float = 0.0
var _source_turret: BaseTurret

func setup(fire_pos: Vector2, dir: Vector2, set_speed: int, range: float, turret: BaseTurret) -> void:
	# 设置子弹初始位置和方向
	global_position = fire_pos
	_direction = dir
	speed = set_speed
	max_distance = range
	_source_turret = turret

func _process(delta):
	_move_bullet(delta)
	_check_distance(delta)

func _move_bullet(delta):
	var movement = _direction * speed * delta
	position += movement
	_distance_traveled += movement.length()
	
	# 旋转子弹朝向移动方向
	rotation = _direction.angle()

func _check_distance(delta):
	if _distance_traveled >= max_distance:
		_destroy_bullet("超出射程")

func _destroy_bullet(reason: String = ""):
	# 显示击中效果
	#if hit_effect:
		#hit_effect.emitting = true
		#sprite.visible = false
		#collision_shape.set_deferred("disabled", true)
		#
		## 等待粒子效果结束
		#await get_tree().create_timer(hit_effect.lifetime).timeout
	#
	# 发射击中信号
	#if _source_turret:
		#_source_turret.target_hit.emit(self)
	
	print("子弹消失: " + reason)
	queue_free()
