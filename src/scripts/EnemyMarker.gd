extends Node

@export var vfov_offset := 1.0
@export var hfov_offset := 1.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	var enemies = get_tree().get_nodes_in_group('enemy')
	for i in enemies.size():
		var marker = get_child(i)
		var check = get_field_of_view(enemies[i])
		if check != Vector2.ZERO:
			marker.show()
			marker.global_position = get_edge_position(enemies[i], check)
			continue
		marker.hide()

func get_field_of_view(node : Node3D) -> Vector2:
	var main_cam : Camera3D = get_viewport().get_camera_3d()
	var aspect_ratio = 1.0 * get_viewport().size.x / get_viewport().size.y
	var point_on_vplane = Plane(main_cam.global_transform.basis.x, main_cam.global_position).project(node.global_position)
	var res = Vector2()
	var v_dir = point_on_vplane - main_cam.global_position
	var v_angle = rad_to_deg((-main_cam.global_transform.basis.z).angle_to(v_dir))
	
	res.x = v_angle
	var point_on_hplane = Plane(main_cam.global_transform.basis.y, main_cam.global_position).project(node.global_position)
	var h_dir = point_on_hplane - main_cam.global_position
	var h_angle = rad_to_deg((-main_cam.global_transform.basis.z).angle_to(h_dir))
	var h_fov = get_horizontal_fov()
	res.y = h_angle
	var limit_v = main_cam.fov * 0.5 - vfov_offset
	var limit_h = h_fov * 0.5 - hfov_offset
	if res.x <= limit_v && res.y <= limit_h:
		res = Vector2.ZERO
	res.x = min(res.x, limit_v)
	res.y = min(res.y, limit_h)
	return res

func get_edge_position(node : Node3D, fov : Vector2) -> Vector3:
	var main_cam : Camera3D = get_viewport().get_camera_3d()
	var main_dir = -main_cam.global_transform.basis.z
	main_dir = main_dir.rotated(main_cam.global_transform.basis.x, deg_to_rad(fov.x) * (1.0 if main_cam.to_local(node.global_position).y > 0 else -1.0))
	main_dir = main_dir.rotated(main_cam.global_transform.basis.y, deg_to_rad(fov.y) * (1.0 if main_cam.to_local(node.global_position).x < 0 else -1.0))
	var intersect = Plane(Vector3.FORWARD, node.global_position).intersects_ray(main_cam.global_position, main_dir)
	return intersect

func get_horizontal_fov() -> float:
	var main_cam : Camera3D = get_viewport().get_camera_3d()
	var aspect_ratio = 1.0 * get_viewport().size.x / get_viewport().size.y
#	return aspect_ratio * main_cam.fov
	var res = rad_to_deg(2.0 * atan(tan(deg_to_rad(main_cam.fov) * 0.5) * aspect_ratio))
	return res
