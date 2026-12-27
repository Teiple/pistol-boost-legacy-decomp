extends Node3D
class_name  Player

signal ammo_update

@onready var body : RigidBody3D = $Body
@onready var direction_guider : Node3D = $DirectionGuider
@onready var joint : Generic6DOFJoint3D = $Generic6DOFJoint3D
@onready var jump_buffer : Timer = $JumpBuffer
@onready var jump_cooldown : Timer = $JumpCooldown
@onready var ground_raycast : RayCast3D = $GroundRayCast
@onready var ground_raycast_offset := ground_raycast.position.y
@export var boost_speed_single := 5.0
@export var boost_speed_multi := 8.0
@onready var weapon_manager : WeaponManager = %WeaponManager
@onready var muzzle : Muzzle = %Muzzle
@onready var health_component : HealthComponent = %HealthComponent
@onready var anim_player : AnimationPlayer = %AnimationPlayer
@export var max_speed := 20.0
@onready var crosshair : Node3D = %Crosshair
var primary_fire_mode : FireMode.Mode = FireMode.Mode.NORMAL
var primary_fire_current_ammo := FireMode.NumberType.INFINITE
@onready var camera : Camera3D = $Camera3D

enum Fire{
	PRIMARY,
	SECONDARY
}

func _ready():
	health_component.connect('took_damage', _on_player_took_damage)
	health_component.connect('died', _on_player_died)

func _on_player_took_damage(health_comp : HealthComponent):
	body.apply_central_impulse(health_comp.last_attack_info.get_attack_vector())

func _on_player_died(health_comp : HealthComponent):
	_on_player_took_damage(health_comp)
	Global.current_game.request_game_over()

func _unhandled_input(event):
	if health_component.is_dead:
		return
	
	if primary_fire_mode != FireMode.Mode.FULL_AUTOMATIC && event.is_action_pressed('shoot_1'):
		if fire_request(Fire.PRIMARY):
			shoot_primary(primary_fire_mode)
			shot_boost(boost_speed_single)
		return
	if event.is_action_pressed('shoot_2'):
		if fire_request(Fire.SECONDARY):
			shoot_secondary(FireMode.Mode.SHOTGUN)
			shot_boost(boost_speed_multi)
		return

func fire_request(fire : Fire) -> bool:
	if fire == Fire.PRIMARY && primary_fire_current_ammo != FireMode.NumberType.INFINITE:
		return primary_fire_current_ammo > 0
	return true

func shoot_primary(mode : FireMode.Mode = primary_fire_mode):
	if primary_fire_current_ammo != FireMode.NumberType.INFINITE:
		if primary_fire_current_ammo <= 0:
			return
		else:
			primary_fire_current_ammo -= 1
	muzzle.fire()
	anim_player.stop()
	anim_player.play('shoot')
	weapon_manager.shoot(weapon_manager.global_position, -weapon_manager.global_transform.basis.z, mode)
	if primary_fire_current_ammo < 1:
		set_primary_fire_mode(FireMode.Mode.NORMAL)
	else:
		emit_signal('ammo_update')

func shoot_secondary(mode : FireMode.Mode = FireMode.Mode.SHOTGUN):
	muzzle.fire()
	anim_player.stop()
	anim_player.play('shoot')
	weapon_manager.shoot(weapon_manager.global_position, -weapon_manager.global_transform.basis.z, mode)

func _process(delta):
	direction_guider.global_position = body.global_position
	if health_component.is_dead:
		return
	var i = get_mouse_world_position()
	var a = Vector3.DOWN.angle_to(i - direction_guider.global_position)
	var s_d = direction_guider.global_position.distance_squared_to(i)
	if a > deg_to_rad(2.0) && a < deg_to_rad(178.0) && s_d >= 0.01:
		direction_guider.look_at(i)
	crosshair.global_position = i

func get_mouse_world_position() -> Vector3:
	var mouse_pos = get_viewport().get_mouse_position()
	var o = camera.project_ray_origin(mouse_pos)
	var n = camera.project_ray_normal(mouse_pos)
	var i = Plane(Vector3(0,0,1), Vector3(0, 0, 0)).intersects_ray(o, n)
	return i

func _physics_process(delta):
	if body.linear_velocity.length_squared() > max_speed * max_speed:
		body.linear_velocity = body.linear_velocity.normalized() * max_speed

func is_grounded() -> bool:
	ground_raycast.global_position = body.global_position + Vector3.UP * ground_raycast_offset
	ground_raycast.force_raycast_update()
	return ground_raycast.is_colliding()

func shot_boost(boost_amount : float):
	if boost_amount == boost_speed_multi:
		body.linear_velocity = body.global_transform.basis.z * boost_amount
	else:
		body.apply_central_impulse(body.global_transform.basis.z * boost_amount)
#	body.linear_velocity = body.global_transform.basis.z * jump_veloc

func set_primary_fire_mode(mode : FireMode.Mode):
	primary_fire_mode = mode
	primary_fire_current_ammo = FireMode.get_ammo(mode)
	emit_signal("ammo_update")

func get_current_primary_fire_mode_name():
	return FireMode.get_mode_name(primary_fire_mode)
