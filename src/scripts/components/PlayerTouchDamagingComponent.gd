extends ShapeCast3D

@export var touch_damage := 15.0
@export var touch_force := 15.0
@onready var cool_down : Timer = $CoolDown

func _physics_process(delta):
	if !cool_down.is_stopped(): return
	force_shapecast_update()
	for i in get_collision_count():
		var collision_point = get_collision_point(i)
		var collider = get_collider(i)
		var atk_info = AttackInfo.new(collider.global_position, collision_point, touch_damage, touch_force, collider, Global.player)
		Global.player.health_component.take_damage(atk_info)
#		if !Global.player.health_component.is_dead:
#			Global.player.body.apply_central_impulse(atk_info.get_attack_vector())
	if is_colliding():
		cool_down.start()
