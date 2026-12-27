extends Node
class_name CurrentGame

signal game_over

@onready var enemy_spawner_manager : EnemySpawnerManager = %EnemySpawnerManager
var bots_destroyed := 0
var waves_completed := 0
var completion_time := 0.0
var score := 0
var _current_time := -1.0
var has_high_score := false
var is_game_over := false

func _ready():
	Global.toggle_mouse_cursor()

func request_game_over():
	is_game_over = true
	
	Engine.time_scale = 0.5
	await get_tree().create_timer(1.5 * Engine.time_scale, true).timeout
	Engine.time_scale = 1.0
	get_tree().paused = true
	
	calculate_score()
	if score > Global.get_high_score():
		Global.save_high_score()
		has_high_score = true
	
	emit_signal('game_over')

func _process(delta):
	if _current_time >= 0:
		_current_time += delta

func start_timer():
	_current_time = 0.0

func get_current_time() -> float:
	return _current_time

func calculate_score():
	score = bots_destroyed * 5 + waves_completed * 10 + waves_completed * 10.0 / (floor(0.01 * completion_time) + 1.0)
