extends CharacterBody3D
class_name EnemyR1

@export var movement_speed: float = 4.0
@export var movement_accel: float = 10.0
@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@onready var health_component : HealthComponent = %HealthComponent
@onready var shooting_point : Node3D = %ShootingPoint
@onready var hitboxes : Array
@onready var anim_tree : AnimationTree = %AnimationTree
@onready var chest : Node3D = %ChestPosition
@onready var skeleton : Skeleton3D = get_child(0).get_child(0).get_child(0)
@onready var eye_point : Node3D = %EyePoint
@onready var sight_raycast : RayCast3D = %SightRaycast
@export var destroyed_version : PackedScene
@onready var cannon_muzzle : Muzzle = %Muzzle
@onready var anim_player : AnimationPlayer = $AnimationPlayer
var target_velocity := Vector3.ZERO
@onready var sounds : Node = $Sounds

func _ready() -> void:
	navigation_agent.velocity_computed.connect(Callable(_on_velocity_computed))
	for node in skeleton.find_children('hb_*'):
		hitboxes.push_back(node.get_child(0))
	
func set_movement_target(movement_target: Vector3):
	navigation_agent.set_target_position(movement_target)
	
func _physics_process(delta):
	velocity = lerp(velocity, target_velocity, 1.0 - pow(0.5, movement_accel * delta))
	if !is_on_floor():
		velocity.y = -10.0
	move_and_slide()

func move(delta):
	if navigation_agent.is_navigation_finished():
		_on_velocity_computed(Vector3.ZERO)
		return

	var next_path_position: Vector3 = navigation_agent.get_next_path_position()
	var current_agent_position: Vector3 = global_position
	var new_velocity: Vector3 = (next_path_position - current_agent_position).normalized() * movement_speed
	if navigation_agent.avoidance_enabled:
		navigation_agent.set_velocity(new_velocity)
	else:
		_on_velocity_computed(new_velocity)

func _on_velocity_computed(safe_velocity: Vector3):
	target_velocity = safe_velocity
	move_and_slide()
