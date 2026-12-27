extends EnemyD1State

@onready var max_timer : Timer = $Max
@export var max_distance := 7.0
@export var think_ahead_time := 0.5
@onready var default_max_time := max_timer.wait_time

func process(delta):
	var base = get_parent()
	base.process(delta)
	
	if base.is_player_in_sight():
		var guessed_position = Global.player.body.global_position + Global.player.body.linear_velocity * think_ahead_time
		base.set_aim_target_position(guessed_position)
		if enemy.global_position.distance_squared_to(Global.player.body.global_position) >= max_distance * max_distance:
			_state_machine.transition_to('Base/Approach')
	else:
		_state_machine.transition_to('Base/Search')

func physics_process(delta):
	_parent.physics_process(delta)

func enter(msg : Dictionary = {}):
	max_timer.start(default_max_time * randf_range(0.5, 1.0))

func exit():
	max_timer.stop()

func _on_max_timeout():
	_state_machine.transition_to('Base/Lock')
