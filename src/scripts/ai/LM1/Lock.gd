extends EnemyLM1State


func process(delta):
	var base = get_parent()
	base.process(delta)
	base.set_target_position(Vector3(), true)

func physics_process(delta):
	_parent.physics_process(delta)
	
func enter(msg : Dictionary = {}):
	var base = get_parent()
	enemy.anim_player.play('shoot')
	await enemy.anim_player.animation_finished
	_state_machine.transition_to('Base/Wander')
