extends CharacterBody3D
class_name EnemyT1

@onready var head_aim : Node3D = %HeadAim
@onready var sight_raycast : RayCast3D = %SightRaycast
@onready var anim_player : AnimationPlayer = $AnimationPlayer
@onready var cannon_muzzle : Muzzle = %CannonMuzzle
@onready var shooting_point : Node3D = %ShootingPoint
@onready var health_component : HealthComponent = %HealthComponent
@export var destroyed_version : PackedScene
@onready var skeleton : Skeleton3D = get_child(0).get_child(0).get_child(0)
@onready var ground_raycast : RayCast3D = %GroundRaycast
@onready var sounds : Node = $Sounds
