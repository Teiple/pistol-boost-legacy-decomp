extends EnemyLM1State

var current_direction := 1.0
@export var min_distance := 10.0
@export var lock_horizontal_distance := 2.0
@export var lock_vertical_distance := 1.0
@export var think_ahead_time := 0.5
@onready var min : Timer = $Min

func process(delta):
	var base = get_parent()
	base.process(delta)

	var guessed_position = Global.player.body.global_position + Global.player.body.linear_velocity * think_ahead_time
	var sqr_h_g_dst = ((guessed_position - enemy.global_position) * Vector3(1, 0, 1)).length_squared()
	var v_g_dst = guessed_position.y - enemy.global_position.y
	if min.is_stopped() && base.is_player_in_sight() && sqr_h_g_dst <= lock_horizontal_distance * lock_horizontal_distance && v_g_dst >= lock_vertical_distance:
		_state_machine.transition_to('Base/Lock')
		return

	if base.is_navigation_finished():
		current_direction *= -1.0
		base.set_target_position(enemy.global_position + Vector3.RIGHT * current_direction * 100.0)

func physics_process(delta):
	_parent.physics_process(delta)
	
func enter(msg : Dictionary = {}):
	current_direction = float(randi() % 2 * 2 - 1)
	min.start()
	var tween = create_tween()
	var s : AudioStreamPlayer3D = enemy.sounds.get_node('%Engine')
	if !s.is_playing():
		s.play(s.stream.get_length() * randf_range(0, 1))
	tween.tween_property(s, 'volume_db', 0, 0.5)

func exit():
	min.stop()
	var tween = create_tween()
	var s = enemy.sounds.get_node('%Engine')
	tween.tween_property(s, 'volume_db', -80, 0.5)
