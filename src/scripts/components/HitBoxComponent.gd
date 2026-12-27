extends Area3D
class_name HitBoxComponent

@export var damage_multiplier := 1.0
@onready var health_component : HealthComponent = owner.get_node("%HealthComponent")
@onready var collision_shape : CollisionShape3D = $CollisionShape3D
@onready var collision_layer_on_start : int = collision_layer

func take_damage(info : AttackInfo):
	if !health_component || damage_multiplier <= 0: return
	info.damage *= damage_multiplier
	info.hit_force *= damage_multiplier
	health_component.take_damage(info)
	if health_component.is_dead:
		set_disabled(true)

func set_disabled(is_disabled : bool):
	if !is_disabled:
		collision_layer = collision_layer_on_start
	else:
		collision_layer = 0
