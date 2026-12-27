extends EnemyD1State

@export var min_distance := 5.0

func process(delta):
	var base = get_parent()
	base.process(delta)
	base.set_target_position(Global.player.body.global_position)
	
	if base.is_player_in_sight():
		base.set_aim_target_position(Global.player.body.global_position)
		if enemy.global_position.distance_squared_to(Global.player.body.global_position) <= min_distance * min_distance:
			_state_machine.transition_to('Base/Aim')
	else:
		_state_machine.transition_to('Base/Search')
	
func physics_process(delta):
	_parent.physics_process(delta)

func exit():
	var base = get_parent()
	base.stop_moving()
