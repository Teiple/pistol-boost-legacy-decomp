extends Node3D
class_name BulletTrail

@export var disappear_speed := 1.0
@onready var mesh : MeshInstance3D = $MeshInstance3D

func set_trail_color(col : Color):
	mesh.get_surface_override_material(0)["albedo_color"] = col

func _process(delta):
	scale.x -= disappear_speed * delta
	scale.y = scale.x
	if scale.x <= 0:
		call_deferred('queue_free')

func set_length(len : float):
	scale.z = len
