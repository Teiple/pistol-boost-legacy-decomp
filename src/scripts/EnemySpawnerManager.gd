@tool
extends Node
class_name EnemySpawnerManager
signal wave_update

@onready var waves : Node = $Waves
@export var _current_spawn_wave := 1 :
	set = set_current_wave
@onready var query_timer : Timer = $Query
@onready var wave_delay_timer : Timer = $WaveDelay
@export var spawn_effect_scene : PackedScene
@onready var current_wave : int = _current_spawn_wave

func _ready():
	if Engine.is_editor_hint():
		set_current_wave(_current_spawn_wave)
		return
	Global.current_game.connect('game_over', _on_game_over)

func _on_game_over():
	pass

func set_current_wave(new_wave):
	var _waves = $Waves.get_children()
	_current_spawn_wave = clampi(new_wave, 1, _waves.size())
	if Engine.is_editor_hint():
		for wave in _waves:
			wave = wave as Node3D
			if wave.get_index() == _current_spawn_wave - 1:
				wave.show()
			else:
				wave.hide()

func _on_query_timeout():
	if get_tree().get_nodes_in_group('enemy').size() <= 0:
		_current_spawn_wave += 1
		current_wave += 1
		wave_delay_timer.start()
		Global.current_game.waves_completed += 1
		Global.current_game.completion_time = Global.current_game.get_current_time()
		emit_signal('wave_update')
	else:
		query_timer.start()

func spawn_current_wave():
	var w = _current_spawn_wave
	if w > waves.get_child_count():
		w = waves.get_child_count()
	for spawner in waves.get_child(w-1).get_children():
		spawner = spawner as EnemySpawner
		if !spawner: continue
		if spawner.spawn():
			var spawn_effect = spawn_effect_scene.instantiate() as Node3D
			Global.current_scene.add_child(spawn_effect)
			spawn_effect.global_position = spawner.get_enemy_center()
#			spawner.call_deferred('queue_free')
			await get_tree().create_timer(0.1, false).timeout

func _on_wave_delay_timeout():
	spawn_current_wave()
	query_timer.start()
	if current_wave >= 1 && Global.current_game.get_current_time() < 0:
		Global.current_game.start_timer()

func get_time_till_next_wave() -> float:
	if wave_delay_timer.is_stopped(): return -1.0
	return wave_delay_timer.time_left
