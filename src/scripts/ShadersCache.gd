extends Node3D
class_name ShaderCache

@onready var anim_player : AnimationPlayer = $AnimationPlayer

func _ready():
	AudioServer.set_bus_mute(0, true)
	await anim_player.animation_finished
	AudioServer.set_bus_mute(0, false)
	call_deferred("queue_free")
