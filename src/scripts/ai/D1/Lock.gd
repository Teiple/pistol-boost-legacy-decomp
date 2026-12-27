extends EnemyD1State

@export var laser_off_time_offset := 1.0
@onready var max_timer : Timer = $Max
@onready var delay : Timer = $Delay

func process(delta):
	var base = get_parent()
	base.process(delta)
	base.set_aim_target_position(enemy.global_position - enemy.global_transform.basis.z * 5.0)
	if enemy.laser_beam.is_on && max_timer.time_left <= laser_off_time_offset:
		enemy.laser_beam.stop()
	
func physics_process(delta):
	_parent.physics_process(delta)

func enter(msg : Dictionary = {}):
	max_timer.start()
	delay.start()
	enemy.wings_speed = enemy.default_wings_speed * 3.0
	enemy.sounds.get_node('%Charge').play()
	await  delay.timeout
	enemy.laser_beam.start()

func exit():
	enemy.laser_beam.stop()
	max_timer.stop()
	delay.stop()
	enemy.wings_speed = enemy.default_wings_speed

func _on_max_timeout():
	_state_machine.transition_to('Base/Aim')
