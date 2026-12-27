extends CharacterBody3D
class_name EnemyD1

@onready var path_system : AirbornePathSystem = Global.current_scene.get_node("AirbornePathSystem")
var current_path_idx := 0
var current_path : Array = []
var target_destination := Vector3(10000, 10000, 10000)
@export var speed := 4.0
@export var acceleration := 10.0
@export var decceleration := 50.0
@export var path_distance := 1.0
@onready var health_component : HealthComponent = %HealthComponent
@onready var laser_beam : LaserBeam = %LaserBeam
@onready var sight_raycast : RayCast3D = %SightRaycast
var has_destination := false
@export var destroyed_version : PackedScene
@onready var skeleton : Skeleton3D = get_child(0).get_child(0).get_child(0)
@export var use_debug_view := false
@onready var wings : Node3D = %Wings
@export var wings_speed := 90.0
@onready var default_wings_speed := wings_speed
@onready var sounds : Node = $Sounds


func _process(delta):
	wings.rotate_object_local(Vector3.UP, deg_to_rad(wings_speed * delta))
	if current_path.is_empty(): return
	if current_path.size() >= 2 && use_debug_view:
		DebugDraw3D.draw_arrow_path(current_path, Color.DEEP_PINK, 0.1)
	
func _physics_process(delta):
	if current_path.is_empty(): return
	if current_path.size() >= 2 && use_debug_view:
		DebugDraw3D.draw_line_path(current_path, Color.DEEP_PINK)
	var next_pos = get_next_position()
	var dir_to_next
	if global_position.distance_squared_to(next_pos) < path_distance * path_distance:
		dir_to_next = Vector3.ZERO
	else:
		dir_to_next = global_position.direction_to(next_pos)
	if dir_to_next != Vector3.ZERO:
		velocity = lerp(velocity, dir_to_next * speed, 1.0 - pow(0.5, acceleration * delta))
	else:
		velocity = lerp(velocity, Vector3.ZERO, 1.0 - pow(0.5, decceleration * delta))
		
	move_and_slide()

func set_target_position(new_dest : Vector3):
	if target_destination.distance_squared_to(new_dest) > path_distance * path_distance:
		target_destination = new_dest
		has_destination = true
		#DebugDraw3D.draw_box(path_system.a_star.get_point_position(path_system.a_star.get_closest_point(global_position)), Vector3.ONE * 0.2, Color.BLUE, true, 10.0)
		current_path = path_system.get_a_star_path(global_position, new_dest)
		
		if current_path.size() > 1:
			if global_position.distance_squared_to(current_path[0]) <= path_distance * path_distance:
				current_path.pop_front()
		
		current_path_idx = 0

func get_next_position() -> Vector3:
	if current_path.is_empty(): return global_position
	if global_position.distance_squared_to(current_path[current_path_idx]) <= path_distance * path_distance:
		current_path_idx += 1
		if current_path_idx >= current_path.size():
			current_path_idx = current_path.size() - 1
			return global_position
		else:
			return current_path[current_path_idx]
	return current_path[current_path_idx]
