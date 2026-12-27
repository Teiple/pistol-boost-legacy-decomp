extends EnemyR1State

var target_position = null
var target_aim_position = null
var current_direction := Vector3.ZERO
@export var projectile_scene : PackedScene
var anim_param_target_values : Dictionary = {}

func _ready():
	super._ready()
	await owner.ready
	enemy.health_component.connect('took_damage', _on_enemy_took_damage)
	enemy.health_component.connect('died', _on_enemy_died)
	
func process(delta):
	_handle_rotation(delta)
	_handle_anim_tree_param_smoothing(delta)
	
func physics_process(delta):
	enemy.move(delta)

func _on_enemy_took_damage(health_comp : HealthComponent):
	enemy.get_node('%FlashEffectComponent').flash()
	enemy.anim_tree["parameters/hit/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE

func _on_enemy_died(health_comp : HealthComponent):
	_state_machine.transition_to('Die')

func _handle_rotation(delta):
	var p = Vector3(Global.player.body.global_position.x, enemy.global_position.y, Global.player.body.global_position.z)
	var target_direction = (p - enemy.global_position).normalized()
	if current_direction == Vector3.ZERO:
		current_direction = -enemy.global_transform.basis.z
	if current_direction.angle_to(target_direction) > deg_to_rad(179.0):
		target_direction = current_direction.rotated(Vector3.UP, deg_to_rad(170.0))
	if target_direction != Vector3.ZERO:
		current_direction = current_direction.slerp(target_direction, 1.0 - pow(0.5, 10.0 * delta))
	enemy.look_at(enemy.global_position + current_direction)
	_handle_upper_aiming(delta)

func _handle_upper_aiming(delta):
	if target_aim_position == null: return
	var dir1 = -enemy.global_transform.basis.z
	var dir2 = target_aim_position - enemy.chest.global_position
	var angle = dir1.signed_angle_to(dir2, enemy.global_transform.basis.x)
	angle = rad_to_deg(angle)
	var cur_val = enemy.anim_tree["parameters/aim/blend_position"]
	enemy.anim_tree["parameters/aim/blend_position"] = lerpf(cur_val, angle / 90.0, 1.0 - pow(0.5, 20.0 * delta))
	enemy.anim_tree["parameters/aim_hit/blend_position"] = enemy.anim_tree["parameters/aim/blend_position"]
	enemy.anim_tree["parameters/aim_shoot/blend_position"] = enemy.anim_tree["parameters/aim/blend_position"]
	
func set_target_position(new_target_position, reset : bool = false):
	if new_target_position == null:
		return
	if reset:
		enemy.set_movement_target(enemy.global_position)
		return
	if target_position != null && new_target_position.distance_squared_to(target_position) < 0.01:
		return
	target_position = new_target_position
	enemy.set_movement_target(new_target_position)

func set_target_aim_position(new_target_aim_position, reset : bool = false):
	if new_target_aim_position == null:
		return
	if reset:
		target_aim_position = enemy.chest.global_position - enemy.global_transform.basis.z
		return
	target_aim_position = new_target_aim_position

func is_point_in_sight(point : Vector3, target : Node3D) -> bool:
	enemy.sight_raycast.target_position = enemy.sight_raycast.to_local(point)
	enemy.sight_raycast.force_raycast_update()
	if !enemy.sight_raycast.is_colliding() || enemy.sight_raycast.get_collider() == target:
		return true
	return false

func is_player_in_sight() -> bool:
	return is_point_in_sight(Global.player.body.global_position, Global.player.body)

func is_friend_ahead(distance : float) -> bool:
	enemy.sight_raycast.target_position = enemy.sight_raycast.to_local(enemy.sight_raycast.global_position - enemy.global_transform.basis.z * distance)
	enemy.sight_raycast.force_raycast_update()
	if enemy.sight_raycast.is_colliding() && enemy.sight_raycast.get_collider().is_in_group('enemy'):
		return true
	return false

func shoot():
	enemy.anim_tree["parameters/shoot/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
	var projectile = projectile_scene.instantiate() as Projectile
	Global.current_scene.add_child(projectile)
	projectile.global_position = enemy.shooting_point.global_position
	if target_aim_position != null:
		projectile.look_at(target_aim_position)
	enemy.cannon_muzzle.fire()
	enemy.sounds.get_node('%Fire1').play()
	#projectile.add_temporary_exceptions(enemy.hitboxes)

func set_target_anim_tree_param_value(param : String, value : float):
	anim_param_target_values[param] = value

func _handle_anim_tree_param_smoothing(delta):
	for p in anim_param_target_values.keys():
		var current_val = enemy.anim_tree["parameters/" + p]
		enemy.anim_tree["parameters/" + p] = lerpf(current_val, anim_param_target_values[p], 1.0 - pow(0.5, 10.0 * delta))

func is_navigation_finished() -> bool:
	return enemy.navigation_agent.is_navigation_finished()
