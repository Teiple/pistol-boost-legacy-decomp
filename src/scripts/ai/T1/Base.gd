extends EnemyT1State

@export var projectile_scene : PackedScene
var target_aim_position = null
var current_aim_direction = null
var rotate_accel := 10.0

func _ready():
	await owner.ready
	enemy.health_component.connect('took_damage', _on_enemy_took_damage)
	enemy.health_component.connect('died', _on_enemy_died)

func process(delta):
	if target_aim_position == null: return
	if current_aim_direction == null:
		current_aim_direction = -enemy.head_aim.global_transform.basis.z
	var target_aim_direction = (target_aim_position - enemy.head_aim.global_position).normalized()
	if target_aim_direction.dot(Vector3.DOWN) < 0.5:
		current_aim_direction = current_aim_direction.slerp(target_aim_direction, 1.0 - pow(0.5, rotate_accel * delta))
	enemy.head_aim.look_at(enemy.head_aim.global_position + current_aim_direction)
	

func is_point_in_sight(point : Vector3, target : Node3D) -> bool:
	enemy.sight_raycast.target_position = enemy.sight_raycast.to_local(point)
	enemy.sight_raycast.force_raycast_update()
	if !enemy.sight_raycast.is_colliding() || enemy.sight_raycast.get_collider() == target:
		return true
	return false

func is_player_in_sight() -> bool:
	return is_point_in_sight(Global.player.body.global_position, Global.player.body)

func shoot():
	var projectile = projectile_scene.instantiate() as Projectile
	Global.current_scene.add_child(projectile)
	projectile.global_position = enemy.shooting_point.global_position
	if current_aim_direction != null:
		projectile.look_at(enemy.shooting_point.global_position + current_aim_direction)
	enemy.cannon_muzzle.fire()
	enemy.sounds.get_node('%Fire1').play()

func set_target_aim_position(new_target_aim_position):
	if new_target_aim_position == null:
		return
	target_aim_position = new_target_aim_position

func _on_enemy_took_damage(health_comp : HealthComponent):
	enemy.get_node('%FlashEffectComponent').flash()

func _on_enemy_died(health_comp : HealthComponent):
	_state_machine.transition_to('Die')
