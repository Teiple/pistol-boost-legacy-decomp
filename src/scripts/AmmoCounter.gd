extends Label3D
class_name  AmmoCounter

@export var low_ammo_color : Color = Color.RED

func _ready():
	await Global.player.ready
	Global.player.connect('ammo_update', update_text)
	update_text()

func update_text():
	var ammo = Global.player.primary_fire_current_ammo
	if ammo == FireMode.NumberType.INFINITE:
		text = ''
	else:
		text = str(ammo)
		if ammo <= 5:
			modulate = low_ammo_color
		else:
			modulate = Color.WHITE 
