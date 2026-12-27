extends EnemyD1State

var target_aim_position = null
var target_position = null
var current_aim_direction : Vector3
@export var rotation_acceleration := 30.0

func _ready():
	super._ready()
	await owner.ready
	enemy.health_component.connect("took_damage", _on_enemy_took_damage)
	enemy.health_component.connect("died", _on_enemy_died)

func unhandled_input(event):
	pass

func process(delta):
#	set_target_position(Global.player.body.global_position)
#	set_aim_target_position(Global.player.body.global_position)
	if current_aim_direction == Vector3.ZERO:
		current_aim_direction = -enemy.global_transform.basis.z
	if target_aim_position == null:
		return
	var target_aim_direction = enemy.global_position.direction_to(target_aim_position)
	current_aim_direction = current_aim_direction.slerp(target_aim_direction, 1.0 - pow(0.5, rotation_acceleration * delta))
	enemy.look_at(enemy.global_position + current_aim_direction)
	
func physics_process(delta):
	pass


func enter(msg: Dictionary = {}):
	pass

func exit():
	pass

func set_target_position(new_target_position):
	if new_target_position == null:
		return
	if target_position != null && new_target_position.distance_squared_to(target_position) <= 0.01:
		return
	target_position = new_target_position
	enemy.set_target_position(target_position)

func stop_moving():
	enemy.set_target_position(enemy.global_position)

func set_aim_target_position(new_target_position):
	if new_target_position == null:
		return
	target_aim_position = new_target_position

func is_point_in_sight(point : Vector3, target : Node3D) -> bool:
	enemy.sight_raycast.target_position = enemy.sight_raycast.to_local(point)
	enemy.sight_raycast.force_raycast_update()
	if !enemy.sight_raycast.is_colliding() || enemy.sight_raycast.get_collider() == target:
		return true
	return false

func is_player_in_sight() -> bool:
	return is_point_in_sight(Global.player.body.global_position, Global.player.body)

func is_navigation_finished() -> bool:
	if !enemy.has_destination:
		return false
	if enemy.current_path_idx == enemy.current_path.size() - 1 && enemy.global_position.distance_squared_to(enemy.current_path[enemy.current_path_idx]) <= enemy.path_distance * enemy.path_distance:
		return true
	return false

func _on_enemy_took_damage(health_comp : HealthComponent):
	enemy.get_node("%FlashEffectComponent").flash()

func _on_enemy_died(health_comp : HealthComponent):
	_state_machine.transition_to('Die')
