extends Node3D
class_name  LaserBeam

@export var damage_per_second := 1.0
@export var force_per_second := 1.0
@onready var shapecast : ShapeCast3D = $ShapeCast3D
@onready var pivot : Node3D = $LaserBeamPivot
@export var charge_speed := 1.0
@export var uncharge_speed := 4.0
@onready var light : Light3D = $Light
@export var max_light_energy := 1.0
@onready var hit_effect : GPUParticles3D = %HitEffect
@onready var sounds : Node = $Sounds

var is_on := false

func _ready():
	pivot.scale = Vector3.ZERO
	

func start():
	is_on = true

func stop():
	is_on = false

func _process(delta):
	var target_xy_scale = 1.0 if is_on else 0.0
	var speed = charge_speed if is_on else uncharge_speed
	pivot.scale.x = move_toward(pivot.scale.x, target_xy_scale, speed * delta)
	pivot.scale.y = pivot.scale.x
	light.light_energy = pivot.scale.x * max_light_energy
	hit_effect.emitting = is_on
	var beam_s = sounds.get_node('%Beam') as AudioStreamPlayer3D
	if is_on:
		beam_s.volume_db = lerpf(beam_s.volume_db, 0, 1.0 - pow(0.5, 10.0 * delta))
	else:
		beam_s.volume_db = lerpf(beam_s.volume_db, -80, 1.0 - pow(0.5, 5.0 * delta))
func _physics_process(delta):
	shapecast.force_shapecast_update()
	if shapecast.is_colliding():
		pivot.scale.z = global_position.distance_to(shapecast.get_collision_point(0))
		if is_on:
			for i in shapecast.get_collision_count():
				var collider = shapecast.get_collider(i)
				if collider is HitBoxComponent:
					var atk_info = AttackInfo.new(global_position, shapecast.get_collision_point(i), damage_per_second * delta, force_per_second * delta, self, collider)
					collider.take_damage(atk_info)
	else:
		pivot.scale.z = 100.0
	hit_effect.position.z = -pivot.scale.z
