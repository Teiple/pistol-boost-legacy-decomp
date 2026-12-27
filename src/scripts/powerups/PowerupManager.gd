extends Node

@export_range(0, 1) var drop_rate := 0.3 
@export var powerup_scenes : Array[PackedScene]

func spawn(position : Vector3) -> bool:
	if randf_range(0, 1) > drop_rate:
		return false
	
	var repair_tool_rate = 0.1
	if Global.player.health_component.current_health < 0.5 * Global.player.health_component.max_health:
		repair_tool_rate = 0.75
	
	var drop : Node3D
	if randf_range(0, 1) < repair_tool_rate:
		drop = powerup_scenes[0].instantiate()
	else:
		drop = powerup_scenes[1].instantiate()
		drop.fire_mode = FireMode.get_random_special_fire_mode()
	
	Global.current_scene.add_child(drop)
	drop.global_position = position
	
	return true
