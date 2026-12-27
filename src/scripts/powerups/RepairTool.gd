extends Node3D
class_name  RepairTool

@export var health_amount := 35.0
@onready var anim_player : AnimationPlayer = $AnimationPlayer

func _on_trigger_body_entered(body):
	if body == Global.player.body && !Global.player.health_component.is_dead:
		var player : Player = Global.player
		player.health_component.heal(health_amount)
		anim_player.play('disappear')

func _on_life_timer_timeout():
	anim_player.play('warning')
	anim_player.queue('disappear')
