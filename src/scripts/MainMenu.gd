extends Control
class_name MainMenu

@export var game_scene_path : String = "res://src/scenes/Game.tscn"
@onready var loading_plaque : Control = $LoadingPlaque

func _on_start_button_pressed():
	loading_plaque.show()
	await get_tree().create_timer(0.5).timeout
	Global.goto_scene(game_scene_path)

func _on_quit_button_pressed():
	Global.quit()
