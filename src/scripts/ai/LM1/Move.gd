extends EnemyLM1State

@export var think_ahead_time := 0.5
@onready var min : Timer = $Min
@export var lock_horizontal_distance := 2.0
@export var max_distance := 10.0

func process(delta):
	var base = get_parent()
	base.process(delta)
	
	var sqr_dst = (Global.player.body.global_position - enemy.global_position).length_squared()
	if sqr_dst > max_distance * max_distance || !base.is_player_in_sight():
		_state_machine.transition_to('Base/Wander')
		return
	
	var guessed_position = Global.player.body.global_position + Global.player.body.linear_velocity * think_ahead_time
	base.set_target_position(guessed_position)
	
	if min.is_stopped() && base.is_player_in_sight():
		var sqr_h_g_dst = ((guessed_position - enemy.global_position) * Vector3(1, 0, 1)).length_squared()
		if sqr_h_g_dst <= lock_horizontal_distance * lock_horizontal_distance:
			_state_machine.transition_to('Base/Lock')
			return
		if base.is_navigation_finished() && sqr_h_g_dst > pow(max_distance, 2.0):
			_state_machine.transition_to('Base/Wander')
			return
	
func physics_process(delta):
	_parent.physics_process(delta)

func enter(msg : Dictionary = {}):
	min.start()

func exit():
	min.stop()
	var base = get_parent()
	base.set_target_position(Vector3(), true)
