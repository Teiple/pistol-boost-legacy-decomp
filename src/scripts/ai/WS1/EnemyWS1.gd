extends CharacterBody3D
class_name  EnemyWS1

@export var move_speed := 2.0
@onready var ground_raycast : RayCast3D = %GroundRaycast
@onready var edge_raycast : RayCast3D = %EdgeRaycast
@onready var wall_raycast : RayCast3D = %WallRaycast
@onready var skeleton : Skeleton3D = get_child(0).get_child(0).get_child(0)
@onready var rig : Node3D = get_child(0)
@export var destroyed_version : PackedScene
@onready var health_component : HealthComponent = %HealthComponent
@onready var raycasts : Node3D = %Raycasts
@onready var sounds : Node = $Sounds

func _ready():
	var s = sounds.get_node('%Drill') as AudioStreamPlayer3D 
	s.play(s.stream.get_length() * randf_range(0, 1))
	var tween = create_tween()
	tween.tween_property(s, 'volume_db', 0, 0.5)
