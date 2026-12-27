extends Node
class_name HealthComponent

signal took_damage(health_component)
signal died(health_component)
signal healed(health_component)

@export var max_health := 100.0
@onready var current_health := max_health
@export var one_shot := false
var is_dead := false
@onready var last_attack_info : AttackInfo = AttackInfo.new()
var consecutive_damage := 0.0
@export var use_consecutive_damage := true
@export var consecutive_damage_speed := 20.0
@export var invincible := false
@export var health_clamp := 0.0
@export var health_clamp_offset := 0.0


func heal(amount : float):
	if current_health >= max_health:
		return
	current_health += amount
	current_health = clampf(current_health, 0, max_health)
	emit_signal('healed', self)

func take_damage(info : AttackInfo):
	if is_dead: return
	last_attack_info = info
	if !invincible:
		current_health -= info.damage
		if health_clamp > 0.0 && current_health < health_clamp:
			current_health = health_clamp + health_clamp_offset
			health_clamp = 0.0
	if use_consecutive_damage:
		consecutive_damage += info.damage
	if (!invincible && one_shot) || current_health <= 0:
		current_health = 0
		die()
		return
	if owner is RigidBody3D:
		owner.apply_central_impulse(info.get_attack_vector())
	emit_signal("took_damage", self)


func die():
	if is_dead: return
	is_dead = true
	emit_signal("died", self)

func _ready():
	if !use_consecutive_damage:
		set_process(false)

func _process(delta):
	consecutive_damage -= consecutive_damage_speed * delta
	if consecutive_damage < 0: consecutive_damage = 0

func reset_consecutive_damage():
	consecutive_damage = 0
