extends Node

var current_scene : Node
var current_game : CurrentGame
var player : Player
var save_file_path : String = "user://game_data.dat"
var setting_file_path : String = "user://settings.cfg"
var volume_dct : Dictionary = {"Master" : 0.5, "SFX" : 0.5, "Music" : 0.5}

func _ready():
	randomize()
	current_scene = get_tree().root.get_child(get_tree().root.get_child_count() - 1)
	init_var_from_current_scene()
	
	if !FileAccess.file_exists(setting_file_path):
		create_setting_config_file()
	else:
		volume_dct["Master"] = get_setting_from_config_file("Volume", "Master")
		volume_dct["SFX"] = get_setting_from_config_file("Volume", "SFX")
		volume_dct["Music"] = get_setting_from_config_file("Volume", "Music")

func init_var_from_current_scene():
	current_game = current_scene as CurrentGame
	player = current_scene.get_node('Player') as Player

static func toggle_mouse_cursor():
	if Input.mouse_mode == Input.MOUSE_MODE_HIDDEN:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		return

func goto_scene(path):
	call_deferred("_deferred_goto_scene", path)

func _deferred_goto_scene(path):
	current_scene.free()
	var s = ResourceLoader.load(path)
	current_scene = s.instantiate()
	init_var_from_current_scene()
	get_tree().root.add_child(current_scene)
	get_tree().current_scene = current_scene

func quit():
	get_tree().quit()

func restart():
	get_tree().paused = false
	goto_scene(current_scene.scene_file_path)

func save_high_score():
	var data : Dictionary = {
		'bots_destroyed' : Global.current_game.bots_destroyed,
		'waves_completed' : Global.current_game.waves_completed,
		'completion_time' : Global.current_game.completion_time,
		'total_score' : Global.current_game.score
	}
	var file = FileAccess.open(save_file_path, FileAccess.WRITE)
	file.store_var(data)

func get_high_score() -> int:
	if FileAccess.file_exists(save_file_path):
		var file = FileAccess.open(save_file_path, FileAccess.READ)
		var high_score = file.get_var()['total_score']
		return high_score
	return 0

func create_setting_config_file():
	var config = ConfigFile.new()

	config.set_value("Volume", "Master", volume_dct["Master"])
	config.set_value("Volume", "SFX", volume_dct["SFX"])
	config.set_value("Volume", "Music", volume_dct["Music"])

	config.save(setting_file_path)

func get_setting_from_config_file(section : String, key : String):
	var config = ConfigFile.new()
	var err = config.load(setting_file_path)
	if err != OK: return null
	return config.get_value(section, key, null)
