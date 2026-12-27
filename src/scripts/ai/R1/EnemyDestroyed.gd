extends Node3D
class_name EnemyDestroyed

@onready var skeleton : Skeleton3D = get_child(0).get_child(0).get_child(0)
@onready var center : Node3D = %Center
@onready var physical_bones : Array = skeleton.find_children('pc_*')

func start():
	skeleton.physical_bones_start_simulation()
	await get_tree().physics_frame
	for pc in physical_bones:
#		pc = pc as PhysicalBone3D
		pc.apply_central_impulse((pc.get_child(0).global_position - center.global_position) * 6.0 * randf_range(0.5, 2.0))
	
func copy_pose(from_skeleton : Skeleton3D):
	skeleton.global_transform = from_skeleton.global_transform
	for i in from_skeleton.get_bone_count():
		skeleton.set_bone_global_pose_override(i, from_skeleton.get_bone_global_pose(i), 1.0)
