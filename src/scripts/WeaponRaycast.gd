extends Node3D
class_name WeaponManager

@onready var raycast : RayCast3D = $ShootRaycast
@onready var detect_raycast : RayCast3D = $DetectRaycast
@onready var multi_check_raycast : RayCast3D = $MultiCheckRaycast
@export var bullet_trail_scene : PackedScene
@export var hit_effect_scene : PackedScene
@onready var damage := 10.0
@onready var trail_color := Color.WHITE
@onready var teleport_timer : Timer = $TeleportTimer
@onready var automatic_fire_timer : Timer = $AutomaticFireTimer
@export var automatic_fire_boost := 6.0
@onready var sounds : Node = $Sounds

class HitInfo:
	var origin : Vector3
	var hit_point : Vector3
	var hit_normal : Vector3
	var collider : Node3D = null
	
func shoot(from_position : Vector3, direction : Vector3, mode : FireMode.Mode):
	damage = FireMode.get_damage(mode)
	trail_color = FireMode.get_trail_color(mode)
	match mode:
		FireMode.Mode.NORMAL:
			_cast_once(from_position, direction)
			sounds.get_node('%Fire1').play()

		FireMode.Mode.SHOTGUN:
			var max_angle = 20.0
			var max_rays = 4
			for i in max_rays:
				_cast_once(from_position, direction.rotated(Vector3.FORWARD, deg_to_rad(max_angle * (1.0 * i / (max_rays-1) * 2.0 - 1.0))))
			sounds.get_node('%Fire2').play()
		
		FireMode.Mode.ENEMY_PIERCING:
			sounds.get_node('%Fire1').play()
			var hit_objects := []
			for i in 50:
				var collider = _cast_once(from_position, direction, hit_objects).collider
				if collider != null && collider is HitBoxComponent && collider.owner != null:
					raycast.add_exception(collider)
					if collider.damage_multiplier != 0 && !hit_objects.has(collider.owner):
						hit_objects.push_back(collider.owner)
					continue
				break
			raycast.clear_exceptions()
		
		FireMode.Mode.WALL_PIERCING:
			sounds.get_node('%Fire1').play()
			for i in 50:
				var collider = _cast_once(from_position, direction).collider
				if collider != null && !(collider is HitBoxComponent) && collider.owner != null:
					raycast.add_exception(collider)
					continue
				break
			raycast.clear_exceptions()
		
		FireMode.Mode.WALL_BOUNCING:
			sounds.get_node('%Fire1').play()
			var from_pos = from_position
			var dir = direction
			var enemies = get_tree().get_nodes_in_group('enemy')
			var bounced := false
			for i in 3:
				var hit_info = _cast_once(from_pos, dir)
				var collider = hit_info.collider
				if collider != null && !(collider is HitBoxComponent):
					var axis = hit_info.hit_normal.cross(direction)
					if axis.z < 0:
						axis = Vector3.FORWARD
					else:
						axis = Vector3.BACK
					
					var auto_bounce = false
					for e in enemies:
						e = e as Node3D
						var e_position : Vector3
						var e_center = e.get_node('%CenterHint') as Node3D
						if e_center != null:
							e_position = e_center.global_position
						else:
							e_position = e.global_position
						
						detect_raycast.global_position = hit_info.hit_point
						detect_raycast.target_position = detect_raycast.to_local(e_position)
						if !detect_raycast.is_colliding() || detect_raycast.get_collider() == e:
							var dir_to_e = e_position - hit_info.hit_point
							var angle = hit_info.hit_normal.signed_angle_to(dir_to_e, axis)
							if angle > 0 && angle < deg_to_rad(90.0):
								dir = dir_to_e.normalized()
								auto_bounce = true
								break
					
					if !auto_bounce:
						dir = (dir.bounce(hit_info.hit_normal) * Vector3(1, 1, 0)).normalized()
					from_pos = hit_info.hit_point
					bounced = true
					continue
				break
		
		FireMode.Mode.TELEPORTER:
			if teleport_timer.is_stopped():
				var mouse_wpos = Global.player.get_mouse_world_position()
				Global.player.body.global_position = mouse_wpos
				Global.player.body.linear_velocity *= 0.1
				Global.player.body.linear_velocity += Vector3.UP * 2.0
				Global.player.body.force_update_transform()
				teleport_timer.start()
		
		FireMode.Mode.FULL_AUTOMATIC:
			var max_angle = 5.0
			_cast_once(from_position, direction.rotated(Vector3.FORWARD, deg_to_rad(randf_range(-max_angle, max_angle))))
			sounds.get_node('%Fire3').play()
		
		FireMode.Mode.MULTI:
			_cast_once(from_position, direction) as HitInfo
			multi_check_raycast.global_position = from_position
			multi_check_raycast.target_position = Vector3(0, 0.3, 0)
			multi_check_raycast.force_raycast_update()
			if !multi_check_raycast.is_colliding():
				_cast_once(from_position + global_transform.basis.y * 0.3, direction) as HitInfo
			multi_check_raycast.target_position = Vector3(0, -0.3, 0)
			multi_check_raycast.force_raycast_update()
			if !multi_check_raycast.is_colliding():
				_cast_once(from_position - global_transform.basis.y * 0.3, direction) as HitInfo
			sounds.get_node('%Fire2').play()
		
func _physics_process(delta):
	if !teleport_timer.is_stopped():
		Global.player.body.linear_velocity *= 0.7 * delta

func _cast_once(from_position : Vector3, direction : Vector3, dealing_damage_exceptions : Array = []) -> HitInfo:
	var p = from_position
	var d = (direction * Vector3(1, 1, 0)).normalized() * 100.0
	raycast.global_position = p
	raycast.target_position = raycast.to_local(global_position + d)
	raycast.force_raycast_update()
	var collider = raycast.get_collider()
	if collider != null && collider.owner != null && !dealing_damage_exceptions.has(collider.owner):
		var atk_info = AttackInfo.new(global_position, raycast.get_collision_point(), damage, 10.0, self, collider)
		if collider is HitBoxComponent:
			collider.take_damage(atk_info)
	var trail = bullet_trail_scene.instantiate() as BulletTrail
	Global.current_scene.add_child(trail)
	trail.global_position = p
	trail.look_at(raycast.get_collision_point())
	if raycast.is_colliding():
		trail.set_length(raycast.global_position.distance_to(raycast.get_collision_point()))
		trail.set_trail_color(trail_color)
		EffectSpawner.spawn("HitEffect", raycast.get_collision_point(), raycast.get_collision_normal())
	else:
		trail.set_length(100.0)
	
	var hit_info = HitInfo.new()
	hit_info.collider = collider
	if collider:
		hit_info.origin = from_position
		hit_info.hit_point = raycast.get_collision_point()
		hit_info.hit_normal = raycast.get_collision_normal()
	
	return hit_info

func _process(delta):
	var player : Player = Global.player
	if automatic_fire_timer.is_stopped() && Input.is_action_pressed('shoot_1') && player.primary_fire_mode == FireMode.Mode.FULL_AUTOMATIC && player.fire_request(Player.Fire.PRIMARY):
		player.shoot_primary()
		player.shot_boost(automatic_fire_boost)
		automatic_fire_timer.start()
