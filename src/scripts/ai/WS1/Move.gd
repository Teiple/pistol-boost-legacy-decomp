extends EnemyWS1State

func physics_process(delta):
	var last_rig_transform = enemy.rig.global_transform
	enemy.global_position += -enemy.global_transform.basis.z * enemy.move_speed * delta
	enemy.global_position.z = 0
	for r in enemy.raycasts.get_children():
		r = r as RayCast3D
		r.force_raycast_update()
#	if enemy.ground_raycast.is_colliding():
#		enemy.global_position = enemy.ground_raycast.get_collision_point()
#		enemy.rotate_object_local(Vector3.RIGHT, -enemy.global_transform.basis.y.angle_to(enemy.ground_raycast.get_collision_normal()))
#		enemy.rig.global_transform = last_rig_transform
#		return
	if enemy.wall_raycast.is_colliding():
		enemy.global_position = enemy.wall_raycast.get_collision_point()
		enemy.rotate_object_local(Vector3.RIGHT, enemy.global_transform.basis.y.angle_to(enemy.wall_raycast.get_collision_normal()))
		enemy.rig.global_transform = last_rig_transform
		return
	if !enemy.ground_raycast.is_colliding() && enemy.edge_raycast.is_colliding():
		enemy.global_position = enemy.edge_raycast.get_collision_point()
		enemy.rotate_object_local(Vector3.RIGHT, -enemy.global_transform.basis.y.angle_to(enemy.edge_raycast.get_collision_normal()))
		enemy.rig.global_transform = last_rig_transform
		return

func process(delta):
	enemy.rig.rotation = lerp(enemy.rig.rotation, Vector3.ZERO, 1.0 - pow(0.5, 20.0 * delta))
	enemy.rig.position = lerp(enemy.rig.position, Vector3.ZERO, 1.0 - pow(0.5, 20.0 * delta))

func enter(msg : Dictionary = {}):
	await get_tree().process_frame
	var ground_rc_target_temp = enemy.ground_raycast.target_position
	enemy.ground_raycast.target_position = Vector3.FORWARD * 1.0
	enemy.ground_raycast.force_raycast_update()
	if enemy.ground_raycast.is_colliding():
		enemy.global_position = enemy.ground_raycast.get_collision_point()
	enemy.ground_raycast.target_position = ground_rc_target_temp
	enemy.look_at(enemy.global_position + enemy.global_transform.basis.x * (randi() % 2 * 2 - 1), enemy.global_transform.basis.y)
	enemy.health_component.connect('took_damage', _on_enemy_took_damage)
	enemy.health_component.connect('died', _on_enemy_died)

func _on_enemy_took_damage(health_comp : HealthComponent):
	enemy.get_node('%FlashEffectComponent').flash()

func _on_enemy_died(health_comp : HealthComponent):
	_state_machine.transition_to('Die')
