extends EnemyR1State

@export var min_horizontal_distance := 10.0
@onready var max : Timer = $Max
 
func process(delta):
	var base = get_parent()
	base.process(delta)
	base.set_target_position(Global.player.body.global_position)
	base.set_target_aim_position(Global.player.body.global_position)
	var velocity = enemy.get_real_velocity() * Vector3(1, 0, 0)
	var target_val = velocity.length() / enemy.movement_speed
	
	base.set_target_anim_tree_param_value("move/blend_amount", target_val)
	
	var h_sqr_dst = ((Global.player.body.global_position - enemy.global_position) * Vector3(1, 0, 1)).length_squared()
	if base.is_player_in_sight() && h_sqr_dst <= min_horizontal_distance * min_horizontal_distance:
		_state_machine.transition_to('Base/Engage')
		return

func physics_process(delta):
	_parent.physics_process(delta)

func enter(msg : Dictionary = {}):
	max.start()
#	enemy.anim_tree["parameters/move/blend_amount"] = 1.0

func exit():
	max.stop()
	var base = get_parent()
	base.set_target_position(Vector3(), true)
	base.set_target_anim_tree_param_value("move/blend_amount", 0.0)

func _on_max_timeout():
	if get_parent().is_player_in_sight():
		_state_machine.transition_to('Base/Engage')
