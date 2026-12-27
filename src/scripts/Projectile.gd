extends Node3D
class_name Projectile

@export var speed := 4.0
@export var damage := 1.0
@export var force := 1.0
@onready var shapecast : ShapeCast3D = $ShapeCast3D
@onready var anim_player : AnimationPlayer = $AnimationPlayer
@onready var mesh : Node3D = $mesh
@onready var hit_effect : Node3D = %HitEffect

func _physics_process(delta):
	shapecast.force_shapecast_update()
	translate_object_local(Vector3.FORWARD * speed * delta)
	if shapecast.is_colliding():
		for i in shapecast.get_collision_count():
			var collider = shapecast.get_collider(i)
			if collider is HitBoxComponent:
				var atk_info = AttackInfo.new(global_position + global_transform.basis.z * 5.0, shapecast.get_collision_point(i), damage, force, self, collider)
				collider.take_damage(atk_info)
		mesh.hide()
		hit_effect.global_position = shapecast.get_collision_point(0)
		set_physics_process(false)
		anim_player.play('hit')

func _on_max_timeout():
	call_deferred('queue_free')
