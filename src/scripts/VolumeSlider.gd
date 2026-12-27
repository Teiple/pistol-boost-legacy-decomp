extends HSlider
class_name  VolumeSlider

@export var bus_name := "Master" :
	set(new_name):
		var title : Label = %Title
		title.text = new_name
		bus_name = new_name
@onready var value_text : Label = %Value
var _bus := 0

func _ready():
	_bus = AudioServer.get_bus_index(bus_name)
	var saved_value = Global.volume_dct.get(bus_name, 0.5)
	value = saved_value

func _on_value_changed(value):
	AudioServer.set_bus_volume_db(_bus, linear_to_db(value))
	value_text.text = str(int(value * 100))
	Global.volume_dct[bus_name] = value
	Global.create_setting_config_file()
