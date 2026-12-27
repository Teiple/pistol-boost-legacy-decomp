extends EnemyT1State

@export var projectile_scene : PackedScene
var target_aim_position = null
@export var shoot_radius := 8.0
@export var think_ahead_time := 0.5

func process(delta):
	var base = get_parent()
	base.process(delta)
	var guessed_position = Global.player.body.global_position + Global.player.body.linear_velocity * think_ahead_time
	base.set_target_aim_position(guessed_position)
	if base.is_player_in_sight() && enemy.global_position.distance_squared_to(Global.player.body.global_position) <= shoot_radius * shoot_radius:
		if !enemy.anim_player.current_animation.begins_with('shoot_'):
			enemy.anim_player.play('shoot_' + str(randi() % 3 + 1))

func enter(msg : Dictionary = {}):
	await get_tree().process_frame
	enemy.ground_raycast.force_raycast_update()
	if enemy.ground_raycast.is_colliding():
		enemy.global_position = enemy.ground_raycast.get_collision_point()
