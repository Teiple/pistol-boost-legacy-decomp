@tool
extends Node3D
class_name EnemySpawner

var colors := [Color.RED, Color.CRIMSON, Color.GREEN, Color.CHARTREUSE, Color.YELLOW, Color.DARK_GOLDENROD, Color.BURLYWOOD, Color.INDIAN_RED, Color.ORANGE_RED, Color.AQUA, Color.CADET_BLUE]
@export var sources : Array[PackedScene]
@export var auto_spawn := false
var center_of_enemy : Vector3
@export var enemies : Array[Enemy] = [Enemy.R1] :
	set = set_enemies
var chosen_enemy := Enemy.R1
@export_range(0, 1) var spawn_rate := 1.0

func set_enemies(new_arr):
	enemies = new_arr
	var gizmos = get_node("Gizmos") as Label3D
	gizmos.text = ''
	for i in new_arr.size():
		gizmos.text += Enemy.keys()[new_arr[i]]
		if i < new_arr.size() - 1:
			gizmos.text += ', '

enum Enemy{
	R1,
	T1,
	D1,
	LM1,
	WS1
}

func _ready():
	if Engine.is_editor_hint():
		set_enemies(enemies)
		return
	await Global.current_scene.ready
	get_node("Gizmos").hide()
	if auto_spawn:
		spawn()
	if enemies.size() >= 2:
		chosen_enemy = enemies.pick_random()
	elif  enemies.size() == 1:
		chosen_enemy = enemies[0]
	else:
		chosen_enemy = Enemy.R1

func spawn()->bool:
	if randf_range(0, 1) > spawn_rate:
		return false
	var scene = sources[chosen_enemy].instantiate() as Node3D
	Global.current_scene.add_child(scene)
	scene.global_position = global_position
	scene.global_rotation = global_rotation
	var center_hint = scene.get_node('%CenterHint')
	if center_hint:
		center_of_enemy = center_hint.global_position
	return true
	
func get_enemy_center() -> Vector3:
	return center_of_enemy
