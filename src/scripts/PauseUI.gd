extends Control
class_name  PauseUI

var is_paused : bool = false

func _unhandled_input(event):
	if !Global.current_game.is_game_over && event.is_action_pressed('ui_cancel'):
		toggle_paused()
	
func _on_resume_button_pressed():
	toggle_paused()

func _on_restart_button_pressed():
	Global.restart()

func _on_quit_button_pressed():
	Global.quit()

func toggle_paused():
	is_paused = !is_paused
	visible = is_paused
	get_tree().paused = is_paused
	Global.toggle_mouse_cursor()
