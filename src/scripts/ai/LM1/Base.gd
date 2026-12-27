extends EnemyLM1State

var target_position = null
var target_aim_position = null
@export var rotate_mul := 2.0
@export var max_rotate_speed := 10.0
var current_direction := 1.0

func _ready():
	super._ready()
	await owner.ready
	enemy.health_component.connect('took_damage', _on_enemy_took_damage)
	enemy.health_component.connect('died', _on_enemy_died)
	
func process(delta):
	var dir = 1.0
	if Global.player.body.global_position.x < enemy.global_position.x:
		dir = -1.0
	var speed = clampf((enemy.get_real_velocity() * Vector3(rotate_mul, 0, rotate_mul)).length(), 0.0, max_rotate_speed)
	enemy.body.rotate_y(dir * speed * delta)
	current_direction = dir
	
func physics_process(delta):
	enemy.move(delta)

func _on_enemy_took_damage(health_comp : HealthComponent):
	enemy.get_node('%FlashEffectComponent').flash()

func _on_enemy_died(health_comp : HealthComponent):
	_state_machine.transition_to('Die')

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

func is_point_in_sight(point : Vector3, target : Node3D) -> bool:
	enemy.sight_raycast.target_position = enemy.sight_raycast.to_local(point)
	enemy.sight_raycast.force_raycast_update()
	if !enemy.sight_raycast.is_colliding() || enemy.sight_raycast.get_collider() == target:
		return true
	return false

func is_player_in_sight() -> bool:
	return is_point_in_sight(Global.player.body.global_position, Global.player.body)

func is_friend_ahead(distance : float) -> bool:
	enemy.sight_raycast.target_position = enemy.sight_raycast.to_local(enemy.sight_raycast.global_position + Vector3.RIGHT * current_direction * distance)
	enemy.sight_raycast.force_raycast_update()
	if enemy.sight_raycast.is_colliding() && enemy.sight_raycast.get_collider().is_in_group('enemy'):
		return true
	return false

func is_navigation_finished() -> bool:
	return enemy.navigation_agent.is_navigation_finished()

func start_shooting():
	enemy.laser_beam.start()

func stop_shooting():
	enemy.laser_beam.stop()
