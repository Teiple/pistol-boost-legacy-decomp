@tool
extends Node3D
class_name Powerup

@onready var anim_player : AnimationPlayer = $AnimationPlayer
@export var fire_mode : FireMode.Mode :
	set = set_fire_mode

func set_fire_mode(val):
	var label = get_node('%PowerupLabel') as Label3D
	label.text = FireMode.Mode.keys()[val]
	label.text = label.text.capitalize()
	fire_mode = val

func _on_trigger_body_entered(body):
	if body != Global.player.body: return
	Global.player.set_primary_fire_mode(fire_mode)
	anim_player.play('disappear')

func _ready():
	set_fire_mode(fire_mode)

func _on_life_timer_timeout():
	anim_player.play('warning')
	anim_player.queue('disappear')
