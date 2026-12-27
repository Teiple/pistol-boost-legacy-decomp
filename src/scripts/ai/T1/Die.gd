extends EnemyT1State

func enter(msg : Dictionary = {}):
	var d_v = enemy.destroyed_version.instantiate() as EnemyDestroyed
	Global.current_scene.add_child(d_v)
	d_v.global_transform = enemy.global_transform
	
	await get_tree().process_frame
	d_v.copy_pose(enemy.skeleton)
	enemy.hide()
	await get_tree().process_frame
	d_v.start()
	enemy.call_deferred('queue_free')
	
	EffectSpawner.spawn("ExplosionEffect", enemy.global_position, Vector3.UP)
	PowerupManager.spawn(enemy.get_node('%CenterHint').global_position)
	Global.current_game.bots_destroyed += 1
