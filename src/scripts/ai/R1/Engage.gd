extends EnemyR1State

@export var max_horizontal_distance := 15.0
@onready var max : Timer = $Max
@export var think_ahead_time := 0.5

func process(delta):
	var base = get_parent()
	base.process(delta)
	var guessed_position = Global.player.body.global_position + Global.player.body.linear_velocity * think_ahead_time
	base.set_target_aim_position(guessed_position)
	if base.is_player_in_sight():
		var h_sqr_dst = ((Global.player.body.global_position - enemy.global_position) * Vector3(1, 0, 1)).length_squared()
		if h_sqr_dst >= max_horizontal_distance * max_horizontal_distance:
			_state_machine.transition_to('Base/Approach')
			return
	else:
		_state_machine.transition_to('Base/Approach')
		return
	
	if !enemy.anim_player.current_animation.begins_with('shoot_'):
		enemy.anim_player.play('shoot_' + str(randi() % 3 + 1))

func physics_process(delta):
	_parent.physics_process(delta)

func enter(msg : Dictionary = {}):
	max.start()
	
func exit():
	max.stop()
	enemy.anim_player.play('RESET')

func _on_max_timeout():
	_state_machine.transition_to('Base/Approach')
