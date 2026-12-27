extends EnemyD1State

@onready var sight_timer : Timer = $Sight

func process(delta):
	var base = get_parent()
	base.process(delta)
	base.set_target_position(Global.player.body.global_position)
	if enemy.velocity.length_squared() > 0.01:
		base.set_aim_target_position(enemy.global_position + enemy.velocity)
	else:
		base.set_aim_target_position(Global.player.body.global_position)
		
	if base.is_player_in_sight() && sight_timer.is_stopped():
		sight_timer.start()
		
func physics_process(delta):
	_parent.physics_process(delta)

func _on_sight_timeout():
	_state_machine.transition_to('Base/Aim')

func enter(msg : Dictionary = {}):
	pass

func exit():
	var base = get_parent()
	sight_timer.stop()
	base.stop_moving()
