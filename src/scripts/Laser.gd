extends Node3D

@onready var raycast : Node3D = $RayCast3D
@onready var laser_pivot : Node3D = $LaserPivot

func _process(delta):
	if raycast.is_colliding():
		laser_pivot.scale.z = laser_pivot.global_position.distance_to(raycast.get_collision_point())
	else:
		laser_pivot.scale.z = 100.0
