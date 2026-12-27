extends Node

@export var scene_dictionary : Dictionary
@export var scene_resources : Array[PackedScene]

func spawn(name : String, position : Vector3, direction : Vector3):
	if !scene_dictionary.has(name):
		return
	var idx = scene_dictionary[name]
	var scene = scene_resources[idx].instantiate() as Node3D
	Global.current_scene.add_child(scene)
	scene.global_position = position
	scene.look_at(scene.global_position + direction, Vector3(0.0099995, 0.99995, 0))
	
