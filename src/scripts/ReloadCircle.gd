extends Node3D
class_name ReloadCircle

@onready var anim_player : AnimationPlayer = $AnimationPlayer
@onready var label_offset : float = position.y

func _ready():
	top_level = true
	stop_reloading()

func start_reloading(speed : float = 1.0):
	anim_player.play("default")

func stop_reloading():
	anim_player.play("disabled")

func _process(delta):
	global_position = get_parent().global_position + Vector3.UP * label_offset
